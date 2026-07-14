package com.hhy.model;

import java.sql.Timestamp;

public class PointsHistory {
    private int id;
    private int userId;
    private int points;
    private String description;
    private Timestamp createTime;
    private Integer wasteId;

    public PointsHistory() {}

    public PointsHistory(int userId, int points, String description) {
        this.userId = userId;
        this.points = points;
        this.description = description;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getPoints() {
        return points;
    }

    public void setPoints(int points) {
        this.points = points;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Timestamp getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Timestamp createTime) {
        this.createTime = createTime;
    }

    public Integer getWasteId() {
        return wasteId;
    }

    public void setWasteId(Integer wasteId) {
        this.wasteId = wasteId;
    }
}
