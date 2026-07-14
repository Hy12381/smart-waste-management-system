package com.hhy.servlet;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.hhy.util.DatabaseUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.*;

/**
 * 统计数据Servlet，用于处理统计信息的请求，并根据请求类型返回不同的统计数据。
 */
@WebServlet("/statistics-data")
public class StatisticsDataServlet extends HttpServlet {
    // Gson实例，用于JSON序列化和反序列化
    private final Gson gson = new Gson();

    /**
     * 处理GET请求，根据请求参数type返回不同类型的统计数据。
     *
     * @param request  HttpServletRequest对象，包含客户端的请求信息。
     * @param response HttpServletResponse对象，用于向客户端发送响应。
     * @throws ServletException 如果发生特定于Servlet的错误。
     * @throws IOException      如果在处理过程中发生I/O错误。
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 从请求中获取type参数
        String type = request.getParameter("type");

        try {
            // 初始化一个JsonObject来存储统计结果
            JsonObject result = new JsonObject();

            // 根据type参数确定要提供的统计类型
            switch (type) {
                case "basic":
                    // 获取基础统计数据
                    result = getBasicStats();
                    break;
                case "category":
                    // 获取分类统计数据
                    result = getCategoryStats();
                    break;
                case "trend":
                    // 获取趋势统计数据
                    result = getTrendStats();
                    break;
                default:
                    // 处理无效的type参数
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    result.addProperty("error", "无效的类型参数");
                    break;
            }

            // 设置响应内容类型为JSON，字符编码为UTF-8，并写入响应内容
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write(gson.toJson(result));

        } catch (SQLException e) {
            // 处理数据库操作异常
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            JsonObject error = new JsonObject();
            error.addProperty("error", e.getMessage());
            response.getWriter().write(gson.toJson(error));
        }
    }

    /**
     * 获取基础统计数据，包括总用户数、总记录数、已审核记录数和总积分。
     *
     * @return 包含基础统计数据的JsonObject。
     * @throws SQLException 如果发生数据库访问错误。
     */
    private JsonObject getBasicStats() throws SQLException {
        JsonObject stats = new JsonObject();

        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {

            // 获取总用户数
            ResultSet rs = stmt.executeQuery("SELECT COUNT(*) as count FROM users");
            if (rs.next()) {
                stats.addProperty("totalUsers", rs.getInt("count"));
            }

            // 获取废品记录统计数据
            rs = stmt.executeQuery("SELECT COUNT(*) as total, " +
                    "SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved " +
                    "FROM waste_items");
            if (rs.next()) {
                stats.addProperty("totalRecords", rs.getInt("total"));
                stats.addProperty("totalAudited", rs.getInt("approved"));
            }

            // 获取总积分
            rs = stmt.executeQuery("SELECT SUM(points) as total FROM users");
            if (rs.next()) {
                stats.addProperty("totalPoints", rs.getInt("total"));
            }
        }

        return stats;
    }

    /**
     * 获取分类统计数据，按废品种类分组统计每种废品的数量。
     *
     * @return 包含分类统计数据的JsonObject。
     * @throws SQLException 如果发生数据库访问错误。
     */
    private JsonObject getCategoryStats() throws SQLException {
        JsonObject result = new JsonObject();
        List<String> labels = new ArrayList<>();
        List<Integer> data = new ArrayList<>();

        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {

            // 查询每种废品的数量
            ResultSet rs = stmt.executeQuery(
                    "SELECT category, COUNT(*) as count " +
                            "FROM waste_items " +
                            "GROUP BY category " +
                            "ORDER BY FIELD(category, '可回收垃圾', '有害垃圾', '厨余垃圾', '其他垃圾')");

            while (rs.next()) {
                labels.add(rs.getString("category"));
                data.add(rs.getInt("count"));
            }
        }

        result.add("labels", gson.toJsonTree(labels));
        result.add("data", gson.toJsonTree(data));
        return result;
    }

    /**
     * 获取趋势统计数据，统计最近7天每天的废品记录数量。
     *
     * @return 包含趋势统计数据的JsonObject。
     * @throws SQLException 如果发生数据库访问错误。
     */
    private JsonObject getTrendStats() throws SQLException {
        JsonObject result = new JsonObject();
        List<String> labels = new ArrayList<>();
        List<Integer> data = new ArrayList<>();

        // 生成最近7天的日期
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
        Calendar cal = Calendar.getInstance();
        Map<String, Integer> dateCountMap = new LinkedHashMap<>(); // 使用LinkedHashMap保持日期顺序

        // 初始化最近7天的日期（包括今天）
        for (int i = 0; i < 7; i++) {
            String date = sdf.format(cal.getTime());
            labels.add(0, date); // 添加到列表开头，保持时间顺序
            dateCountMap.put(date, 0);
            cal.add(Calendar.DAY_OF_MONTH, -1);
        }

        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(
                     "SELECT DATE(create_time) as date, COUNT(*) as count " +
                             "FROM waste_items " +
                             "WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 6 DAY) " +
                             "GROUP BY DATE(create_time)")) {

            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                String date = rs.getString("date");
                if (dateCountMap.containsKey(date)) {
                    dateCountMap.put(date, rs.getInt("count"));
                }
            }
        }

        // 按照labels的顺序添加数据
        for (String date : labels) {
            data.add(dateCountMap.get(date));
        }

        result.add("labels", gson.toJsonTree(labels));
        result.add("data", gson.toJsonTree(data));
        return result;
    }
}
