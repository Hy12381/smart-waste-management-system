package com.hhy.servlet;

import com.hhy.model.WasteItem;
import com.hhy.util.DatabaseUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.nio.file.*;
import java.sql.*;
import java.util.UUID;

/**
 * 物品上传Servlet，处理废物图片上传和信息存储
 */
@WebServlet("/waste-upload")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,    // 1 MB
        maxFileSize = 1024 * 1024 * 10,     // 10 MB
        maxRequestSize = 1024 * 1024 * 15    // 15 MB
)
public class WasteUploadServlet extends HttpServlet {

    private static final String UPLOAD_DIRECTORY = "images";

    /**
     * 处理物品上传的POST请求
     *
     * @param request HTTP请求对象，包含用户上传的废物信息和图片
     * @param response HTTP响应对象，用于向用户返回上传结果
     * @throws ServletException 如果Servlet操作出错
     * @throws IOException 如果文件读写操作出错
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        try {
            // 检查用户是否登录
            HttpSession session = request.getSession();
            Integer userId = (Integer) session.getAttribute("userId");

            if (userId == null) {
                response.getWriter().write("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            // 获取表单数据
            String name = request.getParameter("name");
            String description = request.getParameter("description");
            String category = request.getParameter("category");

            // 验证必填字段
            if (name == null || name.trim().isEmpty()) {
                response.getWriter().write("{\"success\": false, \"message\": \"请输入垃圾名称\"}");
                return;
            }

            if (category == null || category.trim().isEmpty()) {
                response.getWriter().write("{\"success\": false, \"message\": \"请选择垃圾类别\"}");
                return;
            }

            // 获取上传的文件
            Part filePart = request.getPart("image");
            if (filePart == null || filePart.getSize() == 0) {
                response.getWriter().write("{\"success\": false, \"message\": \"请选择要上传的图片\"}");
                return;
            }

            // 验证文件类型
            String contentType = filePart.getContentType();
            if (!contentType.startsWith("image/")) {
                response.getWriter().write("{\"success\": false, \"message\": \"只能上传图片文件\"}");
                return;
            }

            // 生成唯一文件名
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

            // 确保上传目录存在
            String uploadPath = getUploadPath(request, category);
            createDirectoryIfNotExists(uploadPath);

            // 保存文件
            Path filePath = Paths.get(uploadPath, fileName);
            filePart.write(filePath.toString());

            // 保存到数据库，使用相对路径（不带 context path）
            String dbImagePath = String.format("images/%s/%s", subDir, fileName);
            saveWasteRecord(userId, dbImagePath, name, category, description);

            // 返回成功响应
            response.getWriter().write("{\"success\": true, \"message\": \"上传成功\"}");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"上传失败：" + e.getMessage() + "\"}");
        }
    }

    /**
     * 获取文件扩展名
     *
     * @param part 上传的文件部分
     * @return 文件扩展名
     */
    private String getFileExtension(Part part) {
        String fileName = part.getSubmittedFileName();
        return fileName.substring(fileName.lastIndexOf("."));
    }

    /**
     * 获取上传路径
     *
     * @param request HTTP请求对象
     * @param category 废物类别，用于确定子文件夹
     * @return 上传路径
     */
    private String getUploadPath(HttpServletRequest request, String category) {
        // 获取web应用的根目录
        String webRoot = request.getServletContext().getRealPath("/");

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

        // 返回完整的上传路径
        return Paths.get(webRoot, "images", subDir).toString();
    }

    /**
     * 如果目录不存在，则创建目录
     *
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

    /**
     * 将物品记录保存到数据库
     *
     * @param userId 用户ID
     * @param imageUrl 物品图片URL
     * @param name 物品名称
     * @param category 物品类别
     * @param description 物品描述
     * @throws SQLException 如果数据库操作出错
     */
    private void saveWasteRecord(int userId, String imageUrl, String name, String category, String description)
            throws SQLException {
        String sql = "INSERT INTO waste_items (user_id, name, image_url, category, description, status, points, create_time) " +
                "VALUES (?, ?, ?, ?, ?, 'pending', 0, CURRENT_TIMESTAMP)";

        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            pstmt.setString(2, name);
            pstmt.setString(3, imageUrl);
            pstmt.setString(4, category);
            pstmt.setString(5, description);
            pstmt.executeUpdate();
        }
    }
}
