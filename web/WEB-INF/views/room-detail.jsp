<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${room.title} — TroTot" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="detail-page">
    <div class="container">
        <nav class="breadcrumb" aria-label="Đường dẫn">
            <a href="${pageContext.request.contextPath}/home">Trang chủ</a>
            <span class="sep">/</span>
            <a href="${pageContext.request.contextPath}/home?roomType=${room.roomType}"><c:out value="${room.roomTypeLabel}"/></a>
            <span class="sep">/</span>
            <a href="${pageContext.request.contextPath}/home?districtId=${room.districtId}">Quận <c:out value="${room.districtName}"/></a>
            <span class="sep">/</span>
            <span class="current"><c:out value="${room.title}"/></span>
        </nav>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>

        <div class="portal-grid">
            <!-- Cột trái: Chi tiết tin đăng -->
            <div>
                <div class="detail-card-main">
                    <c:set var="gallery" value="${room.galleryList}" />
                    <div class="detail-gallery-box">
                        <img id="detailMainImg" src="<c:out value='${room.imageUrl}'/>" alt="<c:out value='${room.title}'/>">
                        <button type="button" class="stay-heart-btn"
                                data-room-id="${room.id}"
                                data-title="<c:out value='${room.title}'/>"
                                data-price="<c:out value='${room.formattedPrice}'/>"
                                data-img="<c:out value='${room.imageUrl}'/>"
                                data-url="${pageContext.request.contextPath}/room?id=${room.id}"
                                aria-label="Lưu tin">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                            </svg>
                        </button>
                    </div>

                    <c:if test="${fn:length(gallery) > 1}">
                        <div class="detail-thumbs">
                            <c:forEach var="imgSrc" items="${gallery}" varStatus="st">
                                <button type="button" class="detail-thumb ${st.first ? 'active' : ''}" data-src="<c:out value='${imgSrc}'/>">
                                    <img src="<c:out value='${imgSrc}'/>" alt="<c:out value='${room.title}'/> - Ảnh ${st.count}">
                                </button>
                            </c:forEach>
                        </div>
                    </c:if>

                    <h1 class="detail-title"><c:out value="${room.title}"/></h1>

                    <div class="detail-address">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--blue)" stroke-width="2">
                            <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                            <circle cx="12" cy="10" r="3"></circle>
                        </svg>
                        <span>Địa chỉ: <c:out value="${room.address}"/>, Quận <c:out value="${room.districtName}"/>, Đà Nẵng</span>
                    </div>

                    <div class="detail-stats-bar">
                        <div class="detail-stat-price tabular-nums"><c:out value="${room.formattedPrice}"/></div>
                        <div class="detail-stat-item">Diện tích: <strong class="tabular-nums"><fmt:formatNumber value="${room.area}" maxFractionDigits="1"/> m²</strong></div>
                        <div class="detail-stat-item">Mã tin: <strong class="tabular-nums">#<c:out value="${room.id}"/></strong></div>
                        <div class="detail-stat-item">Cập nhật: <strong class="tabular-nums"><fmt:formatDate value="${room.createdAt}" pattern="dd/MM/yyyy"/></strong></div>
                    </div>

                    <h2 class="detail-section-title">Thông tin mô tả</h2>
                    <p class="detail-desc"><c:out value="${room.description}"/></p>

                    <c:if test="${not empty room.amenityList}">
                        <h2 class="detail-section-title">Tiện ích phòng</h2>
                        <div class="amenities-grid">
                            <c:forEach var="am" items="${room.amenityList}">
                                <div class="amenity-row">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                                        <polyline points="20 6 9 17 4 12"></polyline>
                                    </svg>
                                    <span><c:out value="${am}"/></span>
                                </div>
                            </c:forEach>
                        </div>
                    </c:if>

                    <h2 class="detail-section-title">Đặc điểm tin đăng</h2>
                    <table class="data-table" style="border:1px solid var(--border);">
                        <tbody>
                            <tr>
                                <td style="width:170px; font-weight:600; background:var(--surface-alt);">Mã tin</td>
                                <td class="tabular-nums">#<c:out value="${room.id}"/></td>
                            </tr>
                            <tr>
                                <td style="font-weight:600; background:var(--surface-alt);">Loại tin rao</td>
                                <td><c:out value="${room.roomTypeLabel}"/></td>
                            </tr>
                            <tr>
                                <td style="font-weight:600; background:var(--surface-alt);">Khu vực</td>
                                <td>Quận <c:out value="${room.districtName}"/>, Đà Nẵng</td>
                            </tr>
                            <tr>
                                <td style="font-weight:600; background:var(--surface-alt);">Lượt xem</td>
                                <td class="tabular-nums"><c:out value="${room.views}"/></td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <!-- Tin cùng khu vực -->
                <c:if test="${not empty relatedRooms}">
                    <div class="listing-box" style="margin-top:20px;">
                        <div class="listing-box-head">
                            <h2>Phòng trọ cùng khu vực Quận <c:out value="${room.districtName}"/></h2>
                        </div>
                        <c:forEach var="r" items="${relatedRooms}">
                            <article class="listing-item">
                                <a href="${pageContext.request.contextPath}/room?id=${r.id}" class="listing-thumb-wrap">
                                    <img src="<c:out value='${r.imageUrl}'/>" alt="<c:out value='${r.title}'/>" loading="lazy">
                                </a>
                                <div class="listing-content">
                                    <h3 class="listing-title">
                                        <a href="${pageContext.request.contextPath}/room?id=${r.id}"><c:out value="${r.title}"/></a>
                                    </h3>
                                    <div class="listing-meta-line">
                                        <span class="listing-price tabular-nums"><c:out value="${r.formattedPrice}"/></span>
                                        <span class="listing-area tabular-nums"><fmt:formatNumber value="${r.area}" maxFractionDigits="1"/> m²</span>
                                        <span class="listing-loc"><c:out value="${r.districtName}"/></span>
                                    </div>
                                    <p class="listing-desc"><c:out value="${r.description}"/></p>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                </c:if>
            </div>

            <!-- Cột phải: Thông tin chủ nhà + Đặt lịch xem phòng + Tin mới đăng -->
            <aside class="sidebar-stack">
                <div class="owner-contact-box">
                    <c:choose>
                        <c:when test="${not empty room.ownerAvatar}">
                            <img src="<c:out value='${room.ownerAvatar}'/>" alt="<c:out value='${room.contactName}'/>" class="owner-avatar-lg owner-avatar-lg-img">
                        </c:when>
                        <c:otherwise>
                            <div class="owner-avatar-lg"><c:out value="${room.contactName.substring(0, 1).toUpperCase()}"/></div>
                        </c:otherwise>
                    </c:choose>
                    <div style="font-size:16px; font-weight:700; color:var(--ink); margin-bottom:4px;"><c:out value="${room.contactName}"/></div>
                    <div class="owner-verified-sub">
                        <span class="owner-online-dot" aria-hidden="true"></span>
                        <span>Chủ phòng chính chủ</span>
                    </div>

                    <a href="tel:<c:out value='${room.contactPhone}'/>" class="btn-call-green tabular-nums">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                            <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"></path>
                        </svg>
                        <span><c:out value="${room.contactPhone}"/></span>
                    </a>

                    <c:if test="${canManage}">
                        <div style="display:flex; gap:8px; margin-top:10px; padding-top:10px; border-top:1px solid #F0D999;">
                            <a href="${pageContext.request.contextPath}/user/room/edit?id=${room.id}" class="btn btn-outline btn-sm" style="flex:1;">Chỉnh sửa</a>
                            <form action="${pageContext.request.contextPath}/user/room/delete" method="post" class="inline-form" style="flex:1;"
                                  data-confirm="Bạn chắc chắn muốn xóa tin phòng này?">
                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                <input type="hidden" name="id" value="${room.id}">
                                <button type="submit" class="btn btn-danger btn-sm btn-block">Xóa tin</button>
                            </form>
                        </div>
                    </c:if>
                </div>

                <!-- Form Đặt lịch xem phòng -->
                <div class="booking-form-box">
                    <h3 class="sidebar-title">Đặt lịch hẹn xem phòng</h3>
                    <form action="${pageContext.request.contextPath}/booking" method="post">
                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                        <input type="hidden" name="roomId" value="${room.id}">
                        <input type="hidden" id="guestsInput" name="guests" value="1">

                        <div class="form-group">
                            <label class="form-label" for="visitorName">Họ tên của bạn *</label>
                            <input type="text" id="visitorName" name="visitorName" class="form-control" required
                                   value="<c:out value='${not empty sessionScope.currentUser ? sessionScope.currentUser.fullName : ""}'/>"
                                   placeholder="Nhập họ tên">
                        </div>

                        <div class="booking-meta-row">
                            <div class="form-group" style="margin-bottom:0;">
                                <label class="form-label" for="visitorPhone">Số điện thoại *</label>
                                <input type="tel" id="visitorPhone" name="visitorPhone" class="form-control" required pattern="0[0-9]{9,10}"
                                       value="<c:out value='${not empty sessionScope.currentUser ? sessionScope.currentUser.phone : ""}'/>"
                                       placeholder="0905xxxxxx">
                            </div>
                            <div class="form-group" style="margin-bottom:0;">
                                <label class="form-label" for="visitDate">Ngày xem *</label>
                                <input type="date" id="visitDate" name="visitDate" class="form-control" required>
                            </div>
                        </div>

                        <div class="form-group" style="margin-top:10px;">
                            <label class="form-label" for="note">Ghi chú cho chủ trọ</label>
                            <input type="text" id="note" name="note" class="form-control" placeholder="Khung giờ rảnh, hỏi thêm...">
                        </div>

                        <div class="stepper-row">
                            <span>Số người ở dự kiến</span>
                            <div class="stepper-ctrl">
                                <button type="button" id="guestMinus" class="stepper-btn" aria-label="Giảm">−</button>
                                <strong id="guestCountDisplay" style="min-width:60px; text-align:center;">1 người</strong>
                                <button type="button" id="guestPlus" class="stepper-btn" aria-label="Tăng">+</button>
                            </div>
                        </div>

                        <button type="submit" class="btn btn-accent btn-block">Gửi lịch hẹn xem phòng</button>
                    </form>
                </div>

                <c:if test="${not empty latestRooms}">
                    <div class="sidebar-box">
                        <h3 class="sidebar-title">Tin mới đăng</h3>
                        <c:forEach var="lr" items="${latestRooms}">
                            <a href="${pageContext.request.contextPath}/room?id=${lr.id}" class="latest-item">
                                <img src="<c:out value='${lr.imageUrl}'/>" alt="<c:out value='${lr.title}'/>" loading="lazy">
                                <div>
                                    <div class="latest-title"><c:out value="${lr.title}"/></div>
                                    <div class="latest-price tabular-nums"><c:out value="${lr.formattedPrice}"/></div>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:if>
            </aside>
        </div>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
