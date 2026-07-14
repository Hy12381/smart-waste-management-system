<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.hhy.util.DatabaseUtil" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%
    // 检查用户是否登录
    Object userId = session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>垃圾分类列表 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .search-section {
            background: white;
            padding: 1.5rem;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            margin-bottom: 2rem;
            margin-top: 2rem;
        }
        .waste-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            margin-bottom: 1.5rem;
            transition: transform 0.2s;
        }
        .waste-card:hover {
            transform: translateY(-3px);
        }
        .waste-image {
            width: 100%;
            height: 200px;
            object-fit: cover;
            border-top-left-radius: 8px;
            border-top-right-radius: 8px;
        }
        .waste-info {
            padding: 1rem;
        }
        .status-approved {
            background-color: #4caf50;
            color: white;
        }
        .status-pending {
            background-color: #ff9800;
            color: white;
        }
        .category-recyclable {
            background-color: #2196f3;
            color: white;
        }
        .category-harmful {
            background-color: #f44336;
            color: white;
        }
        .category-kitchen {
            background-color: #4caf50;
            color: white;
        }
        .category-other {
            background-color: #9e9e9e;
            color: white;
        }
        .badge {
            padding: 0.5em 1em;
            border-radius: 4px;
            font-weight: normal;
        }
        .points-badge {
            background-color: #ff9800;
            color: white;
        }
    </style>
</head>
<body>
    <!-- 引入导航栏 -->
    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="active" value="waste-list"/>
    </jsp:include>

    <div class="container">
        <!-- 搜索和筛选区域 -->
        <div class="search-section">
            <form id="searchForm" action="waste-list.jsp" method="get">
                <div class="row g-3">
                    <div class="col-md-4">
                        <div class="input-group">
                            <span class="input-group-text"><i class="fa fa-search"></i></span>
                            <input type="text" class="form-control" name="search" placeholder="搜索垃圾名称..." 
                                   value="<%= request.getParameter("search") != null ? request.getParameter("search") : "" %>">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <select class="form-select" name="category" id="categoryFilter">
                            <option value="">所有分类</option>
                            <option value="可回收物" <%= "可回收物".equals(request.getParameter("category")) ? "selected" : "" %>>可回收物</option>
                            <option value="有害垃圾" <%= "有害垃圾".equals(request.getParameter("category")) ? "selected" : "" %>>有害垃圾</option>
                            <option value="厨余垃圾" <%= "厨余垃圾".equals(request.getParameter("category")) ? "selected" : "" %>>厨余垃圾</option>
                            <option value="其他垃圾" <%= "其他垃圾".equals(request.getParameter("category")) ? "selected" : "" %>>其他垃圾</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <select class="form-select" name="status" id="statusFilter">
                            <option value="">所有状态</option>
                            <option value="approved" <%= "approved".equals(request.getParameter("status")) ? "selected" : "" %>>已通过</option>
                            <option value="pending" <%= "pending".equals(request.getParameter("status")) ? "selected" : "" %>>待审核</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <button type="submit" class="btn btn-primary w-100">
                            <i class="fa fa-search"></i> 搜索
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <!-- 垃圾列表 -->
        <div class="row">
            <%
                int pageSize = 6; // 每页显示的记录数
                int currentPage = 1;
                try {
                    currentPage = Integer.parseInt(request.getParameter("page"));
                } catch (Exception e) {
                    // 如果参数不存在或无效，使用默认值1
                }

                try (Connection conn = DatabaseUtil.getConnection()) {
                    StringBuilder sqlBuilder = new StringBuilder(
                        "SELECT w.*, u.username FROM waste_items w " +
                        "LEFT JOIN users u ON w.user_id = u.user_id"
                    );
                    
                    List<String> conditions = new ArrayList<>();
                    
                    String search = request.getParameter("search");
                    if (search != null && !search.trim().isEmpty()) {
                        conditions.add("w.name LIKE ?");
                    }
                    
                    String category = request.getParameter("category");
                    if (category != null && !category.trim().isEmpty()) {
                        conditions.add("w.category = ?");
                    }
                    
                    String status = request.getParameter("status");
                    if (status != null && !status.trim().isEmpty()) {
                        conditions.add("w.status = ?");
                    }
                    
                    // 移除用户ID限制
                    /*if (!"admin".equals(session.getAttribute("role"))) {
                        conditions.add("w.user_id = ?");
                    }*/
                    
                    // 添加WHERE子句
                    if (!conditions.isEmpty()) {
                        sqlBuilder.append(" WHERE ").append(String.join(" AND ", conditions));
                    }
                    
                    sqlBuilder.append(" ORDER BY w.create_time DESC LIMIT ? OFFSET ?");
                    
                    // 构建计数SQL
                    String countSql = sqlBuilder.toString();
                    countSql = "SELECT COUNT(*) FROM (" + countSql.replace(" LIMIT ? OFFSET ?", "") + ") AS temp";
                    
                    PreparedStatement countStmt = conn.prepareStatement(countSql);
                    int paramIndex = 1;
                    
                    if (search != null && !search.trim().isEmpty()) {
                        countStmt.setString(paramIndex++, "%" + search + "%");
                    }
                    if (category != null && !category.trim().isEmpty()) {
                        countStmt.setString(paramIndex++, category);
                    }
                    if (status != null && !status.trim().isEmpty()) {
                        countStmt.setString(paramIndex++, status);
                    }
                    // 移除用户ID限制
                    /*if (!"admin".equals(session.getAttribute("role"))) {
                        countStmt.setInt(paramIndex++, (int)userId);
                    }*/
                    
                    ResultSet countRs = countStmt.executeQuery();
                    countRs.next();
                    int totalRecords = countRs.getInt(1);
                    int totalPages = (int) Math.ceil((double) totalRecords / pageSize);

                    // 获取分页数据
                    PreparedStatement pstmt = conn.prepareStatement(sqlBuilder.toString());
                    paramIndex = 1;
                    
                    if (search != null && !search.trim().isEmpty()) {
                        pstmt.setString(paramIndex++, "%" + search + "%");
                    }
                    if (category != null && !category.trim().isEmpty()) {
                        pstmt.setString(paramIndex++, category);
                    }
                    if (status != null && !status.trim().isEmpty()) {
                        pstmt.setString(paramIndex++, status);
                    }
                    // 移除用户ID限制
                    /*if (!"admin".equals(session.getAttribute("role"))) {
                        pstmt.setInt(paramIndex++, (int)userId);
                    }*/
                    
                    pstmt.setInt(paramIndex++, pageSize);
                    pstmt.setInt(paramIndex, (currentPage - 1) * pageSize);

                    ResultSet rs = pstmt.executeQuery();
                    boolean hasRecords = false;

                    while (rs.next()) {
                        hasRecords = true;
                        String itemCategory = rs.getString("category");
                        String itemStatus = rs.getString("status");
                        String categoryClass = "";
                        switch (itemCategory) {
                            case "可回收物": categoryClass = "category-recyclable"; break;
                            case "有害垃圾": categoryClass = "category-harmful"; break;
                            case "厨余垃圾": categoryClass = "category-kitchen"; break;
                            default: categoryClass = "category-other";
                        }
            %>
                        <div class="col-md-4">
                            <div class="waste-card">
                                <img src="<%= rs.getString("image_url") %>" class="waste-image" alt="<%= rs.getString("name") %>">
                                <div class="waste-info">
                                    <div class="d-flex justify-content-between align-items-center mb-2">
                                        <h5 class="mb-0"><%= rs.getString("name") %></h5>
                                        <span class="badge <%= itemStatus.equals("approved") ? "status-approved" : "status-pending" %>">
                                            <%= itemStatus.equals("approved") ? "已通过" : "待审核" %>
                                        </span>
                                    </div>
                                    <div class="mb-2">
                                        <span class="badge <%= categoryClass %>"><%= itemCategory %></span>
                                        <% if (rs.getInt("points") > 0) { %>
                                            <span class="badge points-badge ms-1">
                                                <i class="fa fa-star"></i> <%= rs.getInt("points") %>分
                                            </span>
                                        <% } %>
                                    </div>
                                    <p class="text-muted small mb-2">
                                        <i class="fa fa-user"></i> <%= rs.getString("username") %><br>
                                        <i class="fa fa-clock-o"></i> <%= rs.getTimestamp("create_time") %>
                                    </p>
                                    <% 
                                    // 只有管理员或记录的创建者可以编辑和删除
                                    if ("admin".equals(session.getAttribute("role")) || 
                                        userId.toString().equals(rs.getString("user_id"))) { 
                                    %>
                                    <div class="d-flex justify-content-between align-items-center">
                                        <button class="btn btn-sm btn-outline-primary" onclick="editWaste(<%= rs.getInt("id") %>)">
                                            <i class="fa fa-edit"></i> 编辑
                                        </button>
                                        <button class="btn btn-sm btn-outline-danger" onclick="deleteWaste(<%= rs.getInt("id") %>)">
                                            <i class="fa fa-trash"></i> 删除
                                        </button>
                                    </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
            <%
                    }
                    
                    if (!hasRecords) {
            %>
                        <div class="col-12 text-center py-5">
                            <i class="fa fa-search fa-3x text-muted mb-3"></i>
                            <h4 class="text-muted">未找到相关记录</h4>
                            <p class="text-muted">请尝试使用其他搜索条件</p>
                        </div>
            <%
                    } else {
            %>
                        <!-- 分页导航 -->
                        <div class="col-12">
                            <nav aria-label="Page navigation" class="mt-4">
                                <ul class="pagination justify-content-center">
                                    <li class="page-item <%= currentPage == 1 ? "disabled" : "" %>">
                                        <a class="page-link" href="waste-list.jsp?page=<%= currentPage-1 %><%= request.getParameter("search") != null ? "&search=" + request.getParameter("search") : "" %><%= request.getParameter("category") != null ? "&category=" + request.getParameter("category") : "" %><%= request.getParameter("status") != null ? "&status=" + request.getParameter("status") : "" %>">
                                            <i class="fa fa-chevron-left"></i>
                                        </a>
                                    </li>
                                    
                                    <% for(int i = 1; i <= totalPages; i++) { %>
                                        <li class="page-item <%= currentPage == i ? "active" : "" %>">
                                            <a class="page-link" href="waste-list.jsp?page=<%= i %><%= request.getParameter("search") != null ? "&search=" + request.getParameter("search") : "" %><%= request.getParameter("category") != null ? "&category=" + request.getParameter("category") : "" %><%= request.getParameter("status") != null ? "&status=" + request.getParameter("status") : "" %>">
                                                <%= i %>
                                            </a>
                                        </li>
                                    <% } %>
                                    
                                    <li class="page-item <%= currentPage == totalPages ? "disabled" : "" %>">
                                        <a class="page-link" href="waste-list.jsp?page=<%= currentPage+1 %><%= request.getParameter("search") != null ? "&search=" + request.getParameter("search") : "" %><%= request.getParameter("category") != null ? "&category=" + request.getParameter("category") : "" %><%= request.getParameter("status") != null ? "&status=" + request.getParameter("status") : "" %>">
                                            <i class="fa fa-chevron-right"></i>
                                        </a>
                                    </li>
                                </ul>
                            </nav>
                        </div>
            <%
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    out.println("<div class='alert alert-danger'>获取垃圾分类列表失败：" + e.getMessage() + "</div>");
                }
            %>
        </div>
    </div>

    <script src="js/jquery.min.js"></script>
    <script src="js/bootstrap.bundle.min.js"></script>
    <script>
        function editWaste(id) {
            window.location.href = 'waste-edit.jsp?id=' + id;
        }
        
        function deleteWaste(id) {
            if (confirm('确定要删除这条记录吗？')) {
                $.post('waste/delete', { wasteId: id }, function(response) {
                    if (response.success) {
                        location.reload();
                    } else {
                        alert('删除失败：' + response.message);
                    }
                });
            }
        }

        // 实时筛选
        $('#categoryFilter, #statusFilter').on('change', function() {
            $('#searchForm').submit();
        });
    </script>
</body>
</html>