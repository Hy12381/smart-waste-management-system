<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Objects" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.hhy.util.DatabaseUtil" %>
<%
    String active = request.getParameter("active");
    if (active == null) active = "";
    
    // 获取用户信息
    Object userId = session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
    boolean isLoggedIn = userId != null && username != null;
    
    String role = (String) session.getAttribute("role");
    
    // Debug information
    System.out.println("\nNavbar.jsp - Session Attributes:");
    System.out.println("Username: " + username);
    System.out.println("Role: " + role);
    System.out.println("Session ID: " + session.getId());
%>

<style>
    .navbar {
        background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
        padding: 1.2rem 0;
        box-shadow: 0 4px 15px rgba(0,0,0,0.1);
    }
    .navbar-brand {
        font-weight: 600;
        font-size: 1.5rem;
        color: white !important;
        display: flex;
        align-items: center;
        gap: 10px;
        padding: 0.5rem 0;
    }
    .navbar-brand i {
        font-size: 1.8rem;
    }
    .nav-link {
        color: rgba(255,255,255,0.9) !important;
        font-weight: 500;
        padding: 0.8rem 1.2rem !important;
        border-radius: 8px;
        transition: all 0.3s ease;
        position: relative;
        font-size: 1.1rem;
        margin: 0 0.2rem;
    }
    .nav-link:hover {
        color: white !important;
        background: rgba(255,255,255,0.15);
        transform: translateY(-1px);
    }
    .nav-link.active {
        color: white !important;
        background: rgba(255,255,255,0.2);
        box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    }
    .nav-link i {
        margin-right: 6px;
        font-size: 1.1rem;
    }
    .user-info {
        display: flex;
        align-items: center;
        color: white;
        padding: 0.5rem 1rem;
        background: rgba(255,255,255,0.1);
        border-radius: 30px;
        margin-right: 1rem;
    }
    .user-info .avatar {
        width: 35px;
        height: 35px;
        border-radius: 50%;
        background: rgba(255,255,255,0.2);
        display: flex;
        align-items: center;
        justify-content: center;
        margin-right: 10px;
        box-shadow: 0 2px 5px rgba(0,0,0,0.1);
    }
    .user-info .avatar i {
        font-size: 1.2rem;
        color: white;
    }
    .user-info span {
        font-weight: 500;
        font-size: 1.1rem;
    }
    .navbar-toggler {
        border: none;
        padding: 0.5rem;
        border-radius: 8px;
        background: rgba(255,255,255,0.1);
    }
    .navbar-toggler:focus {
        box-shadow: none;
        outline: none;
    }
    .navbar-toggler-icon {
        background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 30 30'%3e%3cpath stroke='rgba%28255, 255, 255, 0.9%29' stroke-linecap='round' stroke-miterlimit='10' stroke-width='2' d='M4 7h22M4 15h22M4 23h22'/%3e%3c/svg%3e");
    }
    @media (max-width: 991.98px) {
        .navbar-collapse {
            background: rgba(255,255,255,0.05);
            border-radius: 10px;
            padding: 1rem;
            margin-top: 1rem;
        }
        .nav-link {
            padding: 0.8rem 1rem !important;
        }
        .user-info {
            margin: 1rem 0;
        }
    }
</style>

<nav class="navbar navbar-expand-lg">
    <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/home.jsp">
            <i class="bi bi-recycle me-2"></i>智能垃圾分类系统
        </a>
        
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav me-auto">
                <li class="nav-item">
                    <a class="nav-link ${param.active == 'home' ? 'active' : ''}" href="${pageContext.request.contextPath}/home.jsp">
                        <i class="bi bi-house-door me-1"></i>首页
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link ${param.active == 'waste-list' ? 'active' : ''}" href="${pageContext.request.contextPath}/waste-list.jsp">
                        <i class="bi bi-list-ul me-1"></i>垃圾分类列表
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link ${param.active == 'waste-upload' ? 'active' : ''}" href="${pageContext.request.contextPath}/waste-upload.jsp">
                        <i class="bi bi-upload me-1"></i>垃圾上传
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link ${param.active == 'statistics' ? 'active' : ''}" href="${pageContext.request.contextPath}/statistics.jsp">
                        <i class="bi bi-graph-up me-1"></i>数据统计
                    </a>
                </li>
                
                <%-- 积分菜单项 --%>
                <li class="nav-item">
                    <a class="nav-link ${param.active == 'points' ? 'active' : ''}" 
                       href="${pageContext.request.contextPath}/points-history">
                        <i class="bi bi-star me-1"></i>我的积分
                    </a>
                </li>
                
                <%-- 管理员菜单项 --%>
                <% if ("admin".equals(role)) { %>
                <li class="nav-item">
                    <a class="nav-link ${param.active == 'waste-audit' ? 'active' : ''}" href="${pageContext.request.contextPath}/waste-audit.jsp">
                        <i class="bi bi-shield-check me-1"></i>审核管理
                    </a>
                </li>
                <% } %>
            </ul>
            
            <div class="user-menu">
                <% if (isLoggedIn) { %>
                    <div class="dropdown">
                        <a class="user-avatar" href="#" id="userDropdown" role="button" data-bs-toggle="dropdown">
                            <%= username.substring(0, 1).toUpperCase() %>
                        </a>
                        <ul class="dropdown-menu dropdown-menu-end">
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/points-history">积分记录</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/logout">退出登录</a></li>
                        </ul>
                    </div>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="btn-login">登录</a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="btn-register">注册</a>
                <% } %>
            </div>
        </div>
    </div>
</nav>
