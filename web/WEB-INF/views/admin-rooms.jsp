<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Quản lý tin phòng trọ — Admin TroTot" scope="request"/>
<c:set var="activeNav" value="admin" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="section-main">
    <div class="container">
        <div class="page-header">
            <div>
                <h1>Quản lý tất cả tin phòng trọ</h1>
                <p>Kiểm duyệt, chỉnh sửa, ẩn hoặc xóa mọi tin đăng trong hệ thống.</p>
            </div>
            <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-primary">Thêm phòng mới</a>
        </div>

        <nav class="admin-tabs" aria-label="Menu quản trị">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="admin-tab">Tổng quan &amp; Hiệu năng</a>
            <a href="${pageContext.request.contextPath}/admin/rooms" class="admin-tab active">Quản lý tin phòng trọ</a>
            <a href="${pageContext.request.contextPath}/admin/users" class="admin-tab">Quản lý người dùng</a>
        </nav>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>

        <form action="${pageContext.request.contextPath}/admin/rooms" method="get" class="filter-form"
              style="grid-template-columns: 2fr 1fr 1fr auto; margin-bottom:18px;">
            <input type="text" name="q" class="form-control" value="<c:out value='${q}'/>"
                   placeholder="Tìm theo tiêu đề, địa chỉ, chủ tin, SĐT...">
            <select name="status" class="form-select">
                <option value="">Tất cả trạng thái</option>
                <option value="PENDING" ${status == 'PENDING' ? 'selected' : ''}>Chờ duyệt</option>
                <option value="APPROVED" ${status == 'APPROVED' ? 'selected' : ''}>Đang hiển thị</option>
                <option value="RENTED" ${status == 'RENTED' ? 'selected' : ''}>Đã cho thuê</option>
                <option value="HIDDEN" ${status == 'HIDDEN' ? 'selected' : ''}>Đã ẩn</option>
            </select>
            <select name="districtId" class="form-select">
                <option value="">Tất cả quận</option>
                <c:forEach var="d" items="${districts}">
                    <option value="${d.id}" ${districtId == d.id ? 'selected' : ''}><c:out value="${d.name}"/></option>
                </c:forEach>
            </select>
            <button type="submit" class="btn btn-primary">Lọc</button>
        </form>

        <div class="table-card">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Tin phòng trọ</th>
                            <th>Chủ tin</th>
                            <th>Giá / Diện tích</th>
                            <th>Trạng thái</th>
                            <th style="text-align:right;">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="r" items="${rooms}">
                            <tr>
                                <td>
                                    <div style="display:flex; align-items:center; gap:12px;">
                                        <img src="<c:out value='${r.imageUrl}'/>" alt="" class="table-thumb">
                                        <div>
                                            <a href="${pageContext.request.contextPath}/room?id=${r.id}"
                                               style="font-weight:600; color:var(--color-text); display:block;">
                                                <c:out value="${r.title}"/>
                                            </a>
                                            <span style="font-size:0.78rem; color:var(--color-text-muted);">
                                                #<c:out value="${r.id}"/> · <c:out value="${r.districtName}"/> · <c:out value="${r.roomTypeLabel}"/>
                                            </span>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div style="font-weight:500;"><c:out value="${r.ownerName}"/></div>
                                    <div style="font-size:0.78rem; color:var(--color-text-muted);"><c:out value="${r.contactPhone}"/></div>
                                </td>
                                <td class="tabular-nums">
                                    <div style="font-weight:600; color:var(--color-primary);"><c:out value="${r.formattedPrice}"/></div>
                                    <div style="font-size:0.78rem; color:var(--color-text-muted);"><fmt:formatNumber value="${r.area}" maxFractionDigits="1"/> m²</div>
                                </td>
                                <td>
                                    <span class="badge badge-${r.status.toLowerCase()}"><c:out value="${r.statusLabel}"/></span>
                                </td>
                                <td style="text-align:right;">
                                    <div class="action-group" style="justify-content:flex-end;">
                                        <c:if test="${r.status != 'APPROVED'}">
                                            <form action="${pageContext.request.contextPath}/admin/rooms" method="post" class="inline-form">
                                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                <input type="hidden" name="id" value="${r.id}">
                                                <input type="hidden" name="action" value="approve">
                                                <button type="submit" class="btn btn-success btn-sm">Duyệt</button>
                                            </form>
                                        </c:if>
                                        <c:if test="${r.status == 'APPROVED'}">
                                            <form action="${pageContext.request.contextPath}/admin/rooms" method="post" class="inline-form">
                                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                <input type="hidden" name="id" value="${r.id}">
                                                <input type="hidden" name="action" value="hide">
                                                <button type="submit" class="btn btn-outline btn-sm">Ẩn</button>
                                            </form>
                                        </c:if>
                                        <a href="${pageContext.request.contextPath}/user/room/edit?id=${r.id}&from=admin" class="btn btn-outline btn-sm">Sửa</a>
                                        <form action="${pageContext.request.contextPath}/admin/rooms" method="post" class="inline-form"
                                              data-confirm="Xóa vĩnh viễn tin #${r.id}?">
                                            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                            <input type="hidden" name="id" value="${r.id}">
                                            <input type="hidden" name="action" value="delete">
                                            <button type="submit" class="btn btn-danger btn-sm">Xóa</button>
                                        </form>
                                    </div>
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
