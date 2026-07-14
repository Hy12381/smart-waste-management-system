package com.hhy.servlet;

import com.hhy.util.DatabaseUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * 废弃物删除Servlet，处理废弃物信息删除请求
 */
@WebServlet("/waste/delete")
public class WasteDeleteServlet extends HttpServlet {
    /**
     * 处理POST请求，用于删除废弃物信息
     *
     * @param request  HttpServletRequest对象，包含请求信息
     * @param response HttpServletResponse对象，用于发送响应
     * @throws ServletException 如果Servlet出现异常
     * @throws IOException      如果输入/输出操作出现异常
     */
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

        // 获取要删除的记录ID
        String wasteIdStr = request.getParameter("wasteId");
        if (wasteIdStr == null || wasteIdStr.trim().isEmpty()) {
            response.getWriter().write("{\"success\": false, \"message\": \"缺少垃圾ID\"}");
            return;
        }

        try {
            int wasteId = Integer.parseInt(wasteIdStr);

            try (Connection conn = DatabaseUtil.getConnection()) {
                // 首先获取图片路径
                String sql = "SELECT image_url FROM waste_items WHERE id = ? AND user_id = ?";
                String imageUrl = null;

                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setInt(1, wasteId);
                    pstmt.setInt(2, userId);
                    ResultSet rs = pstmt.executeQuery();

                    if (rs.next()) {
                        imageUrl = rs.getString("image_url");
                    } else {
                        response.getWriter().write("{\"success\": false, \"message\": \"记录不存在或无权删除\"}");
                        return;
                    }
                }

                // 删除数据库记录
                sql = "DELETE FROM waste_items WHERE id = ? AND user_id = ?";
                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setInt(1, wasteId);
                    pstmt.setInt(2, userId);
                    int affectedRows = pstmt.executeUpdate();

                    if (affectedRows > 0) {
                        // 删除图片文件
                        if (imageUrl != null) {
                            String realPath = request.getServletContext().getRealPath("/");
                            Path imagePath = Paths.get(realPath, imageUrl);
                            try {
                                Files.deleteIfExists(imagePath);
                            } catch (IOException e) {
                                // 记录错误但不影响返回结果
                                e.printStackTrace();
                            }
                        }

                        response.getWriter().write("{\"success\": true, \"message\": \"删除成功\"}");
                    } else {
                        response.getWriter().write("{\"success\": false, \"message\": \"删除失败\"}");
                    }
                }
            }
        } catch (NumberFormatException e) {
            response.getWriter().write("{\"success\": false, \"message\": \"无效的垃圾ID\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"删除失败：" + e.getMessage() + "\"}");
        }
    }
}
