<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>首页 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .hero-section {
            background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
            padding: 80px 0;
            margin-bottom: 40px;
            color: white;
            text-align: center;
        }
        .hero-title {
            font-size: 2.5rem;
            margin-bottom: 20px;
            font-weight: 600;
        }
        .hero-subtitle {
            font-size: 1.2rem;
            opacity: 0.9;
            max-width: 600px;
            margin: 0 auto;
        }
        .feature-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
            transition: transform 0.3s ease;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .feature-card:hover {
            transform: translateY(-5px);
        }
        .feature-icon {
            font-size: 2.5rem;
            color: #0d6efd;
            margin-bottom: 20px;
        }
        .stats-section {
            background: white;
            padding: 40px 0;
            margin: 40px 0;
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .stat-item {
            text-align: center;
            padding: 20px;
        }
        .stat-number {
            font-size: 2rem;
            font-weight: 600;
            color: #0d6efd;
            margin-bottom: 10px;
        }
        .stat-label {
            color: #6c757d;
            font-size: 1rem;
        }
        .recent-uploads {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
            margin-bottom: 40px;
        }
        .table th {
            border-top: none;
        }
        .action-buttons .btn {
            padding: 8px 20px;
            border-radius: 8px;
            margin: 5px;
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
    %>
    
    <jsp:include page="/WEB-INF/includes/navbar.jsp">
        <jsp:param name="active" value="home"/>
    </jsp:include>

    <div class="hero-section">
        <div class="container">
            <h1 class="hero-title">智能垃圾分类系统</h1>
            <p class="hero-subtitle">让垃圾分类变得简单而有趣，共同创造更清洁的环境</p>
        </div>
    </div>

    <div class="container">
        <div class="row">
            <div class="col-md-4">
                <div class="feature-card">
                    <i class="bi bi-upload feature-icon"></i>
                    <h3>上传图片</h3>
                    <p>上传垃圾图片，获取智能分类建议</p>
                    <a href="${pageContext.request.contextPath}/waste-upload.jsp" class="btn btn-primary">立即上传</a>
                </div>
            </div>
            <div class="col-md-4">
                <div class="feature-card">
                    <i class="bi bi-book feature-icon"></i>
                    <h3>分类指南</h3>
                    <p>了解各类垃圾的正确分类方法</p>
                    <a href="${pageContext.request.contextPath}/waste-guide.jsp" class="btn btn-primary">查看指南</a>
                </div>
            </div>
            <div class="col-md-4">
                <div class="feature-card">
                    <i class="bi bi-star feature-icon"></i>
                    <h3>积分奖励</h3>
                    <p>参与分类，赚取积分兑换奖励</p>
                    <a href="${pageContext.request.contextPath}/points-history.jsp" class="btn btn-primary">我的积分</a>
                </div>
            </div>
        </div>

        <div class="stats-section">
            <div class="container">
                <div class="row">
                    <div class="col-md-3">
                        <div class="stat-item">
                            <div class="stat-number" id="totalUsers">0</div>
                            <div class="stat-label">注册用户</div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-item">
                            <div class="stat-number" id="totalUploads">0</div>
                            <div class="stat-label">上传图片</div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-item">
                            <div class="stat-number" id="totalClassified">0</div>
                            <div class="stat-label">已分类</div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="stat-item">
                            <div class="stat-number" id="totalPoints">0</div>
                            <div class="stat-label">积分发放</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="recent-uploads">
            <h3 class="mb-4">最近上传</h3>
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>名称</th>
                            <th>分类</th>
                            <th>状态</th>
                            <th>上传时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody id="recentUploadsTable">
                        <!-- 动态加载的内容 -->
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // 模拟加载统计数据
        function animateNumber(element, target) {
            let current = 0;
            const increment = target / 30;
            const timer = setInterval(() => {
                current += increment;
                if (current >= target) {
                    current = target;
                    clearInterval(timer);
                }
                element.textContent = Math.round(current);
            }, 50);
        }

        // 页面加载完成后执行动画
        document.addEventListener('DOMContentLoaded', () => {
            animateNumber(document.getElementById('totalUsers'), 1234);
            animateNumber(document.getElementById('totalUploads'), 5678);
            animateNumber(document.getElementById('totalClassified'), 4321);
            animateNumber(document.getElementById('totalPoints'), 9876);
        });
    </script>
</body>
</html>