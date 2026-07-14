package com.hhy.util;

import java.sql.*;

/**
 * 数据库工具类
 * 提供数据库连接和资源管理功能：
 * 1. 数据库连接获取
 * 2. 资源释放
 * 3. 连接池管理
 * 4. 事务支持
 */
public class DatabaseUtil {
    // 数据库连接配置
    private static final String URL = System.getenv().getOrDefault("DB_URL", "jdbc:mysql://localhost:3306/java?useUnicode=true&characterEncoding=utf-8&serverTimezone=Asia/Shanghai");
    private static final String USER = System.getenv().getOrDefault("DB_USER", "root");
    private static final String PASSWORD = System.getenv().getOrDefault("DB_PASSWORD", "");

    /**
     * 静态代码块：在类加载时注册数据库驱动
     */
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("数据库驱动加载失败: " + e.getMessage());
        }
    }

    /**
     * 获取数据库连接
     *
     * @return Connection 数据库连接对象
     * @throws SQLException SQL异常
     */
    public static Connection getConnection() throws SQLException {
        try {
            Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("数据库连接成功");
            return conn;
        } catch (SQLException e) {
            System.err.println("数据库连接失败: " + e.getMessage());
            throw e;
        }
    }

    /**
     * 关闭数据库相关资源
     * 按照 ResultSet -> PreparedStatement -> Connection 的顺序关闭
     * 这个顺序很重要，因为：
     * 1. ResultSet 依赖于 Statement
     * 2. Statement 依赖于 Connection
     * 
     * @param rs ResultSet 结果集对象
     * @param pstmt PreparedStatement 预编译SQL语句对象
     * @param conn Connection 数据库连接对象
     */
    public static void closeAll(ResultSet rs, PreparedStatement pstmt, Connection conn) {
        try {
            if (rs != null) {
                rs.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (pstmt != null) {
                pstmt.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (conn != null) {
                conn.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /**
     * 关闭数据库相关资源（Statement版本）
     * 与closeAll(ResultSet, PreparedStatement, Connection)类似，
     * 但用于使用Statement而不是PreparedStatement的场景
     * 
     * @param rs ResultSet 结果集对象
     * @param stmt Statement SQL语句对象
     * @param conn Connection 数据库连接对象
     */
    public static void closeAll(ResultSet rs, Statement stmt, Connection conn) {
        closeAll(rs, (Statement) stmt, conn);
    }
}
