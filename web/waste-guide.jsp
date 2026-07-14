<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.hhy.util.DatabaseUtil" %>
<%@ page import="java.sql.SQLException" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>垃圾分类指南 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .guide-header {
            background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
            padding: 40px 0;
            margin-bottom: 30px;
            color: white;
            border-radius: 0 0 15px 15px;
        }
        .category-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
            transition: transform 0.3s ease;
        }
        .category-card:hover {
            transform: translateY(-5px);
        }
        .category-icon {
            font-size: 2.5rem;
            margin-bottom: 20px;
            width: 80px;
            height: 80px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
        }
        .recyclable .category-icon {
            background-color: #d1e7dd;
            color: #0f5132;
        }
        .hazardous .category-icon {
            background-color: #f8d7da;
            color: #842029;
        }
        .food .category-icon {
            background-color: #fff3cd;
            color: #664d03;
        }
        .other .category-icon {
            background-color: #e2e3e5;
            color: #41464b;
        }
        .example-list {
            list-style: none;
            padding: 0;
            margin: 20px 0;
        }
        .example-item {
            display: flex;
            align-items: center;
            padding: 10px;
            margin-bottom: 10px;
            background: #f8f9fa;
            border-radius: 10px;
            transition: all 0.3s ease;
        }
        .example-item:hover {
            background: #e9ecef;
            transform: translateX(5px);
        }
        .example-item i {
            margin-right: 10px;
            color: #0d6efd;
        }
        .tips-section {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-top: 30px;
            margin-bottom: 30px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .tip-card {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 15px;
            border-left: 4px solid #0d6efd;
        }
        .search-box {
            background: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 30px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .search-input {
            border-radius: 20px;
            padding: 10px 20px;
            border: 2px solid #e9ecef;
        }
        .search-input:focus {
            border-color: #0d6efd;
            box-shadow: none;
        }
        .category-nav {
            position: sticky;
            top: 20px;
            background: white;
            border-radius: 15px;
            padding: 20px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .category-nav-item {
            display: block;
            padding: 10px 15px;
            margin-bottom: 5px;
            border-radius: 10px;
            color: #212529;
            text-decoration: none;
            transition: all 0.3s ease;
        }
        .category-nav-item:hover {
            background: #e9ecef;
            color: #0d6efd;
        }
        .category-nav-item.active {
            background: #0d6efd;
            color: white;
        }
    </style>
</head>
<body>
    <%
        // 检查用户是否已登录
        String username = (String) session.getAttribute("username");
        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }
    %>
    
    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="active" value="waste-guide"/>
    </jsp:include>

    <div class="guide-header">
        <div class="container">
            <h1><i class="bi bi-book me-2"></i>垃圾分类指南</h1>
            <p class="lead">了解各类垃圾的正确分类方法，共同维护清洁环境</p>
        </div>
    </div>

    <div class="container">
        <div class="row">
            <div class="col-md-3">
                <div class="category-nav">
                    <h5 class="mb-3">快速导航</h5>
                    <a href="#recyclable" class="category-nav-item active">
                        <i class="bi bi-recycle me-2"></i>可回收物
                    </a>
                    <a href="#hazardous" class="category-nav-item">
                        <i class="bi bi-exclamation-triangle me-2"></i>有害垃圾
                    </a>
                    <a href="#food" class="category-nav-item">
                        <i class="bi bi-egg-fried me-2"></i>厨余垃圾
                    </a>
                    <a href="#other" class="category-nav-item">
                        <i class="bi bi-trash me-2"></i>其他垃圾
                    </a>
                </div>
            </div>

            <div class="col-md-9">
                <div class="search-box">
                    <input type="text" class="form-control search-input" id="searchInput" placeholder="搜索垃圾分类...">
                </div>

                <div id="recyclable" class="category-card recyclable">
                    <div class="category-icon">
                        <i class="bi bi-recycle"></i>
                    </div>
                    <h3>可回收物</h3>
                    <p>可以回收利用的垃圾，包括纸类、塑料、金属、玻璃等</p>
                    <ul class="example-list">
                        <li class="example-item"><i class="bi bi-check2"></i>废纸：报纸、杂志、纸箱</li>
                        <li class="example-item"><i class="bi bi-check2"></i>塑料：饮料瓶、食品包装</li>
                        <li class="example-item"><i class="bi bi-check2"></i>金属：易拉罐、废旧金属</li>
                        <li class="example-item"><i class="bi bi-check2"></i>玻璃：玻璃瓶、玻璃制品</li>
                    </ul>
                </div>

                <div id="hazardous" class="category-card hazardous">
                    <div class="category-icon">
                        <i class="bi bi-exclamation-triangle"></i>
                    </div>
                    <h3>有害垃圾</h3>
                    <p>对人体健康或自然环境造成直接或潜在危害的垃圾</p>
                    <ul class="example-list">
                        <li class="example-item"><i class="bi bi-check2"></i>电池：干电池、纽扣电池</li>
                        <li class="example-item"><i class="bi bi-check2"></i>灯管：荧光灯管、节能灯</li>
                        <li class="example-item"><i class="bi bi-check2"></i>药品：过期药品、药物包装</li>
                        <li class="example-item"><i class="bi bi-check2"></i>化学品：油漆、溶剂</li>
                    </ul>
                </div>

                <div id="food" class="category-card food">
                    <div class="category-icon">
                        <i class="bi bi-egg-fried"></i>
                    </div>
                    <h3>厨余垃圾</h3>
                    <p>日常生活中产生的食物残渣、果皮等易腐烂的生物质废物</p>
                    <ul class="example-list">
                        <li class="example-item"><i class="bi bi-check2"></i>食物残渣：剩菜剩饭</li>
                        <li class="example-item"><i class="bi bi-check2"></i>果皮：水果皮、蔬菜叶</li>
                        <li class="example-item"><i class="bi bi-check2"></i>茶渣：茶叶渣、咖啡渣</li>
                        <li class="example-item"><i class="bi bi-check2"></i>骨头：鱼骨、肉骨</li>
                    </ul>
                </div>

                <div id="other" class="category-card other">
                    <div class="category-icon">
                        <i class="bi bi-trash"></i>
                    </div>
                    <h3>其他垃圾</h3>
                    <p>除可回收物、有害垃圾、厨余垃圾以外的其他生活废弃物</p>
                    <ul class="example-list">
                        <li class="example-item"><i class="bi bi-check2"></i>卫生用品：纸巾、卫生纸</li>
                        <li class="example-item"><i class="bi bi-check2"></i>污染物品：污染的包装物</li>
                        <li class="example-item"><i class="bi bi-check2"></i>破损物品：陶瓷碎片</li>
                        <li class="example-item"><i class="bi bi-check2"></i>其他：烟蒂、灰尘</li>
                    </ul>
                </div>

                <div class="tips-section">
                    <h4><i class="bi bi-lightbulb me-2"></i>分类小贴士</h4>
                    <div class="tip-card">
                        <h5>清洁处理</h5>
                        <p>投放前请将垃圾中的残留物清理干净，避免污染其他可回收物。</p>
                    </div>
                    <div class="tip-card">
                        <h5>分类投放</h5>
                        <p>请按照指定类别投放垃圾，不要混合投放不同类别的垃圾。</p>
                    </div>
                    <div class="tip-card">
                        <h5>减少浪费</h5>
                        <p>尽量减少一次性用品的使用，选择可重复使用的物品。</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 积分排行榜 -->
    <div class="guide-section">
        <h2 class="text-center mb-4">积分排行榜</h2>
        <div class="table-responsive">
            <table class="table table-hover">
                <thead>
                    <tr>
                        <th>排名</th>
                        <th>用户名</th>
                        <th>积分</th>
                        <th>贡献数量</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try (Connection conn = DatabaseUtil.getConnection()) {
                            String sql = "SELECT u.username, u.points, " +
                                       "(SELECT COUNT(*) FROM waste_items w WHERE w.user_id = u.user_id) as contributions " +
                                       "FROM users u ORDER BY u.points DESC LIMIT 10";
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery(sql);
                            int rank = 1;
                            while (rs.next()) {
                    %>
                                <tr>
                                    <td><%= rank++ %></td>
                                    <td><%= rs.getString("username") %></td>
                                    <td><%= rs.getInt("points") %></td>
                                    <td><%= rs.getInt("contributions") %></td>
                                </tr>
                    <%
                            }
                        } catch (SQLException e) {
                            e.printStackTrace();
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>

    <script src="js/bootstrap.bundle.min.js"></script>
    <script>
        // 滚动监听
        document.addEventListener('DOMContentLoaded', function() {
            const sections = document.querySelectorAll('.category-card');
            const navItems = document.querySelectorAll('.category-nav-item');

            window.addEventListener('scroll', function() {
                let current = '';
                sections.forEach(section => {
                    const sectionTop = section.offsetTop;
                    if (pageYOffset >= sectionTop - 200) {
                        current = section.getAttribute('id');
                    }
                });

                navItems.forEach(item => {
                    item.classList.remove('active');
                    if (item.getAttribute('href').slice(1) === current) {
                        item.classList.add('active');
                    }
                });
            });
        });

        // 搜索功能
        document.getElementById('searchInput').addEventListener('input', function(e) {
            const searchTerm = e.target.value.toLowerCase();
            const items = document.querySelectorAll('.example-item');
            
            items.forEach(item => {
                const text = item.textContent.toLowerCase();
                if (text.includes(searchTerm)) {
                    item.style.display = 'flex';
                } else {
                    item.style.display = 'none';
                }
            });
        });
    </script>
</body>
</html>
