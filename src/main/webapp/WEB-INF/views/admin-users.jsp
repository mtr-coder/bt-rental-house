<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Quản lý người dùng — Admin TroTot" scope="request"/>
<c:set var="activeNav" value="admin" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="section-main">
    <div class="container">
        <div class="page-header">
            <div>
                <h1>Quản lý tài khoản &amp; Phân quyền</h1>
                <p>Phân quyền vai trò (USER / ADMIN), khóa hoặc mở khóa tài khoản vi phạm.</p>
            </div>
        </div>

        <nav class="admin-tabs" aria-label="Menu quản trị">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="admin-tab">Tổng quan &amp; Hiệu năng</a>
            <a href="${pageContext.request.contextPath}/admin/rooms" class="admin-tab">Quản lý tin phòng trọ</a>
            <a href="${pageContext.request.contextPath}/admin/users" class="admin-tab active">Quản lý người dùng</a>
        </nav>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>

        <form action="${pageContext.request.contextPath}/admin/users" method="get" class="filter-form"
              style="grid-template-columns: 1fr auto; margin-bottom:18px; max-width:520px;">
            <input type="text" name="q" class="form-control" value="<c:out value='${q}'/>"
                   placeholder="Tìm theo username, họ tên, email, SĐT...">
            <button type="submit" class="btn btn-primary">Tìm kiếm</button>
        </form>

        <div class="table-card">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Tài khoản</th>
                            <th>Liên hệ</th>
                            <th>Vai trò</th>
                            <th>Trạng thái</th>
                            <th>Ngày tạo</th>
                            <th style="text-align:right;">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="u" items="${users}">
                            <tr>
                                <td>
                                    <div style="font-weight:600; color:var(--color-text);"><c:out value="${u.fullName}"/></div>
                                    <div style="font-size:0.78rem; color:var(--color-text-muted);">@<c:out value="${u.username}"/></div>
                                </td>
                                <td>
                                    <div><c:out value="${u.email}"/></div>
                                    <div style="font-size:0.78rem; color:var(--color-text-muted);"><c:out value="${u.phone}"/></div>
                                </td>
                                <td>
                                    <span class="role-tag ${u.admin ? 'admin' : 'user'}"><c:out value="${u.role}"/></span>
                                </td>
                                <td>
                                    <span class="badge badge-${u.status.toLowerCase()}">
                                        ${u.active ? 'Đang hoạt động' : 'Đã khóa'}
                                    </span>
                                </td>
                                <td class="tabular-nums">
                                    <fmt:formatDate value="${u.createdAt}" pattern="dd/MM/yyyy"/>
                                </td>
                                <td style="text-align:right;">
                                    <c:choose>
                                        <c:when test="${u.id == sessionScope.currentUser.id}">
                                            <span style="font-size:0.8rem; color:var(--color-text-muted);">Tài khoản hiện tại</span>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="action-group" style="justify-content:flex-end;">
                                                <form action="${pageContext.request.contextPath}/admin/users" method="post" class="inline-form">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${u.id}">
                                                    <input type="hidden" name="action" value="toggleRole">
                                                    <button type="submit" class="btn btn-outline btn-sm">
                                                        ${u.admin ? 'Hạ xuống USER' : 'Nâng lên ADMIN'}
                                                    </button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/admin/users" method="post" class="inline-form">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${u.id}">
                                                    <input type="hidden" name="action" value="toggleStatus">
                                                    <button type="submit" class="btn ${u.active ? 'btn-danger' : 'btn-success'} btn-sm">
                                                        ${u.active ? 'Khóa' : 'Mở khóa'}
                                                    </button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/admin/users" method="post" class="inline-form"
                                                      data-confirm="Xóa tài khoản @${u.username} và toàn bộ tin đăng của họ?">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${u.id}">
                                                    <input type="hidden" name="action" value="delete">
                                                    <button type="submit" class="btn btn-danger btn-sm">Xóa</button>
                                                </form>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
