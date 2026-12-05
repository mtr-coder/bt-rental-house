<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Quản lý tin của tôi — TroTot" scope="request"/>
<c:set var="activeNav" value="my-rooms" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="section-main">
    <div class="container">
        <div class="page-header">
            <div>
                <h1>Tin phòng trọ của tôi</h1>
                <p>Xem, cập nhật trạng thái hoặc xóa các phòng trọ bạn đã đăng.</p>
            </div>
            <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-primary">
                Đăng tin mới
            </a>
        </div>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>

        <c:choose>
            <c:when test="${empty rooms}">
                <div class="empty-state">
                    <h3>Bạn chưa đăng tin phòng trọ nào</h3>
                    <p>Bắt đầu đăng tin đầu tiên để kết nối với người thuê ngay hôm nay.</p>
                    <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-primary">Đăng tin ngay</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-card">
                    <div class="table-wrap">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Phòng trọ</th>
                                    <th>Khu vực</th>
                                    <th>Giá / Diện tích</th>
                                    <th>Trạng thái</th>
                                    <th>Lượt xem</th>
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
                                                        #<c:out value="${r.id}"/> · <c:out value="${r.roomTypeLabel}"/>
                                                    </span>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <div style="font-weight:500;"><c:out value="${r.districtName}"/></div>
                                            <div style="font-size:0.78rem; color:var(--color-text-muted);"><c:out value="${r.address}"/></div>
                                        </td>
                                        <td class="tabular-nums">
                                            <div style="font-weight:600; color:var(--color-primary);"><c:out value="${r.formattedPrice}"/></div>
                                            <div style="font-size:0.78rem; color:var(--color-text-muted);"><fmt:formatNumber value="${r.area}" maxFractionDigits="1"/> m²</div>
                                        </td>
                                        <td>
                                            <span class="badge badge-${r.status.toLowerCase()}"><c:out value="${r.statusLabel}"/></span>
                                        </td>
                                        <td class="tabular-nums"><c:out value="${r.views}"/></td>
                                        <td style="text-align:right;">
                                            <div class="action-group" style="justify-content:flex-end;">
                                                <a href="${pageContext.request.contextPath}/room?id=${r.id}" class="btn btn-outline btn-sm">Xem</a>
                                                <a href="${pageContext.request.contextPath}/user/room/edit?id=${r.id}" class="btn btn-outline btn-sm">Sửa</a>
                                                <form action="${pageContext.request.contextPath}/user/room/delete" method="post"
                                                      class="inline-form" data-confirm="Bạn chắc chắn muốn xóa tin #${r.id}?">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${r.id}">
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
            </c:otherwise>
        </c:choose>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
