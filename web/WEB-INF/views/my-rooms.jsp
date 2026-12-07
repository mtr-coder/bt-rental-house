<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Quản lý tin đăng & lịch hẹn — TroTot" scope="request"/>
<c:set var="activeNav" value="my-rooms" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="inner-page">
    <div class="container">
        <div class="inner-head">
            <div>
                <h1>Quản lý tin đăng của tôi</h1>
                <p>Theo dõi trạng thái tin phòng cho thuê và xử lý lịch hẹn xem phòng từ khách.</p>
            </div>
            <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-accent">+ Đăng tin phòng mới</a>
        </div>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>

        <div class="table-card" style="margin-bottom:24px;">
            <div class="table-card-head">
                <h2>Danh sách tin phòng đã đăng (${rooms.size()})</h2>
            </div>
            <c:choose>
                <c:when test="${empty rooms}">
                    <div style="padding:40px 20px; text-align:center;">
                        <p style="color:var(--ink-muted); margin:0 0 14px;">Bạn chưa đăng tin phòng trọ nào.</p>
                        <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-primary">Đăng tin ngay</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-wrap">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Mã tin</th>
                                    <th>Ảnh &amp; Tiêu đề</th>
                                    <th>Khu vực</th>
                                    <th>Giá thuê</th>
                                    <th>Trạng thái</th>
                                    <th>Lượt xem</th>
                                    <th style="text-align:right;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="r" items="${rooms}">
                                    <tr>
                                        <td class="tabular-nums">#<c:out value="${r.id}"/></td>
                                        <td>
                                            <div style="display:flex; align-items:center; gap:10px;">
                                                <img src="<c:out value='${r.imageUrl}'/>" alt="" class="table-thumb">
                                                <div>
                                                    <a href="${pageContext.request.contextPath}/room?id=${r.id}" style="font-weight:600; color:var(--blue); display:block;">
                                                        <c:out value="${r.title}"/>
                                                    </a>
                                                    <span style="font-size:12px; color:var(--ink-muted);"><c:out value="${r.roomTypeLabel}"/> · <fmt:formatNumber value="${r.area}" maxFractionDigits="1"/> m²</span>
                                                </div>
                                            </div>
                                        </td>
                                        <td><c:out value="${r.districtName}"/></td>
                                        <td class="tabular-nums" style="font-weight:700; color:var(--price-green);"><c:out value="${r.formattedPrice}"/></td>
                                        <td><span class="status-text ${r.status.toLowerCase()}"><c:out value="${r.statusLabel}"/></span></td>
                                        <td class="tabular-nums"><c:out value="${r.views}"/></td>
                                        <td style="text-align:right;">
                                            <div class="action-group" style="justify-content:flex-end;">
                                                <a href="${pageContext.request.contextPath}/room?id=${r.id}" class="btn btn-outline btn-sm">Xem</a>
                                                <a href="${pageContext.request.contextPath}/user/room/edit?id=${r.id}" class="btn btn-outline btn-sm">Sửa</a>
                                                <form action="${pageContext.request.contextPath}/user/room/delete" method="post" class="inline-form"
                                                      data-confirm="Bạn chắc chắn muốn xóa tin #${r.id}?">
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
                </c:otherwise>
            </c:choose>
        </div>

        <div class="table-card">
            <div class="table-card-head">
                <h2>Lịch hẹn xem phòng từ khách (${bookings.size()})</h2>
            </div>
            <c:choose>
                <c:when test="${empty bookings}">
                    <div style="padding:32px 20px; text-align:center; color:var(--ink-muted);">
                        Chưa có yêu cầu đặt lịch xem phòng nào.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-wrap">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Khách hẹn</th>
                                    <th>Phòng quan tâm</th>
                                    <th>Ngày xem / Số người</th>
                                    <th>Ghi chú</th>
                                    <th>Trạng thái</th>
                                    <th style="text-align:right;">Xử lý</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="b" items="${bookings}">
                                    <tr>
                                        <td>
                                            <div style="font-weight:600; color:var(--ink);"><c:out value="${b.visitorName}"/></div>
                                            <a href="tel:<c:out value='${b.visitorPhone}'/>" style="font-size:12.5px; color:var(--blue);"><c:out value="${b.visitorPhone}"/></a>
                                        </td>
                                        <td>
                                            <a href="${pageContext.request.contextPath}/room?id=${b.roomId}" style="color:var(--ink); font-weight:500;">
                                                <c:out value="${b.roomTitle}"/>
                                            </a>
                                        </td>
                                        <td class="tabular-nums">
                                            <div><fmt:formatDate value="${b.visitDate}" pattern="dd/MM/yyyy"/></div>
                                            <div style="font-size:12px; color:var(--ink-muted);">${b.guests} người</div>
                                        </td>
                                        <td><c:out value="${not empty b.note ? b.note : '—'}"/></td>
                                        <td><span class="status-text ${b.status.toLowerCase()}"><c:out value="${b.statusLabel}"/></span></td>
                                        <td style="text-align:right;">
                                            <c:if test="${b.status == 'PENDING'}">
                                                <div class="action-group" style="justify-content:flex-end;">
                                                    <form action="${pageContext.request.contextPath}/booking" method="post" class="inline-form">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                        <input type="hidden" name="id" value="${b.id}">
                                                        <input type="hidden" name="action" value="confirm">
                                                        <button type="submit" class="btn btn-success btn-sm">Xác nhận</button>
                                                    </form>
                                                    <form action="${pageContext.request.contextPath}/booking" method="post" class="inline-form">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                        <input type="hidden" name="id" value="${b.id}">
                                                        <input type="hidden" name="action" value="cancel">
                                                        <button type="submit" class="btn btn-danger btn-sm">Từ chối</button>
                                                    </form>
                                                </div>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
