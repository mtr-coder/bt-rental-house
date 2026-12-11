package controller;

import model.bo.CsrfTokenUtil;
import model.dao.AppConfig;
import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Filter thiết lập UTF-8, Security Headers (CSP, X-Frame-Options, nosniff, Referrer-Policy),
 * khởi tạo CSRF token cho phiên làm việc và gắn header X-Served-By cho Load Balancing.
 */
public class SecurityHeadersFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        // Security Headers chuẩn OWASP
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "DENY");
        response.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
        response.setHeader("Permissions-Policy", "geolocation=(), microphone=(), camera=()");
        response.setHeader("Content-Security-Policy",
            "default-src 'self'; "
            + "script-src 'self'; "
            + "style-src 'self' https://fonts.googleapis.com https://cdn-uicons.flaticon.com 'unsafe-inline'; "
            + "font-src 'self' https://fonts.gstatic.com https://cdn-uicons.flaticon.com data:; "
            + "img-src 'self' https://images.unsplash.com https: data:; "
            + "frame-ancestors 'none'; "
            + "base-uri 'self'; "
            + "form-action 'self';");

        // Header định danh node Tomcat phục vụ request (chứng minh Load Balancing)
        String nodeId = AppConfig.getNodeId();
        response.setHeader("X-Served-By", nodeId);
        request.setAttribute("serverNodeId", nodeId);

        // Khởi tạo CSRF token sẵn sàng cho mọi form
        String uri = request.getRequestURI();
        if (!uri.contains("/assets/") && !uri.contains("/uploads/") && !uri.endsWith("/health")) {
            HttpSession session = request.getSession(true);
            CsrfTokenUtil.getOrCreateToken(session);
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
