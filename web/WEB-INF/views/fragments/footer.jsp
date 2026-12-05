<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
</main>
<footer class="site-footer">
    <div class="container footer-inner">
        <div>
            <strong>TroTot</strong> — Hệ thống Tìm kiếm Nhà trọ JSP-Servlet MVC (Phân quyền Guest / User / Admin · Custom Connection Pool · Load Balancing).
        </div>
        <div class="node-badge" title="Node Tomcat đang xử lý request qua Apache Load Balancer">
            <span class="status-dot" aria-hidden="true"></span>
            <span>Cluster Node: <strong><c:out value="${serverNodeId}" /></strong></span>
        </div>
    </div>
</footer>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
