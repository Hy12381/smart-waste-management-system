<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hhy.model.PointsHistory" %>
<%@ page import="java.util.List" %>
<!DOCTYPE html>
<html>
<head>
    <title>积分历史 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .points-header {
            background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
            padding: 40px 0;
            margin-bottom: 30px;
            color: white;
            border-radius: 0 0 15px 15px;
        }
        .total-points {
            text-align: center;
            animation: fadeInUp 0.5s ease;
        }
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .points-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
            transition: transform 0.3s ease;
        }
        .points-card:hover {
            transform: translateY(-5px);
        }
        .history-item {
            border-left: 4px solid #0d6efd;
            padding: 15px;
            margin-bottom: 15px;
            background: #f8f9fa;
            border-radius: 0 10px 10px 0;
            transition: all 0.3s ease;
        }
        .history-item:hover {
            background: #e9ecef;
            transform: translateX(5px);
        }
        .points-badge {
            font-size: 1.1rem;
            padding: 5px 15px;
            border-radius: 20px;
        }
        .points-badge.positive {
            background-color: #d4edda;
            color: #198754;
        }
        .points-badge.negative {
            background-color: #f8d7da;
            color: #dc3545;
        }
        .time-badge {
            background-color: #e9ecef;
            padding: 5px 10px;
            border-radius: 15px;
            font-size: 0.9rem;
            color: #6c757d;
        }
        .no-history {
            text-align: center;
            padding: 40px;
            color: #6c757d;
        }
        .no-history i {
            font-size: 3rem;
            margin-bottom: 15px;
            color: #dee2e6;
        }
    </style>
</head>
<body>
    <%
        // 检查用户是否已登录
        String username = (String) session.getAttribute("username");
        if (username == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 从request中获取数据
        List<PointsHistory> history = (List<PointsHistory>) request.getAttribute("pointsHistory");
        Integer totalPoints = (Integer) request.getAttribute("totalPoints");
        String errorMessage = (String) request.getAttribute("error");
        
        // 如果totalPoints为null，设置为0
        if (totalPoints == null) {
            totalPoints = 0;
        }
    %>

    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="active" value="points"/>
    </jsp:include>

    <div class="points-header">
        <div class="container">
            <div class="total-points">
                <h1 class="display-4"><i class="bi bi-star-fill me-3"></i><%= totalPoints %></h1>
                <p class="lead">当前总积分</p>
            </div>
        </div>
    </div>

    <div class="container">
        <div class="row">
            <div class="col-md-8 mx-auto">
                <div class="points-card">
                    <h3 class="mb-4"><i class="bi bi-clock-history me-2"></i>积分历史</h3>
                    
                    <% if (history != null && !history.isEmpty()) { %>
                        <% for (PointsHistory item : history) { %>
                            <div class="history-item">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h5 class="mb-1"><%= item.getDescription() %></h5>
                                        <span class="time-badge">
                                            <i class="bi bi-calendar-event me-1"></i>
                                            <%= item.getCreateTime() %>
                                        </span>
                                    </div>
                                    <span class="points-badge <%= item.getPoints() > 0 ? "positive" : "negative" %>">
                                        <%= item.getPoints() > 0 ? "+" : "" %><%= item.getPoints() %>
                                    </span>
                                </div>
                            </div>
                        <% } %>
                    <% } else { %>
                        <div class="no-history">
                            <i class="bi bi-inbox"></i>
                            <h4>暂无积分记录</h4>
                            <p class="text-muted">开始上传和分类垃圾，赚取积分吧！</p>
                            <a href="waste-upload.jsp" class="btn btn-primary">
                                <i class="bi bi-upload me-2"></i>上传图片
                            </a>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <script src="js/bootstrap.bundle.min.js"></script>
</body>
</html>
