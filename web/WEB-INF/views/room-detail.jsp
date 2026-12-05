<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="${room.title} — TroTot" scope="request"/>
<c:set var="bodyClass" value="page-detail" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="detail-top-band">
    <div class="detail-header-block">
        <nav class="breadcrumb" aria-label="Đường dẫn">
            <a href="${pageContext.request.contextPath}/home">Trang chủ</a>
            <span>›</span>
            <a href="${pageContext.request.contextPath}/home?districtId=${room.districtId}#stays"><c:out value="${room.districtName}"/></a>
            <span>›</span>
            <span class="current"><c:out value="${room.roomTypeLabel}"/></span>
        </nav>

        <h1 class="detail-serif-title" style="margin-bottom:0;"><c:out value="${room.title}"/></h1>

        <div class="detail-meta-strip">
            <span><c:out value="${room.address}"/>, <c:out value="${room.districtName}"/>, Đà Nẵng</span>
            <span>·</span>
            <span><fmt:formatNumber value="${room.area}" maxFractionDigits="1"/> m²</span>
            <span>·</span>
            <span><c:out value="${room.views}"/> lượt xem</span>
        </div>
    </div>

    <c:if test="${not empty sessionScope.flashSuccess}">
        <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
        <c:remove var="flashSuccess" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.flashWarning}">
        <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
        <c:remove var="flashWarning" scope="session"/>
    </c:if>

    <div class="detail-grid">
        <!-- Cột trái: Thư viện ảnh, thông số, giới thiệu & tiện nghi -->
        <div>
            <div class="detail-main-photo">
                <img id="detailMainImg" src="<c:out value='${room.imageUrl}'/>" alt="<c:out value='${room.title}'/>">
                <button type="button" class="stay-heart-btn" data-room-id="${room.id}" aria-label="Lưu yêu thích">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9">
                        <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                    </svg>
                </button>
            </div>

            <div class="detail-thumbs">
                <button type="button" class="detail-thumb active" data-src="<c:out value='${room.imageUrl}'/>">
                    <img src="<c:out value='${room.imageUrl}'/>" alt="Góc chính">
                </button>
                <button type="button" class="detail-thumb" data-src="https://images.unsplash.com/photo-1554995207-c18c203602cb?auto=format&fit=crop&w=1000&q=80">
                    <img src="https://images.unsplash.com/photo-1554995207-c18c203602cb?auto=format&fit=crop&w=400&q=80" alt="Không gian sinh hoạt">
                </button>
                <button type="button" class="detail-thumb" data-src="https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1000&q=80">
                    <img src="https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=400&q=80" alt="Góc nghỉ ngơi">
                </button>
            </div>

            <div class="detail-facts">
                <div class="detail-fact-item">
                    <span>Giá thuê</span>
                    <strong class="tabular-nums"><c:out value="${room.formattedPrice}"/></strong>
                </div>
                <div class="detail-fact-item">
                    <span>Diện tích</span>
                    <strong class="tabular-nums"><fmt:formatNumber value="${room.area}" maxFractionDigits="1"/> m²</strong>
                </div>
                <div class="detail-fact-item">
                    <span>Chủ nhà</span>
                    <strong><c:out value="${room.contactName}"/></strong>
                </div>
            </div>

            <div class="detail-section-block" style="border-top:none;">
                <h2 class="detail-sub-serif">Giới thiệu không gian</h2>
                <p class="detail-desc" style="margin-bottom:0;"><c:out value="${room.description}"/></p>
            </div>

            <c:if test="${not empty room.amenityList}">
                <div class="detail-section-block">
                    <h2 class="detail-sub-serif" style="margin-bottom:16px;">Tiện nghi đi kèm</h2>
                    <div class="amenities-editorial" style="border-top:none; padding-top:0;">
                        <c:forEach var="am" items="${room.amenityList}">
                            <div class="amenity-row">
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9">
                                    <polyline points="20 6 9 17 4 12"></polyline>
                                </svg>
                                <span><c:out value="${am}"/></span>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>
        </div>

        <!-- Cột phải: Thẻ đặt lịch xem phòng cố định (Sticky) -->
        <aside class="detail-sidebar">
            <div class="booking-card" style="margin-bottom:0;">
                <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:16px;">
                    <div class="booking-price tabular-nums" style="margin-bottom:0;">
                        <c:out value="${room.formattedPrice}"/>
                    </div>
                    <div style="display:flex; align-items:center; gap:8px;">
                        <span class="host-avatar"><c:out value="${room.contactName.substring(0, 1).toUpperCase()}"/></span>
                    </div>
                </div>

                <form action="${pageContext.request.contextPath}/booking" method="post">
                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                    <input type="hidden" name="roomId" value="${room.id}">
                    <input type="hidden" id="guestsInput" name="guests" value="1">

                    <div class="booking-meta-box">
                        <div>
                            <label for="visitorName">Họ và tên</label>
                            <input type="text" id="visitorName" name="visitorName" required
                                   value="<c:out value='${not empty sessionScope.currentUser ? sessionScope.currentUser.fullName : ""}'/>"
                                   placeholder="Nhập tên của bạn">
                        </div>
                        <div>
                            <label for="visitorPhone">Số điện thoại</label>
                            <input type="tel" id="visitorPhone" name="visitorPhone" required pattern="0[0-9]{9,10}"
                                   value="<c:out value='${not empty sessionScope.currentUser ? sessionScope.currentUser.phone : ""}'/>"
                                   placeholder="0905xxxxxx">
                        </div>
                    </div>

                    <div class="booking-meta-box">
                        <div>
                            <label for="visitDate">Ngày dự kiến xem</label>
                            <input type="date" id="visitDate" name="visitDate" required>
                        </div>
                        <div>
                            <label for="note">Ghi chú</label>
                            <input type="text" id="note" name="note" placeholder="Giờ rảnh...">
                        </div>
                    </div>

                    <div class="stepper-row">
                        <span>Số người dự kiến ở</span>
                        <div class="stepper-ctrl">
                            <button type="button" id="guestMinus" class="stepper-btn" aria-label="Giảm">−</button>
                            <strong id="guestCountDisplay" style="min-width:68px; text-align:center;">1 người</strong>
                            <button type="button" id="guestPlus" class="stepper-btn" aria-label="Tăng">+</button>
                        </div>
                    </div>

                    <button type="submit" class="btn-orange-pill">Đặt lịch xem phòng</button>
                </form>

                <div style="display:flex; justify-content:space-between; align-items:center; margin-top:16px; padding-top:14px; border-top:1px solid var(--hairline); font-size:13.5px; color:var(--ink-muted);">
                    <span>Liên hệ trực tiếp <strong style="color:var(--ink);"><c:out value="${room.contactName}"/></strong></span>
                    <a href="tel:<c:out value='${room.contactPhone}'/>" style="font-weight:600; color:var(--ink);"><c:out value="${room.contactPhone}"/></a>
                </div>

                <c:if test="${canManage}">
                    <div style="display:flex; gap:10px; margin-top:14px; padding-top:14px; border-top:1px solid var(--hairline);">
                        <a href="${pageContext.request.contextPath}/user/room/edit?id=${room.id}" class="btn btn-outline btn-sm" style="flex:1;">Chỉnh sửa tin</a>
                        <form action="${pageContext.request.contextPath}/user/room/delete" method="post" class="inline-form" style="flex:1;"
                              data-confirm="Bạn chắc chắn muốn xóa tin phòng này?">
                            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                            <input type="hidden" name="id" value="${room.id}">
                            <button type="submit" class="btn btn-danger btn-sm btn-block">Xóa tin</button>
                        </form>
                    </div>
                </c:if>
            </div>
        </aside>
    </div>

    <c:if test="${not empty relatedRooms}">
        <div style="margin-top:64px; padding-top:40px; border-top:1px solid var(--hairline);">
            <h2 class="section-serif-title" style="margin-bottom:22px;">Không gian tương tự tại <c:out value="${room.districtName}"/></h2>
            <div class="stay-grid">
                <c:forEach var="r" items="${relatedRooms}">
                    <a href="${pageContext.request.contextPath}/room?id=${r.id}" class="stay-card">
                        <img src="<c:out value='${r.imageUrl}'/>" alt="<c:out value='${r.title}'/>" class="stay-card-img" loading="lazy">
                        <div class="stay-card-grad"></div>
                        <div class="stay-price-pill tabular-nums"><c:out value="${r.formattedPrice}"/></div>
                        <div class="stay-card-info">
                            <h3 class="stay-card-title"><c:out value="${r.title}"/></h3>
                            <div class="stay-card-loc">
                                <span><c:out value="${r.districtName}"/> · <fmt:formatNumber value="${r.area}" maxFractionDigits="0"/> m²</span>
                            </div>
                        </div>
                    </a>
                </c:forEach>
            </div>
        </div>
    </c:if>
</section>

<%@ include file="fragments/footer.jsp" %>
