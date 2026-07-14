package com.hhy.model;

import java.sql.Timestamp;

/**
 * 垃圾分类条目实体类
 * 用于存储垃圾分类的详细信息，包括：
 * 1. 基本信息（名称、描述、类别）
 * 2. 图片信息
 * 3. 用户信息
 * 4. 审核状态
 * 5. 积分信息
 * 6. 统计信息（上传时间、浏览次数）
 */
public class WasteItem {
    private int id;                 // 垃圾ID
    private String name;           // 垃圾名称
    private String category;       // 垃圾类别（有害/可回收/厨余/其他）
    private String description;    // 描述信息
    private String imageUrl;       // 图片URL
    private int userId;           // 上传用户ID
    private String username;      // 上传用户名
    private String status;        // 审核状态（pending/approved/rejected）
    private String auditReason;   // 审核原因
    private int points;          // 获得积分
    private Timestamp createTime; // 创建时间
    private Timestamp auditTime;  // 审核时间
    private Timestamp uploadTime; // 上传时间
    private int viewCount;       // 浏览次数

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getAuditReason() {
        return auditReason;
    }

    public void setAuditReason(String auditReason) {
        this.auditReason = auditReason;
    }

    public int getPoints() {
        return points;
    }

    public void setPoints(int points) {
        this.points = points;
    }

    public Timestamp getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Timestamp createTime) {
        this.createTime = createTime;
    }

    public Timestamp getAuditTime() {
        return auditTime;
    }

    public void setAuditTime(Timestamp auditTime) {
        this.auditTime = auditTime;
    }

    public Timestamp getUploadTime() {
        return uploadTime;
    }

    public void setUploadTime(Timestamp uploadTime) {
        this.uploadTime = uploadTime;
    }

    public int getViewCount() {
        return viewCount;
    }

    public void setViewCount(int viewCount) {
        this.viewCount = viewCount;
    }

    @Override
    public String toString() {
        return "WasteItem{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", category='" + category + '\'' +
                ", description='" + description + '\'' +
                ", imageUrl='" + imageUrl + '\'' +
                ", userId=" + userId +
                ", username='" + username + '\'' +
                ", status='" + status + '\'' +
                ", points=" + points +
                ", createTime=" + createTime +
                ", auditTime=" + auditTime +
                ", uploadTime=" + uploadTime +
                ", viewCount=" + viewCount +
                '}';
    }
}
