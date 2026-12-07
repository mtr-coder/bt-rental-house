<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Quản trị hệ thống — TroTot" scope="request"/>
<c:set var="activeNav" value="admin" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="inner-page">
    <div class="container">
        <div class="inner-head">
            <div>
                <h1>Bảng điều khiển Quản trị</h1>
                <p>Tổng quan tin đăng cho thuê, kiểm duyệt tin mới, thành viên và lịch hẹn xem phòng.</p>
            </div>
            <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-accent">+ Thêm tin mới</a>
        </div>

        <nav class="tabs-nav" aria-label="Menu quản trị">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="tab-link active">Tổng quan</a>
            <a href="${pageContext.request.contextPath}/admin/rooms" class="tab-link">Quản lý tin phòng</a>
            <a href="${pageContext.request.contextPath}/admin/users" class="tab-link">Quản lý thành viên</a>
        </nav>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>

        <div class="kpi-row">
            <div class="kpi-box">
                <div class="kpi-label">Tin đang hiển thị</div>
                <div class="kpi-num tabular-nums" style="color:var(--price-green);"><c:out value="${roomStats.APPROVED}"/></div>
                <div class="kpi-note">Tổng cộng ${roomStats.TOTAL} tin trong hệ thống</div>
            </div>
            <div class="kpi-box">
                <div class="kpi-label">Tin chờ kiểm duyệt</div>
                <div class="kpi-num tabular-nums" style="color:var(--red);"><c:out value="${roomStats.PENDING}"/></div>
                <div class="kpi-note"><a href="${pageContext.request.contextPath}/admin/rooms?status=PENDING" style="color:var(--blue); text-decoration:underline;">Duyệt tin ngay</a></div>
            </div>
            <div class="kpi-box">
                <div class="kpi-label">Thành viên &amp; Chủ trọ</div>
                <div class="kpi-num tabular-nums"><c:out value="${totalUsers}"/></div>
                <div class="kpi-note"><a href="${pageContext.request.contextPath}/admin/users" style="color:var(--blue); text-decoration:underline;">Xem tài khoản</a></div>
            </div>
            <div class="kpi-box">
                <div class="kpi-label">Lịch hẹn xem phòng</div>
                <div class="kpi-num tabular-nums"><c:out value="${totalBookings}"/></div>
                <div class="kpi-note">Khách gửi qua trang chi tiết</div>
            </div>
        </div>

        <div class="form-grid-2" style="gap:16px; margin-bottom:20px; align-items:start;">
            <div class="card-box">
                <h2 style="margin:0 0 16px; font-size:15.5px; font-weight:700;">Phân bố tin đăng theo quận</h2>
                <c:set var="maxCount" value="${roomStats.APPROVED > 0 ? roomStats.APPROVED : 1}"/>
                <c:forEach var="d" items="${districts}">
                    <div class="dist-bar-row">
                        <span style="color:var(--ink); font-weight:500;"><c:out value="${d.name}"/></span>
                        <div class="dist-bar-track">
                            <div class="dist-bar-fill" style="width:${(d.roomCount * 100) / maxCount}%;"></div>
                        </div>
                        <strong class="tabular-nums" style="text-align:right;"><c:out value="${d.roomCount}"/></strong>
                    </div>
                </c:forEach>
            </div>

            <div class="card-box">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                    <h2 style="margin:0; font-size:15.5px; font-weight:700;">Tin mới chờ duyệt</h2>
                    <a href="${pageContext.request.contextPath}/admin/rooms" style="font-size:13px; color:var(--blue);">Xem tất cả</a>
                </div>
                <c:choose>
                    <c:when test="${empty pendingRooms}">
                        <p style="color:var(--ink-muted); margin:12px 0;">Không còn tin nào chờ duyệt.</p>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="pr" items="${pendingRooms}">
                            <div style="display:flex; justify-content:space-between; align-items:center; gap:12px; padding:10px 0; border-bottom:1px solid var(--border);">
                                <div style="min-width:0;">
                                    <a href="${pageContext.request.contextPath}/room?id=${pr.id}" style="font-weight:600; color:var(--blue); display:block; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">
                                        <c:out value="${pr.title}"/>
                                    </a>
                                    <span style="font-size:12px; color:var(--ink-muted);"><c:out value="${pr.ownerName}"/> · <c:out value="${pr.districtName}"/> · <c:out value="${pr.formattedPrice}"/></span>
                                </div>
                                <div class="action-group" style="flex-shrink:0;">
                                    <form action="${pageContext.request.contextPath}/admin/rooms" method="post" class="inline-form">
                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                        <input type="hidden" name="id" value="${pr.id}">
                                        <input type="hidden" name="action" value="approve">
                                        <button type="submit" class="btn btn-success btn-sm">Duyệt</button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/admin/rooms" method="post" class="inline-form">
                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                        <input type="hidden" name="id" value="${pr.id}">
                                        <input type="hidden" name="action" value="hide">
                                        <button type="submit" class="btn btn-danger btn-sm">Ẩn</button>
                                    </form>
                                </div>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <div class="table-card">
            <div class="table-card-head">
                <h2>Lịch hẹn xem phòng gần đây</h2>
            </div>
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
                        <c:choose>
                            <c:when test="${empty recentBookings}">
                                <tr><td colspan="6" style="text-align:center; padding:24px; color:var(--ink-muted);">Chưa có lịch hẹn xem phòng nào.</td></tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="b" items="${recentBookings}">
                                    <tr>
                                        <td>
                                            <div style="font-weight:600; color:var(--ink);"><c:out value="${b.visitorName}"/></div>
                                            <div style="font-size:12px; color:var(--blue);"><c:out value="${b.visitorPhone}"/></div>
                                        </td>
                                        <td><a href="${pageContext.request.contextPath}/room?id=${b.roomId}" style="color:var(--ink); font-weight:500;"><c:out value="${b.roomTitle}"/></a></td>
                                        <td class="tabular-nums"><fmt:formatDate value="${b.visitDate}" pattern="dd/MM/yyyy"/> · ${b.guests} người</td>
                                        <td><c:out value="${not empty b.note ? b.note : '—'}"/></td>
                                        <td><span class="status-text ${b.status.toLowerCase()}"><c:out value="${b.statusLabel}"/></span></td>
                                        <td style="text-align:right;">
                                            <c:if test="${b.status == 'PENDING'}">
                                                <form action="${pageContext.request.contextPath}/booking" method="post" class="inline-form">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${b.id}">
                                                    <input type="hidden" name="action" value="confirm">
                                                    <input type="hidden" name="from" value="admin">
                                                    <button type="submit" class="btn btn-success btn-sm">Xác nhận</button>
                                                </form>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
