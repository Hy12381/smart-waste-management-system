package com.hhy.servlet;

import com.hhy.util.DatabaseUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * 登录处理Servlet
 * 处理用户的登录请求，包括：
 * 1. 参数验证
 * 2. 密码加密
 * 3. 数据库验证
 * 4. 会话管理
 */
@WebServlet(name = "loginServlet", urlPatterns = "/login")
public class LoginServlet extends HttpServlet {
    
    /**
     * 处理POST请求的登录验证
     * 流程：
     * 1. 获取用户输入
     * 2. 验证输入合法性
     * 3. 加密密码
     * 4. 查询数据库
     * 5. 创建会话
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        System.out.println("LoginServlet.doPost() called");
        
        // 获取用户输入
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        System.out.println("Login attempt - Username: " + username);
        
        // 验证输入是否为空
        if (username == null || username.trim().isEmpty() || 
            password == null || password.trim().isEmpty()) {
            System.out.println("Login failed - Empty username or password");
            request.setAttribute("error", "用户名和密码不能为空");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        
        try {
            // 使用MD5加密密码
            String encryptedPassword = getMD5(password);
            System.out.println("Password encrypted");
            
            // 数据库验证
            try (Connection conn = DatabaseUtil.getConnection()) {
                System.out.println("Database connection established");
                
                // 先检查用户是否存在
                String checkUserSql = "SELECT user_id, username, password, role FROM users WHERE username = ?";
                PreparedStatement checkStmt = conn.prepareStatement(checkUserSql);
                checkStmt.setString(1, username);
                System.out.println("Executing SQL: " + checkUserSql + " [username=" + username + "]");
                
                ResultSet rs = checkStmt.executeQuery();
                if (rs.next()) {
                    // 用户存在，验证密码
                    String dbPassword = rs.getString("password");
                    System.out.println("User found in database");
                    
                    if (encryptedPassword.equals(dbPassword)) {
                        System.out.println("Password matches");
                        
                        // 登录成功，设置session
                        HttpSession session = request.getSession(true);
                        int userId = rs.getInt("user_id");
                        String role = rs.getString("role");
                        
                        session.setAttribute("userId", userId);
                        session.setAttribute("username", username);
                        session.setAttribute("role", role);
                        
                        System.out.println("Session attributes set - UserId: " + userId + ", Username: " + username + ", Role: " + role);
                        
                        // 重定向到主页
                        System.out.println("Redirecting to home.jsp");
                        response.sendRedirect(request.getContextPath() + "/home.jsp");
                        return;
                    } else {
                        System.out.println("Password does not match");
                        request.setAttribute("error", "密码错误");
                    }
                } else {
                    System.out.println("User not found");
                    request.setAttribute("error", "用户不存在");
                }
            }
        } catch (Exception e) {
            System.out.println("Login error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "登录时发生错误：" + e.getMessage());
        }
        
        // 如果到达这里，说明登录失败
        System.out.println("Login failed - Forwarding back to login.jsp");
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }
    
    /**
     * MD5加密方法
     * 使用MessageDigest实现MD5加密
     * 1. 创建MessageDigest实例
     * 2. 更新摘要
     * 3. 完成哈希计算
     * 4. 转换为16进制字符串
     */
    private String getMD5(String input) {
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
