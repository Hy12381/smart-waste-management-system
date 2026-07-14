package com.hhy.servlet;

import com.hhy.util.DatabaseUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.UUID;

/**
 * 废弃物编辑Servlet，用于处理废弃物信息的编辑和更新
 */
@WebServlet("/waste/edit")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1 MB
        maxFileSize = 1024 * 1024 * 10,  // 10 MB
        maxRequestSize = 1024 * 1024 * 15 // 15 MB
)
public class WasteEditServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        // 检查用户是否登录
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) {
            response.getWriter().write("{\"success\": false, \"message\": \"请先登录\"}");
            return;
        }

        // 获取表单数据
        String wasteIdStr = request.getParameter("wasteId");
        String name = request.getParameter("name");
        String description = request.getParameter("description");
        String category = request.getParameter("category");

        // 验证表单数据
        if (wasteIdStr == null || wasteIdStr.trim().isEmpty()) {
            response.getWriter().write("{\"success\": false, \"message\": \"缺少垃圾ID\"}");
            return;
        }

        if (name == null || name.trim().isEmpty()) {
            response.getWriter().write("{\"success\": false, \"message\": \"请输入垃圾名称\"}");
            return;
        }

        if (category == null || category.trim().isEmpty()) {
            response.getWriter().write("{\"success\": false, \"message\": \"请选择垃圾类别\"}");
            return;
        }

        try {
            int wasteId = Integer.parseInt(wasteIdStr);
            String imageUrl = null;

            try (Connection conn = DatabaseUtil.getConnection()) {
                // 首先检查记录是否存在且属于当前用户
                String sql = "SELECT image_url FROM waste_items WHERE id = ? AND user_id = ?";
                String oldImageUrl = null;

                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setInt(1, wasteId);
                    pstmt.setInt(2, userId);
                    ResultSet rs = pstmt.executeQuery();

                    if (!rs.next()) {
                        response.getWriter().write("{\"success\": false, \"message\": \"记录不存在或无权编辑\"}");
                        return;
                    }

                    oldImageUrl = rs.getString("image_url");
                }

                // 处理新上传的图片
                Part filePart = request.getPart("image");
                if (filePart != null && filePart.getSize() > 0) {
                    String contentType = filePart.getContentType();
                    if (!contentType.startsWith("image/")) {
                        response.getWriter().write("{\"success\": false, \"message\": \"只能上传图片文件\"}");
                        return;
                    }

                    // 生成新的文件名
                    String fileName = UUID.randomUUID().toString() + getFileExtension(filePart);

                    // 根据类别选择子文件夹
                    String subDir;
                    switch (category) {
                        case "可回收物":
                            subDir = "recyclable";
                            break;
                        case "有害垃圾":
                            subDir = "hazardous";
                            break;
                        case "厨余垃圾":
                            subDir = "kitchen";
                            break;
                        case "其他垃圾":
                            subDir = "other";
                            break;
                        default:
                            subDir = "other";
                    }

                    // 保存新图片
                    String uploadPath = request.getServletContext().getRealPath("/") + "images/" + subDir;
                    createDirectoryIfNotExists(uploadPath);
                    Path filePath = Paths.get(uploadPath, fileName);
                    filePart.write(filePath.toString());

                    // 设置新的图片URL
                    imageUrl = "images/" + subDir + "/" + fileName;

                    // 删除旧图片
                    if (oldImageUrl != null) {
                        Path oldImagePath = Paths.get(request.getServletContext().getRealPath("/"), oldImageUrl);
                        try {
                            Files.deleteIfExists(oldImagePath);
                        } catch (IOException e) {
                            // 记录错误但不影响流程
                            e.printStackTrace();
                        }
                    }
                }

                // 更新数据库记录
                StringBuilder sqlBuilder = new StringBuilder(
                        "UPDATE waste_items SET name = ?, category = ?, description = ?"
                );
                if (imageUrl != null) {
                    sqlBuilder.append(", image_url = ?");
                }
                sqlBuilder.append(" WHERE id = ? AND user_id = ?");

                try (PreparedStatement pstmt = conn.prepareStatement(sqlBuilder.toString())) {
                    int paramIndex = 1;
                    pstmt.setString(paramIndex++, name);
                    pstmt.setString(paramIndex++, category);
                    pstmt.setString(paramIndex++, description);
                    if (imageUrl != null) {
                        pstmt.setString(paramIndex++, imageUrl);
                    }
                    pstmt.setInt(paramIndex++, wasteId);
                    pstmt.setInt(paramIndex, userId);

                    int affectedRows = pstmt.executeUpdate();
                    if (affectedRows > 0) {
                        response.getWriter().write("{\"success\": true, \"message\": \"修改成功\"}");
                    } else {
                        response.getWriter().write("{\"success\": false, \"message\": \"修改失败\"}");
                    }
                }
            }
        } catch (NumberFormatException e) {
            response.getWriter().write("{\"success\": false, \"message\": \"无效的垃圾ID\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"修改失败：" + e.getMessage() + "\"}");
        }
    }

    /**
     * 获取文件扩展名
     * @param part 文件部分
     * @return 文件扩展名
     */
    private String getFileExtension(Part part) {
        String fileName = part.getSubmittedFileName();
        return fileName.substring(fileName.lastIndexOf("."));
    }

    /**
     * 如果目录不存在则创建目录
     * @param path 目录路径
     */
    private void createDirectoryIfNotExists(String path) {
        Path uploadDir = Paths.get(path);
        if (!Files.exists(uploadDir)) {
            try {
                Files.createDirectories(uploadDir);
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }
}
