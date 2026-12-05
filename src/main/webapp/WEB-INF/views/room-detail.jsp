<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="${room.title} — TroTot" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="section-main">
    <div class="container">
        <nav class="breadcrumb" aria-label="Đường dẫn">
            <a href="${pageContext.request.contextPath}/home">Trang chủ</a>
            <span>/</span>
            <a href="${pageContext.request.contextPath}/home?districtId=${room.districtId}"><c:out value="${room.districtName}"/></a>
            <span>/</span>
            <span>Chi tiết phòng #${room.id}</span>
        </nav>

        <div class="detail-layout">
            <div>
                <div class="detail-gallery">
                    <img src="<c:out value='${room.imageUrl}'/>" alt="<c:out value='${room.title}'/>">
                </div>

                <div class="panel">
                    <div style="display:flex; align-items:center; gap:8px; margin-bottom:10px; flex-wrap:wrap;">
                        <span class="badge badge-${room.status.toLowerCase()}"><c:out value="${room.statusLabel}"/></span>
                        <span class="amenity-chip"><c:out value="${room.roomTypeLabel}"/></span>
                    </div>

                    <h1 class="detail-title"><c:out value="${room.title}"/></h1>
                    <div class="detail-address">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                            <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                            <circle cx="12" cy="10" r="3"></circle>
                        </svg>
                        <span><c:out value="${room.address}"/>, Quận <c:out value="${room.districtName}"/>, Đà Nẵng</span>
                    </div>

                    <div class="spec-grid">
                        <div class="spec-item">
                            <label>Giá thuê</label>
                            <strong class="price-highlight tabular-nums"><c:out value="${room.formattedPrice}"/></strong>
                        </div>
                        <div class="spec-item">
                            <label>Diện tích</label>
                            <strong class="tabular-nums"><fmt:formatNumber value="${room.area}" maxFractionDigits="1"/> m²</strong>
                        </div>
                        <div class="spec-item">
                            <label>Loại hình</label>
                            <strong><c:out value="${room.roomTypeLabel}"/></strong>
                        </div>
                        <div class="spec-item">
                            <label>Lượt xem</label>
                            <strong class="tabular-nums"><c:out value="${room.views}"/></strong>
                        </div>
                    </div>

                    <h2 class="detail-section-title">Thông tin mô tả</h2>
                    <p class="detail-description"><c:out value="${room.description}"/></p>
                </div>

                <c:if test="${not empty room.amenityList}">
                    <div class="panel">
                        <h2 class="detail-section-title">Tiện ích sẵn có</h2>
                        <div class="amenities-grid">
                            <c:forEach var="am" items="${room.amenityList}">
                                <div class="amenity-item">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                        <polyline points="20 6 9 17 4 12"></polyline>
                                    </svg>
                                    <span><c:out value="${am}"/></span>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>
            </div>

            <aside class="contact-card">
                <div class="panel">
                    <div class="landlord-box">
                        <div class="avatar-circle" aria-hidden="true">
                            <c:out value="${room.contactName.substring(0, 1).toUpperCase()}"/>
                        </div>
                        <div>
                            <div style="font-weight:700; color:var(--color-text);"><c:out value="${room.contactName}"/></div>
                            <div style="font-size:0.8rem; color:var(--color-text-muted);">
                                Đăng ngày <fmt:formatDate value="${room.createdAt}" pattern="dd/MM/yyyy"/>
                            </div>
                        </div>
                    </div>

                    <a href="tel:<c:out value='${room.contactPhone}'/>" class="btn btn-primary btn-lg btn-block" style="margin-bottom:10px;">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                            <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.127.96.361 1.903.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0 1 22 16.92z"></path>
                        </svg>
                        Gọi <c:out value="${room.contactPhone}"/>
                    </a>

                    <button type="button" id="copyPhoneBtn" data-phone="<c:out value='${room.contactPhone}'/>" class="btn btn-outline btn-block">
                        Sao chép số điện thoại
                    </button>

                    <c:if test="${canManage}">
                        <div style="margin-top:16px; padding-top:16px; border-top:1px solid var(--color-border); display:flex; gap:8px;">
                            <a href="${pageContext.request.contextPath}/user/room/edit?id=${room.id}" class="btn btn-outline btn-sm" style="flex:1;">Chỉnh sửa</a>
                            <form action="${pageContext.request.contextPath}/user/room/delete" method="post" class="inline-form" style="flex:1;"
                                  data-confirm="Bạn chắc chắn muốn xóa tin phòng trọ này?">
                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                <input type="hidden" name="id" value="${room.id}">
                                <button type="submit" class="btn btn-danger btn-sm btn-block">Xóa tin</button>
                            </form>
                        </div>
                    </c:if>

                    <div class="safety-box">
                        <strong>Lưu ý khi xem phòng:</strong> Không chuyển tiền đặt cọc trước khi xem phòng trực tiếp và kiểm tra hợp đồng thuê rõ ràng.
                    </div>
                </div>
            </aside>
        </div>

        <c:if test="${not empty relatedRooms}">
            <div style="margin-top:36px;">
                <h2 class="detail-section-title" style="font-size:1.15rem; margin-bottom:16px;">
                    Phòng trọ khác tại <c:out value="${room.districtName}"/>
                </h2>
                <div class="room-grid">
                    <c:forEach var="r" items="${relatedRooms}">
                        <a href="${pageContext.request.contextPath}/room?id=${r.id}" class="room-card">
                            <div class="room-thumb">
                                <img src="<c:out value='${r.imageUrl}'/>" alt="<c:out value='${r.title}'/>" loading="lazy">
                                <span class="room-type-badge"><c:out value="${r.roomTypeLabel}"/></span>
                            </div>
                            <div class="room-body">
                                <div class="room-price-row">
                                    <span class="room-price tabular-nums"><c:out value="${r.formattedPrice}"/></span>
                                    <span class="room-area tabular-nums"><fmt:formatNumber value="${r.area}" maxFractionDigits="1"/> m²</span>
                                </div>
                                <h3 class="room-title"><c:out value="${r.title}"/></h3>
                                <div class="room-location">
                                    <span><c:out value="${r.address}"/></span>
                                </div>
                            </div>
                        </a>
                    </c:forEach>
                </div>
            </div>
        </c:if>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
