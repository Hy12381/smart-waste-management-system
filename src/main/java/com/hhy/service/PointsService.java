package com.hhy.service;

import com.hhy.dao.PointsHistoryDao;
import java.sql.SQLException;

/**
 * 积分服务
 * 负责处理用户积分的相关操作：
 * 1. 积分增减
 * 2. 积分历史记录
 * 3. 积分统计查询
 * 4. 积分规则管理
 */
public class PointsService {
    private PointsHistoryDao pointsDao;
    
    /**
     * 构造函数
     * 初始化PointsHistoryDao实例
     */
    public PointsService() {
        this.pointsDao = new PointsHistoryDao();
    }
    
    /**
     * 上传垃圾图片获得积分
     * 
     * @param userId 用户ID
     */
    // 上传垃圾图片获得积分
    public void addUploadPoints(int userId) {
        try {
            // 添加积分记录并更新用户总积分
            pointsDao.addPoints(userId, 5, "上传垃圾图片");
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    /**
     * 分类正确获得积分
     * 
     * @param userId 用户ID
     */
    // 分类正确获得积分
    public void addCorrectClassificationPoints(int userId) {
        try {
            // 添加积分记录并更新用户总积分
            pointsDao.addPoints(userId, 10, "分类正确");
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    /**
     * 提供有效反馈获得积分
     * 
     * @param userId 用户ID
     */
    // 提供有效反馈获得积分
    public void addFeedbackPoints(int userId) {
        try {
            // 添加积分记录并更新用户总积分
            pointsDao.addPoints(userId, 3, "提供有效反馈");
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    /**
     * 获取用户总积分
     * 
     * @param userId 用户ID
     * @return 用户总积分
     */
    // 获取用户总积分
    public int getTotalPoints(int userId) {
        try {
            // 查询用户总积分
            return pointsDao.getTotalPoints(userId);
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        }
    }
}
