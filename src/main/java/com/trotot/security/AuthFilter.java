package com.trotot.security;

import com.trotot.model.User;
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
 * Filter phân quyền theo vai trò (RBAC: GUEST, USER, ADMIN).
 *  - /user/*  : Yêu cầu đã đăng nhập (USER hoặc ADMIN). Guest bị chuyển về /login.
 *  - /admin/* : Yêu cầu vai trò ADMIN. Guest bị chuyển về /login, User bị trả về 403 Forbidden.
 */
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String contextPath = request.getContextPath();
        String path = request.getRequestURI().substring(contextPath.length());

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        boolean requiresAdmin = path.startsWith("/admin");
        boolean requiresUser = path.startsWith("/user");

        if (requiresAdmin || requiresUser) {
            if (currentUser == null) {
                String returnUrl = request.getRequestURI();
                if (request.getQueryString() != null) {
                    returnUrl += "?" + request.getQueryString();
                }
                HttpSession newSession = request.getSession(true);
                newSession.setAttribute("flashWarning", "Vui lòng đăng nhập để tiếp tục.");
                newSession.setAttribute("returnUrl", returnUrl);
                response.sendRedirect(contextPath + "/login");
                return;
            }

            if (!"ACTIVE".equals(currentUser.getStatus())) {
                session.invalidate();
                response.sendRedirect(contextPath + "/login?locked=1");
                return;
            }

            if (requiresAdmin && !currentUser.isAdmin()) {
                request.setAttribute("errorCode", 403);
                request.setAttribute("errorTitle", "Không có quyền truy cập");
                request.setAttribute("errorMessage", "Khu vực này chỉ dành cho Quản trị viên (ADMIN). Tài khoản của bạn hiện thuộc quyền Thành viên (USER).");
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                request.getRequestDispatcher("/WEB-INF/views/error.jsp").forward(request, response);
                return;
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
