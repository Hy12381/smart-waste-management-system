<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.hhy.util.DatabaseUtil" %>
<%@ page import="com.hhy.model.WasteItem" %>
<!DOCTYPE html>
<html>
<head>
    <title>编辑垃圾信息 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <style>
        .edit-form {
            max-width: 600px;
            margin: 40px auto;
            padding: 20px;
            background: white;
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .form-label {
            font-weight: 500;
            color: #212529;
            margin-bottom: 8px;
        }
        .form-control {
            border: 1px solid #dee2e6;
            border-radius: 8px;
            padding: 12px;
            margin-bottom: 20px;
        }
        .form-control:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 0 0.2rem rgba(13,110,253,0.25);
        }
        .current-image {
            width: 200px;
            height: 200px;
            object-fit: cover;
            border-radius: 8px;
            margin-bottom: 20px;
        }
        .btn-primary {
            background: #0d6efd;
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-weight: 500;
            transition: all 0.3s ease;
        }
        .btn-primary:hover {
            background: #0b5ed7;
            transform: translateY(-2px);
        }
    </style>
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="active" value="waste-list"/>
    </jsp:include>

    <div class="container">
        <%
            // 检查用户是否登录
            Integer userId = (Integer) session.getAttribute("userId");
            if (userId == null) {
                response.sendRedirect("login.jsp");
                return;
            }

            // 获取要编辑的记录ID
            String wasteId = request.getParameter("id");
            if (wasteId == null || wasteId.trim().isEmpty()) {
                out.println("<div class='alert alert-danger'>缺少垃圾ID</div>");
                return;
            }

            WasteItem waste = null;
            try (Connection conn = DatabaseUtil.getConnection()) {
                String sql = "SELECT * FROM waste_items WHERE id = ? AND user_id = ?";
                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setInt(1, Integer.parseInt(wasteId));
                    pstmt.setInt(2, userId);
                    ResultSet rs = pstmt.executeQuery();

                    if (rs.next()) {
                        waste = new WasteItem();
                        waste.setId(rs.getInt("id"));
                        waste.setName(rs.getString("name"));
                        waste.setDescription(rs.getString("description"));
                        waste.setCategory(rs.getString("category"));
                        waste.setImageUrl(rs.getString("image_url"));
                    }
                }
            } catch (Exception e) {
                out.println("<div class='alert alert-danger'>加载数据失败：" + e.getMessage() + "</div>");
                return;
            }

            if (waste == null) {
                out.println("<div class='alert alert-danger'>记录不存在或无权编辑</div>");
                return;
            }
        %>

        <div class="edit-form">
            <h2 class="mb-4">编辑垃圾信息</h2>
            <form id="editForm" method="post" action="waste/edit" enctype="multipart/form-data">
                <input type="hidden" name="wasteId" value="<%= waste.getId() %>">
                
                <div class="mb-3">
                    <label class="form-label">当前图片</label>
                    <div>
                        <img src="<%= waste.getImageUrl() %>" class="current-image" alt="<%= waste.getName() %>">
                    </div>
                    <label class="form-label">更换图片（可选）</label>
                    <input type="file" class="form-control" name="image" accept="image/*">
                </div>

                <div class="mb-3">
                    <label class="form-label">名称</label>
                    <input type="text" class="form-control" name="name" value="<%= waste.getName() %>" required>
                </div>

                <div class="mb-3">
                    <label class="form-label">类别</label>
                    <select class="form-control" name="category" required>
                        <option value="可回收物" <%= waste.getCategory().equals("可回收物") ? "selected" : "" %>>可回收物</option>
                        <option value="有害垃圾" <%= waste.getCategory().equals("有害垃圾") ? "selected" : "" %>>有害垃圾</option>
                        <option value="厨余垃圾" <%= waste.getCategory().equals("厨余垃圾") ? "selected" : "" %>>厨余垃圾</option>
                        <option value="其他垃圾" <%= waste.getCategory().equals("其他垃圾") ? "selected" : "" %>>其他垃圾</option>
                    </select>
                </div>

                <div class="mb-3">
                    <label class="form-label">描述</label>
                    <textarea class="form-control" name="description" rows="4"><%= waste.getDescription() %></textarea>
                </div>

                <div class="d-grid">
                    <button type="submit" class="btn btn-primary">保存修改</button>
                </div>
            </form>
        </div>
    </div>

    <script src="js/bootstrap.bundle.min.js"></script>
    <script>
        document.getElementById('editForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new FormData(this);
            
            fetch(this.action, {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('修改成功');
                    window.location.href = 'waste-list.jsp';
                } else {
                    alert('修改失败：' + data.message);
                }
            })
            .catch(error => {
                alert('修改失败：' + error);
            });
        });
    </script>
</body>
</html>
