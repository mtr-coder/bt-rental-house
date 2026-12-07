<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Quản lý thành viên — TroTot" scope="request"/>
<c:set var="activeNav" value="admin" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="inner-page">
    <div class="container">
        <div class="inner-head">
            <div>
                <h1>Quản lý thành viên</h1>
                <p>Phân quyền vai trò quản trị, khóa hoặc mở khóa tài khoản thành viên và chủ trọ.</p>
            </div>
        </div>

        <nav class="tabs-nav" aria-label="Menu quản trị">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="tab-link">Tổng quan</a>
            <a href="${pageContext.request.contextPath}/admin/rooms" class="tab-link">Quản lý tin phòng</a>
            <a href="${pageContext.request.contextPath}/admin/users" class="tab-link active">Quản lý thành viên</a>
        </nav>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>

        <div class="card-box" style="margin-bottom:16px; padding:14px; max-width:520px;">
            <form action="${pageContext.request.contextPath}/admin/users" method="get" style="display:grid; grid-template-columns:1fr auto; gap:10px;">
                <input type="text" name="q" class="form-control" value="<c:out value='${q}'/>" placeholder="Tìm theo tên, tài khoản, email, SĐT...">
                <button type="submit" class="btn btn-primary">Tìm kiếm</button>
            </form>
        </div>

        <div class="table-card">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Thành viên</th>
                            <th>Liên hệ</th>
                            <th>Vai trò</th>
                            <th>Trạng thái</th>
                            <th>Ngày tham gia</th>
                            <th style="text-align:right;">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="u" items="${users}">
                            <tr>
                                <td>
                                    <div style="display:flex; align-items:center; gap:10px;">
                                        <c:choose>
                                            <c:when test="${not empty u.avatarUrl}">
                                                <img src="<c:out value='${u.avatarUrl}'/>" alt="<c:out value='${u.fullName}'/>" class="owner-circle owner-avatar-img" style="width:32px; height:32px;">
                                            </c:when>
                                            <c:otherwise>
                                                <span class="owner-circle" style="width:32px; height:32px;"><c:out value="${u.fullName.substring(0, 1).toUpperCase()}"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                        <div>
                                            <div style="font-weight:600; color:var(--ink);"><c:out value="${u.fullName}"/></div>
                                            <div style="font-size:12px; color:var(--ink-muted);">@<c:out value="${u.username}"/></div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div><c:out value="${u.email}"/></div>
                                    <div style="font-size:12px; color:var(--ink-muted);"><c:out value="${u.phone}"/></div>
                                </td>
                                <td style="font-weight:600; color:var(--ink);">${u.admin ? 'Quản trị viên' : 'Chủ trọ / Thành viên'}</td>
                                <td><span class="status-text ${u.status.toLowerCase()}">${u.active ? 'Hoạt động' : 'Đã khóa'}</span></td>
                                <td class="tabular-nums"><fmt:formatDate value="${u.createdAt}" pattern="dd/MM/yyyy"/></td>
                                <td style="text-align:right;">
                                    <c:choose>
                                        <c:when test="${u.id == sessionScope.currentUser.id}">
                                            <span style="font-size:12.5px; color:var(--ink-muted);">Tài khoản hiện tại</span>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="action-group" style="justify-content:flex-end;">
                                                <form action="${pageContext.request.contextPath}/admin/users" method="post" class="inline-form">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${u.id}">
                                                    <input type="hidden" name="action" value="toggleRole">
                                                    <button type="submit" class="btn btn-outline btn-sm">${u.admin ? 'Chuyển thành viên' : 'Cấp quyền Admin'}</button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/admin/users" method="post" class="inline-form">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${u.id}">
                                                    <input type="hidden" name="action" value="toggleStatus">
                                                    <button type="submit" class="btn ${u.active ? 'btn-danger' : 'btn-success'} btn-sm">${u.active ? 'Khóa' : 'Mở khóa'}</button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/admin/users" method="post" class="inline-form"
                                                      data-confirm="Xóa tài khoản @${u.username}?">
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
