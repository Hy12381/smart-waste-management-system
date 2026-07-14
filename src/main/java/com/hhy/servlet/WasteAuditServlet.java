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
import java.sql.SQLException;

/**
 * 垃圾分类审核Servlet
 * 负责处理管理员对用户上传的垃圾分类的审核操作
 * 功能包括：
 * 1. 审核状态更新
 * 2. 积分奖励发放
 * 3. 审核记录保存
 */
@WebServlet("/waste/*")
public class WasteAuditServlet extends HttpServlet {

    /**
     * 处理审核请求
     * 流程：
     * 1. 验证管理员权限
     * 2. 获取并验证参数
     * 3. 更新审核状态
     * 4. 处理积分奖励
     * 5. 记录审核历史
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        // 检查用户是否登录且是管理员
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        String role = (String) session.getAttribute("role");

        if (userId == null || !"admin".equals(role)) {
            response.getWriter().write("{\"success\": false, \"message\": \"没有权限执行此操作\"}");
            return;
        }

        String pathInfo = request.getPathInfo();
        String action = pathInfo.substring(1); // 移除开头的 /

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            response.getWriter().write("{\"success\": false, \"message\": \"缺少垃圾ID\"}");
            return;
        }

        try {
            int id = Integer.parseInt(idStr);

            try (Connection conn = DatabaseUtil.getConnection()) {
                String sql;
                if ("approve".equals(action)) {
                    conn.setAutoCommit(false); // 开启事务
                    try {
                        // 1. 更新状态为已审核
                        sql = "UPDATE waste_items SET status = 'approved' WHERE id = ?";
                        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                            pstmt.setInt(1, id);
                            pstmt.executeUpdate();
                        }

                        // 2. 获取垃圾分类的用户ID和积分
                        int wasteUserId;
                        int points = 5; // 默认积分
                        try (PreparedStatement pstmt = conn.prepareStatement("SELECT user_id FROM waste_items WHERE id = ?")) {
                            pstmt.setInt(1, id);
                            var rs = pstmt.executeQuery();
                            if (!rs.next()) {
                                throw new SQLException("找不到对应的垃圾分类记录");
                            }
                            wasteUserId = rs.getInt("user_id");
                        }

                        // 3. 添加积分历史记录
                        sql = "INSERT INTO point_history (user_id, points, action, waste_id, create_time) VALUES (?, ?, ?, ?, NOW())";
                        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                            pstmt.setInt(1, wasteUserId);
                            pstmt.setInt(2, points);
                            pstmt.setString(3, "上传垃圾图片");
                            pstmt.setInt(4, id);
                            pstmt.executeUpdate();
                        }

                        // 4. 更新用户总积分
                        sql = "UPDATE users SET points = points + ? WHERE user_id = ?";
                        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                            pstmt.setInt(1, points);
                            pstmt.setInt(2, wasteUserId);
                            pstmt.executeUpdate();
                        }

                        conn.commit(); // 提交事务
                        response.getWriter().write("{\"success\": true}");
                    } catch (SQLException e) {
                        conn.rollback(); // 发生错误时回滚
                        throw e;
                    } finally {
                        conn.setAutoCommit(true); // 恢复自动提交
                    }
                } else if ("reject".equals(action)) {
                    String reason = request.getParameter("reason");
                    if (reason == null || reason.trim().isEmpty()) {
                        response.getWriter().write("{\"success\": false, \"message\": \"请提供拒绝原因\"}");
                        return;
                    }
                    sql = "UPDATE waste_items SET status = 'rejected', reject_reason = ? WHERE id = ?";
                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                        pstmt.setString(1, request.getParameter("reason"));
                        pstmt.setInt(2, id);
                        pstmt.executeUpdate();
                    }
                    response.getWriter().write("{\"success\": true}");
                } else {
                    response.getWriter().write("{\"success\": false, \"message\": \"无效的操作\"}");
                    return;
                }
            }
        } catch (NumberFormatException e) {
            response.getWriter().write("{\"success\": false, \"message\": \"无效的ID格式\"}");
        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"数据库操作失败：" + e.getMessage() + "\"}");
        }
    }
}
