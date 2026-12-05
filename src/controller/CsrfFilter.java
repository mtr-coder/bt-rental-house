package controller;

import java.io.IOException;
import model.bo.CsrfTokenUtil;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Filter kiểm tra CSRF token trên tất cả request thay đổi dữ liệu (POST/PUT/DELETE).
 */
public class CsrfFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String method = request.getMethod();
        if ("POST".equalsIgnoreCase(method) || "PUT".equalsIgnoreCase(method) || "DELETE".equalsIgnoreCase(method)) {
            if (!CsrfTokenUtil.isValid(request)) {
                request.setAttribute("errorCode", 403);
                request.setAttribute("errorTitle", "Yêu cầu không hợp lệ (CSRF Token)");
                request.setAttribute("errorMessage", "Phiên làm việc đã hết hạn hoặc mã bảo mật CSRF không khớp. Vui lòng tải lại trang và thử lại.");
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
