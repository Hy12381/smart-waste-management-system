<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.hhy.util.DatabaseUtil" %>
<%
    // 检查用户是否登录
    Object userId = session.getAttribute("userId");
    Object userRole = session.getAttribute("role");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    // 检查是否是管理员
    if (!"admin".equals(userRole)) {
        response.sendRedirect("access-denied.jsp");
        return;
    }

    // 初始化计数器
    int pendingCount = 0;
    int approvedCount = 0;
    int rejectedCount = 0;

    try (Connection conn = DatabaseUtil.getConnection()) {
        // 获取统计数据
        String countSql = "SELECT status, COUNT(*) as count FROM waste_items GROUP BY status";
        try (Statement stmt = conn.createStatement()) {
            ResultSet countRs = stmt.executeQuery(countSql);
            while (countRs.next()) {
                String status = countRs.getString("status");
                int count = countRs.getInt("count");
                if ("pending".equals(status)) {
                    pendingCount = count;
                } else if ("approved".equals(status)) {
                    approvedCount = count;
                } else if ("rejected".equals(status)) {
                    rejectedCount = count;
                }
            }
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>审核管理 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa;
        }
        
        .navbar {
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        
        .audit-header {
            background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
            padding: 40px 0;
            margin-bottom: 40px;
            color: white;
            border-radius: 0 0 20px 20px;
        }
        
        .audit-stats {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 15px;
            padding: 20px;
            text-align: center;
            backdrop-filter: blur(10px);
        }
        
        .audit-stats h3 {
            font-size: 2rem;
            margin: 0;
        }
        
        .audit-stats p {
            margin: 5px 0 0;
            opacity: 0.9;
        }
        
        .audit-card {
            background: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.05);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        
        .audit-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 6px 12px rgba(0,0,0,0.1);
        }
        
        .waste-image {
            width: 100%;
            height: 200px;
            object-fit: cover;
            border-radius: 10px;
            margin-bottom: 15px;
        }
        
        .waste-category {
            display: inline-block;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.9rem;
            font-weight: 500;
            margin-bottom: 10px;
        }
        
        .waste-category.recyclable {
            background-color: #d1e7dd;
            color: #0f5132;
        }
        
        .waste-category.harmful {
            background-color: #f8d7da;
            color: #842029;
        }
        
        .waste-category.kitchen {
            background-color: #fff3cd;
            color: #664d03;
        }
        
        .waste-category.other {
            background-color: #e2e3e5;
            color: #41464b;
        }
        
        .waste-title {
            font-size: 1.2rem;
            font-weight: 600;
            margin-bottom: 10px;
            color: #212529;
        }
        
        .waste-meta {
            font-size: 0.9rem;
            color: #6c757d;
            margin-bottom: 15px;
        }
        
        .waste-meta > div {
            margin-bottom: 5px;
        }
        
        .audit-actions {
            display: flex;
            gap: 10px;
        }
        
        .btn-audit {
            flex: 1;
            padding: 8px;
            border-radius: 8px;
            font-weight: 500;
            transition: all 0.3s ease;
        }
        
        .btn-approve {
            background-color: #198754;
            color: white;
            border: none;
        }
        
        .btn-approve:hover {
            background-color: #157347;
            color: white;
        }
        
        .btn-reject {
            background-color: #dc3545;
            color: white;
            border: none;
        }
        
        .btn-reject:hover {
            background-color: #bb2d3b;
            color: white;
        }
        
        .empty-state {
            text-align: center;
            padding: 40px;
            color: #6c757d;
        }
        
        .empty-state i {
            font-size: 3rem;
            display: block;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="#">
                <i class="fas fa-recycle me-2"></i>智能垃圾分类系统
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="home.jsp">
                            <i class="fas fa-home me-1"></i>首页
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="waste-list.jsp">
                            <i class="fas fa-list me-1"></i>垃圾分类列表
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="waste-audit.jsp">
                            <i class="fas fa-check-circle me-1"></i>审核管理
                        </a>
                    </li>
                </ul>
                <div class="navbar-nav">
                    <a class="nav-link" href="logout">
                        <i class="fas fa-sign-out-alt me-1"></i>退出
                    </a>
                </div>
            </div>
        </div>
    </nav>

    <div class="audit-header">
        <div class="container">
            <h2 class="mb-4"><i class="fas fa-tasks me-2"></i>审核管理</h2>
            <div class="row">
                <div class="col-md-4">
                    <div class="audit-stats">
                        <h3>
                            <i class="fas fa-hourglass-half me-2"></i>
                            <%= pendingCount %>
                        </h3>
                        <p>待审核</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="audit-stats">
                        <h3>
                            <i class="fas fa-check-circle me-2"></i>
                            <%= approvedCount %>
                        </h3>
                        <p>已通过</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="audit-stats">
                        <h3>
                            <i class="fas fa-times-circle me-2"></i>
                            <%= rejectedCount %>
                        </h3>
                        <p>已拒绝</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="container">
        <div class="row">
            <%
                try (Connection conn = DatabaseUtil.getConnection()) {
                    // 获取待审核的垃圾记录
                    String sql = "SELECT w.*, u.username FROM waste_items w " +
                               "JOIN users u ON w.user_id = u.user_id " +
                               "WHERE w.status = 'pending' " +
                               "ORDER BY w.create_time DESC";
                    
                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                        ResultSet rs = pstmt.executeQuery();
                        boolean hasResults = false;
                        
                        while (rs.next()) {
                            hasResults = true;
                            String category = rs.getString("category");
                            String categoryClass = "";
                            switch (category) {
                                case "可回收物":
                                    categoryClass = "recyclable";
                                    break;
                                case "有害垃圾":
                                    categoryClass = "harmful";
                                    break;
                                case "厨余垃圾":
                                    categoryClass = "kitchen";
                                    break;
                                default:
                                    categoryClass = "other";
                            }
            %>
                            <div class="col-md-6 col-lg-4">
                                <div class="audit-card">
                                    <img src="<%= rs.getString("image_url") %>" alt="<%= rs.getString("name") %>" class="waste-image">
                                    <span class="waste-category <%= categoryClass %>">
                                        <i class="fas fa-recycle me-1"></i><%= category %>
                                    </span>
                                    <h5 class="waste-title"><%= rs.getString("name") %></h5>
                                    <div class="waste-meta">
                                        <div>
                                            <i class="fas fa-user me-1"></i>
                                            上传者：<%= rs.getString("username") %>
                                        </div>
                                        <div>
                                            <i class="fas fa-clock me-1"></i>
                                            <%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(rs.getTimestamp("create_time")) %>
                                        </div>
                                    </div>
                                    <div class="audit-actions">
                                        <button class="btn btn-audit btn-approve" onclick="approveWaste(<%= rs.getInt("id") %>)">
                                            <i class="fas fa-check me-1"></i>通过
                                        </button>
                                        <button class="btn btn-audit btn-reject" onclick="showRejectModal(<%= rs.getInt("id") %>)">
                                            <i class="fas fa-times me-1"></i>拒绝
                                        </button>
                                    </div>
                                </div>
                            </div>
            <%
                        }
                        
                        if (!hasResults) {
            %>
                            <div class="col-12">
                                <div class="empty-state">
                                    <i class="fas fa-check-double"></i>
                                    <h4>暂无待审核记录</h4>
                                    <p>当前没有需要审核的垃圾分类记录</p>
                                </div>
                            </div>
            <%
                        }
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    out.println("<div class='alert alert-danger'>获取待审核记录失败：" + e.getMessage() + "</div>");
                }
            %>
        </div>
    </div>

    <!-- 拒绝原因模态框 -->
    <div class="modal fade" id="rejectModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">拒绝原因</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" id="rejectWasteId">
                    <div class="mb-3">
                        <label for="rejectReason" class="form-label">请输入拒绝原因：</label>
                        <textarea class="form-control" id="rejectReason" rows="3"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                    <button type="button" class="btn btn-danger" onclick="rejectWaste()">确认拒绝</button>
                </div>
            </div>
        </div>
    </div>

    <script src="js/jquery.min.js"></script>
    <script src="js/bootstrap.bundle.min.js"></script>
    <script>
        function approveWaste(id) {
            if (confirm('确定要通过这条记录吗？')) {
                $.post('waste/approve', { id: id }, function(response) {
                    if (response.success) {
                        location.reload();
                    } else {
                        alert('审核失败：' + response.message);
                    }
                });
            }
        }

        function showRejectModal(id) {
            $('#rejectWasteId').val(id);
            $('#rejectReason').val('');
            $('#rejectModal').modal('show');
        }

        function rejectWaste() {
            var id = $('#rejectWasteId').val();
            var reason = $('#rejectReason').val();

            if (!reason.trim()) {
                alert('请输入拒绝原因');
                return;
            }

            $.post('waste/reject', {
                id: id,
                reason: reason
            }, function(response) {
                if (response.success) {
                    $('#rejectModal').modal('hide');
                    location.reload();
                } else {
                    alert('拒绝失败：' + response.message);
                }
            });
        }
    </script>
</body>
</html>
