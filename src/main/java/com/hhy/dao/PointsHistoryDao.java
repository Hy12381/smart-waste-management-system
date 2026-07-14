package com.hhy.dao;

import com.hhy.model.PointsHistory;
import com.hhy.util.DatabaseUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 积分历史数据访问对象
 * 负责处理与积分相关的所有数据库操作：
 * 1. 添加积分记录
 * 2. 更新用户总积分
 * 3. 查询积分历史
 * 4. 获取用户总积分
 */
public class PointsHistoryDao {
    
    /**
     * 添加积分记录并更新用户总积分
     * 实现了事务管理，确保积分记录和总积分更新的原子性
     * 
     * @param userId 用户ID
     * @param points 积分变动值
     * @param description 积分变动描述
     * @throws SQLException 如果数据库操作失败
     */
    public void addPoints(int userId, int points, String description) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseUtil.getConnection();
            conn.setAutoCommit(false); // 开启事务
            
            // 插入积分记录
            String sql = "INSERT INTO point_history (user_id, points, action, create_time) VALUES (?, ?, ?, NOW())";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, points);
            pstmt.setString(3, description);
            pstmt.executeUpdate();
            
            // 更新用户总积分
            updateTotalPoints(conn, userId, points);
            
            conn.commit(); // 提交事务
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback(); // 发生错误时回滚事务
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            throw e;
        } finally {
            if (pstmt != null) {
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
    
    /**
     * 更新用户总积分
     * 在事务中执行，确保数据一致性
     * 
     * @param conn 数据库连接（使用已存在的连接以支持事务）
     * @param userId 用户ID
     * @param points 积分变动值
     * @throws SQLException 如果更新失败
     */
    private void updateTotalPoints(Connection conn, int userId, int points) throws SQLException {
        String sql = "UPDATE users SET points = points + ? WHERE user_id = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, points);
            pstmt.setInt(2, userId);
            pstmt.executeUpdate();
        }
    }
    
    /**
     * 获取用户总积分
     * 
     * @param userId 用户ID
     * @return 用户总积分
     * @throws SQLException 如果查询失败
     */
    public int getTotalPoints(int userId) throws SQLException {
        String sql = "SELECT points FROM users WHERE user_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("points");
            }
            return 0;
        }
    }
    
    /**
     * 获取用户积分历史记录
     * 
     * @param userId 用户ID
     * @return 积分历史记录列表
     * @throws SQLException 如果查询失败
     */
    public List<PointsHistory> getPointsHistory(int userId) throws SQLException {
        List<PointsHistory> history = new ArrayList<>();
        String sql = "SELECT history_id, user_id, points, action as description, create_time " +
                    "FROM point_history W HERE user_id = ? ORDER BY create_time DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                PointsHistory item = new PointsHistory();
                item.setId(rs.getInt("history_id"));
                item.setUserId(rs.getInt("user_id"));
                item.setPoints(rs.getInt("points"));
                item.setDescription(rs.getString("description"));
                item.setCreateTime(rs.getTimestamp("create_time"));
                history.add(item);
            }
        }
        
        return history;
    }
}
