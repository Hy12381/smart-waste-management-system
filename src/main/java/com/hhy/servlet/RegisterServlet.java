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
import java.sql.ResultSet;
import java.sql.SQLException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

// 处理用户注册请求的Servlet
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    /**
     * 处理POST请求，执行用户注册逻辑
     *
     * @param request  包含注册信息的HttpServletRequest对象
     * @param response 用于响应用户请求的HttpServletResponse对象
     * @throws ServletException 如果Servlet遇到异常
     * @throws IOException 如果发生输入或输出异常
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取用户输入的用户名和密码
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        // 参数验证
        if (username == null || password == null || confirmPassword == null ||
                username.trim().isEmpty() || password.trim().isEmpty() ||
                confirmPassword.trim().isEmpty()) {
            request.setAttribute("error", "所有字段都是必填的");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        // 密码确认验证
        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "两次输入的密码不一致");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            // 检查用户名是否已存在
            PreparedStatement checkStmt = conn.prepareStatement(
                    "SELECT COUNT(*) FROM users WHERE username = ?"
            );
            checkStmt.setString(1, username);
            ResultSet rs = checkStmt.executeQuery();
            rs.next();
            if (rs.getInt(1) > 0) {
                request.setAttribute("error", "用户名已存在");
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }

            // 对密码进行MD5加密
            String hashedPassword = getMD5Hash(password);

            // 插入新用户
            PreparedStatement insertStmt = conn.prepareStatement(
                    "INSERT INTO users (username, password, role) VALUES (?, ?, 'user')"
            );
            insertStmt.setString(1, username);
            insertStmt.setString(2, hashedPassword);
            insertStmt.executeUpdate();

            // 注册成功，重定向到登录页面
            response.sendRedirect("login.jsp");

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "注册失败，请稍后重试");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }

    /**
     * 获取字符串的MD5哈希值
     *
     * @param input 需要哈希的字符串
     * @return 哈希后的MD5字符串
     */
    private String getMD5Hash(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] messageDigest = md.digest(input.getBytes());
            StringBuilder hexString = new StringBuilder();
            for (byte b : messageDigest) {
                String hex = Integer.toHexString(0xFF & b);
                if (hex.length() == 1) {
                    hexString.append('0');
                }
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException(e);
        }
    }
}
