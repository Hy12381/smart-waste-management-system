package com.hhy.servlet;

import com.hhy.util.DatabaseUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

/**
 * UpdatePointsServlet类用于处理用户积分更新请求
 * 它继承自HttpServlet，并重写了doPost方法来处理POST请求
 * 请求应包含用户ID和积分信息，以便更新数据库中的用户积分记录
 */
@WebServlet("/updatePoints")
public class UpdatePointsServlet extends HttpServlet {
    /**
     * 处理积分更新的POST请求
     *
     * @param request  包含请求数据的HttpServletRequest对象，包括用户ID和积分信息
     * @param response 用于发送响应数据的HttpServletResponse对象，用于重定向到主页
     * @throws ServletException 如果Servlet无法处理请求
     * @throws IOException      如果发生输入或输出异常
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 从请求参数中获取用户ID和积分信息
        int userId = Integer.parseInt(request.getParameter("userId"));
        int points = Integer.parseInt(request.getParameter("points"));
        String action = request.getParameter("action");

        // 使用try-with-resources确保数据库连接被正确关闭
        try (Connection conn = DatabaseUtil.getConnection()) {
            // SQL语句用于插入积分记录到数据库
            String sql = "INSERT INTO point_history (user_id, points, action) VALUES (?, ?, ?)";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, points);
            pstmt.setString(3, action);
            // 执行更新操作
            pstmt.executeUpdate();
        } catch (SQLException e) {
            // 打印异常信息，便于调试和日志记录
            e.printStackTrace();
        }

        // 操作完成后，重定向到主页
        response.sendRedirect("home.jsp");
    }
}
