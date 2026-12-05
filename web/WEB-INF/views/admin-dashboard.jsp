<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Quản trị hệ thống — TroTot" scope="request"/>
<c:set var="activeNav" value="admin" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="section-main">
    <div class="container">
        <div class="page-header">
            <div>
                <h1>Bảng điều khiển Quản trị</h1>
                <p>Giám sát hiệu năng Connection Pool, cụm cân bằng tải Load Balancer và bảo mật hệ thống.</p>
            </div>
            <a href="${pageContext.request.contextPath}/health" target="_blank" class="btn btn-outline btn-sm">
                Xem JSON /health
            </a>
        </div>

        <nav class="admin-tabs" aria-label="Menu quản trị">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="admin-tab active">Tổng quan &amp; Hiệu năng</a>
            <a href="${pageContext.request.contextPath}/admin/rooms" class="admin-tab">Quản lý tin phòng trọ</a>
            <a href="${pageContext.request.contextPath}/admin/users" class="admin-tab">Quản lý người dùng</a>
        </nav>

        <div class="kpi-grid">
            <div class="kpi-card">
                <div class="kpi-label">Tổng số tin phòng</div>
                <div class="kpi-value tabular-nums"><c:out value="${roomStats.TOTAL}"/></div>
                <div class="kpi-sub">Hiển thị: ${roomStats.APPROVED} · Đã thuê: ${roomStats.RENTED}</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Tin chờ duyệt</div>
                <div class="kpi-value tabular-nums" style="color:var(--color-warning);"><c:out value="${roomStats.PENDING}"/></div>
                <div class="kpi-sub"><a href="${pageContext.request.contextPath}/admin/rooms?status=PENDING" style="color:var(--color-primary); font-weight:500;">Xem danh sách chờ duyệt &rarr;</a></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Tài khoản người dùng</div>
                <div class="kpi-value tabular-nums"><c:out value="${totalUsers}"/></div>
                <div class="kpi-sub">Phân quyền Guest / User / Admin</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Node đang phục vụ</div>
                <div class="kpi-value" style="color:var(--color-primary);"><c:out value="${nodeId}"/></div>
                <div class="kpi-sub">Apache mod_proxy_balancer</div>
            </div>
        </div>

        <div class="monitor-grid">
            <div class="panel" style="margin:0;">
                <div style="display:flex; justify-content:space-between; align-items:center;">
                    <h2 class="detail-section-title" style="margin:0;">Custom JDBC Connection Pool</h2>
                    <span class="badge badge-approved">Đang hoạt động</span>
                </div>
                <c:set var="usagePct" value="${pool.maxPoolSize > 0 ? (pool.totalConnections * 100 / pool.maxPoolSize) : 0}"/>
                <div class="progress-track" title="Tỷ lệ sử dụng kết nối vật lý">
                    <div class="progress-fill" style="width:${usagePct}%;"></div>
                </div>
                <div class="metric-list tabular-nums">
                    <div class="metric-row"><span>Đang sử dụng (Active)</span><strong>${pool.activeCount}</strong></div>
                    <div class="metric-row"><span>Sẵn sàng (Idle)</span><strong>${pool.availableCount}</strong></div>
                    <div class="metric-row"><span>Tổng kết nối / Tối đa</span><strong>${pool.totalConnections} / ${pool.maxPoolSize}</strong></div>
                    <div class="metric-row"><span>Đỉnh tải đồng thời (Peak)</span><strong>${pool.peakActive}</strong></div>
                    <div class="metric-row"><span>Lượt mượn / Hoàn trả</span><strong>${pool.totalBorrowed} / ${pool.totalReturned}</strong></div>
                    <div class="metric-row"><span>Thời gian chờ TB</span><strong><fmt:formatNumber value="${pool.avgWaitTimeMs}" maxFractionDigits="2"/> ms</strong></div>
                    <div class="metric-row"><span>Kết nối vật lý đã tạo</span><strong>${pool.totalCreated}</strong></div>
                    <div class="metric-row"><span>Lỗi quá hạn (Timeouts)</span><strong>${pool.waitTimeouts}</strong></div>
                </div>
            </div>

            <div class="panel" style="margin:0;">
                <div style="display:flex; justify-content:space-between; align-items:center;">
                    <h2 class="detail-section-title" style="margin:0;">Cân bằng tải &amp; Bảo mật</h2>
                    <span class="badge badge-rented">Node: <c:out value="${nodeId}"/></span>
                </div>
                <div class="metric-list tabular-nums" style="margin-top:16px;">
                    <div class="metric-row"><span>Bộ nhớ JVM đang dùng</span><strong>${jvmMemoryUsedMb} / ${jvmMemoryMaxMb} MB</strong></div>
                    <div class="metric-row"><span>Mã hóa mật khẩu</span><strong>PBKDF2-SHA256</strong></div>
                    <div class="metric-row"><span>Chống SQL Injection</span><strong>PreparedStatement</strong></div>
                    <div class="metric-row"><span>Chống CSRF</span><strong>Synchronizer Token</strong></div>
                    <div class="metric-row"><span>Chống XSS &amp; Clickjacking</span><strong>CSP + X-Frame DENY</strong></div>
                    <div class="metric-row"><span>Chống Brute-Force</span><strong>5 lần / 5 phút</strong></div>
                    <div class="metric-row"><span>Session Cookie</span><strong>HttpOnly + Rotate</strong></div>
                    <div class="metric-row"><span>Upload ảnh</span><strong>Magic Bytes + UUID</strong></div>
                </div>
            </div>
        </div>

        <div class="table-card">
            <div style="padding:16px 18px; border-bottom:1px solid var(--color-border); display:flex; justify-content:space-between; align-items:center;">
                <h2 class="detail-section-title" style="margin:0;">Nhật ký bảo mật &amp; Hoạt động gần đây (Audit Logs)</h2>
                <span style="font-size:0.8rem; color:var(--color-text-muted);">15 sự kiện mới nhất</span>
            </div>
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Thời gian</th>
                            <th>Tài khoản</th>
                            <th>Hành động</th>
                            <th>Chi tiết</th>
                            <th>IP</th>
                            <th>Node</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty recentLogs}">
                                <tr>
                                    <td colspan="6" style="text-align:center; padding:24px; color:var(--color-text-muted);">
                                        Chưa có nhật ký hoạt động nào.
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="log" items="${recentLogs}">
                                    <tr>
                                        <td class="tabular-nums" style="white-space:nowrap;">
                                            <fmt:formatDate value="${log.createdAt}" pattern="dd/MM HH:mm:ss"/>
                                        </td>
                                        <td style="font-weight:600;"><c:out value="${log.username}"/></td>
                                        <td><span class="amenity-chip"><c:out value="${log.action}"/></span></td>
                                        <td><c:out value="${log.detail}"/></td>
                                        <td class="tabular-nums"><c:out value="${log.ipAddress}"/></td>
                                        <td><span class="badge badge-rented"><c:out value="${log.nodeId}"/></span></td>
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
