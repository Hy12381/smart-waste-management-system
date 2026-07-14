package com.hhy.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.List;

/**
 * 认证过滤器
 * 实现了对Web请求的权限控制：
 * 1. 拦截所有Web请求
 * 2. 验证用户是否已登录
 * 3. 控制资源访问权限
 * 4. 处理未授权访问
 */
@WebFilter("/*")
public class AuthenticationFilter implements Filter {
    
    /**
     * 公共资源列表
     * 这些资源可以在未登录状态下访问
     * 包括：
     * 1. 登录/注册页面
     * 2. 静态资源（CSS/JS/图片）
     * 3. 错误页面
     * 4. 首页
     */
    private static final List<String> PUBLIC_RESOURCES = Arrays.asList(
        "/login.jsp",
        "/register.jsp",
        "/login",
        "/register",
        "/css/",
        "/js/",
        "/images/",
        "/home.jsp",
        "/",
        "/error/404.jsp",
        "/error/500.jsp"
    );
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // 过滤器初始化，无需特殊配置
    }
    
    /**
     * 请求过滤方法
     * 实现了以下功能：
     * 1. 判断请求资源是否需要认证
     * 2. 验证用户会话状态
     * 3. 根据权限决定是否放行
     * 4. 处理未授权访问重定向
     * 
     * @param request ServletRequest 请求对象
     * @param response ServletResponse 响应对象
     * @param chain FilterChain 过滤器链
     */
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        
        String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());
        
        // 检查是否是公共资源
        if (isPublicResource(path)) {
            // 公共资源直接放行
            chain.doFilter(request, response);
            return;
        }
        
        // 获取用户会话
        HttpSession session = httpRequest.getSession(false);
        
        // 验证用户是否已登录
        if (session == null || session.getAttribute("userId") == null) {
            // 用户未登录，重定向到登录页面
            System.out.println("Unauthorized access attempt to: " + path);
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login.jsp");
            return;
        }
        
        // 验证管理员权限（针对特定页面）
        if (path.startsWith("/admin/") && !"admin".equals(session.getAttribute("role"))) {
            // 非管理员用户访问管理员页面，重定向到403页面
            System.out.println("Unauthorized admin access attempt by user: " + session.getAttribute("userId"));
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/error/403.jsp");
            return;
        }
        
        // 放行请求
        chain.doFilter(request, response);
    }
    
    /**
     * 判断请求资源是否为公共资源
     * 原理：
     * 1. 检查请求路径是否在公共资源列表中
     * 2. 检查是否是静态资源
     * 
     * @param path 请求路径
     * @return 是否是公共资源
     */
    private boolean isPublicResource(String path) {
        // 检查是否在公共资源列表中
        if (PUBLIC_RESOURCES.contains(path)) {
            return true;
        }
        
        // 检查是否是静态资源路径
        return PUBLIC_RESOURCES.stream()
            .filter(res -> res.endsWith("/"))
            .anyMatch(path::startsWith);
    }
    
    @Override
    public void destroy() {
        // 过滤器销毁，无需特殊处理
    }
}
