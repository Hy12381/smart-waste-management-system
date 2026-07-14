package com.hhy.servlet;

import com.hhy.model.PointsHistory;
import com.hhy.util.DatabaseUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 积分历史Servlet类
 * 处理用户积分历史记录的请求
 */
@WebServlet("/points-history")
public class PointsHistoryServlet extends HttpServlet {

    /**
     * 处理GET请求，显示用户的积分历史
     *
     * @param request  请求对象，用于获取用户会话和请求参数
     * @param response 响应对象，用于向客户端发送数据
     * @throws ServletException 如果Servlet出现异常
     * @throws IOException      如果输入输出操作出现异常
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 获取用户会话
        HttpSession session = request.getSession();
        // 从会话中获取用户ID
        Integer userId = (Integer) session.getAttribute("userId");

        // 如果用户未登录，则重定向到登录页面
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 连接数据库获取用户积分和积分历史
        try (Connection conn = DatabaseUtil.getConnection()) {
            // 1. 获取用户总积分
            String sql = "SELECT points FROM users WHERE user_id = ?";
            int totalPoints = 0;
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, userId);
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    totalPoints = rs.getInt("points");
                }
            }

            // 2. 获取积分历史记录
            sql = "SELECT ph.*, w.name as waste_name " +
                    "FROM point_history ph " +
                    "LEFT JOIN waste_items w ON ph.waste_id = w.id " +
                    "WHERE ph.user_id = ? " +
                    "ORDER BY ph.create_time DESC";
            List<PointsHistory> history = new ArrayList<>();

            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, userId);
                ResultSet rs = pstmt.executeQuery();

                while (rs.next()) {
                    PointsHistory item = new PointsHistory();
                    item.setId(rs.getInt("history_id"));
                    item.setUserId(rs.getInt("user_id"));
                    item.setPoints(rs.getInt("points"));
                    item.setDescription(rs.getString("action"));
                    item.setCreateTime(rs.getTimestamp("create_time"));
                    history.add(item);
                }
            }

            // 3. 设置请求属性
            request.setAttribute("totalPoints", totalPoints);
            request.setAttribute("pointsHistory", history);

            // 4. 转发到JSP页面
            request.getRequestDispatcher("points-history.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            // 设置错误信息并转发到JSP页面
            request.setAttribute("error", "获取积分历史失败: " + e.getMessage());
            request.getRequestDispatcher("points-history.jsp").forward(request, response);
        }
    }
}
