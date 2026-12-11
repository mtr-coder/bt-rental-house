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
                            <i class="fi fi-br-heart" aria-hidden="true"></i>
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
                        <i class="fi fi-br-marker" style="color:var(--blue);" aria-hidden="true"></i>
                        <span>Địa chỉ: <c:out value="${room.address}"/>, Quận <c:out value="${room.districtName}"/>, Đà Nẵng</span>
                    </div>

                    <div class="detail-stats-bar">
                        <div class="detail-stat-price tabular-nums"><c:out value="${room.formattedPrice}"/></div>
                        <div class="detail-stat-item">Diện tích: <strong class="tabular-nums"><fmt:formatNumber value="${room.area}" maxFractionDigits="1"/> m²</strong></div>
                        <div class="detail-stat-item">Cập nhật: <strong class="tabular-nums"><fmt:formatDate value="${room.createdAt}" pattern="dd/MM/yyyy"/></strong></div>
                    </div>

                    <c:if test="${not empty room.amenityList}">
                        <h2 class="detail-section-title">Tiện ích</h2>
                        <div class="amenities-grid">
                            <c:forEach var="am" items="${room.amenityList}">
                                <c:set var="amIcon" value="fi-br-shield-check"/>
                                <c:choose>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Điều hòa')}"><c:set var="amIcon" value="fi-br-snowflake"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Nóng lạnh')}"><c:set var="amIcon" value="fi-br-flame"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Wifi')}"><c:set var="amIcon" value="fi-br-wifi"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Gác lửng')}"><c:set var="amIcon" value="fi-br-layers"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Ban công')}"><c:set var="amIcon" value="fi-br-sun"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'để xe')}"><c:set var="amIcon" value="fi-br-motorcycle"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Giờ tự do')}"><c:set var="amIcon" value="fi-br-clock"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Nội thất')}"><c:set var="amIcon" value="fi-br-couch"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Máy giặt')}"><c:set var="amIcon" value="fi-br-refresh"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Thang máy')}"><c:set var="amIcon" value="fi-br-sort-alt"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Tủ lạnh')}"><c:set var="amIcon" value="fi-br-box"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'vân tay') or fn:containsIgnoreCase(am, 'An ninh')}"><c:set var="amIcon" value="fi-br-fingerprint"/></c:when>
                                    <c:when test="${fn:containsIgnoreCase(am, 'Bếp')}"><c:set var="amIcon" value="fi-br-utensils"/></c:when>
                                </c:choose>
                                <div class="amenity-row">
                                    <i class="fi ${amIcon}" aria-hidden="true"></i>
                                    <span><c:out value="${am}"/></span>
                                </div>
                            </c:forEach>
                        </div>
                    </c:if>

                    <h2 class="detail-section-title">Mô tả chi tiết</h2>
                    <p class="detail-desc"><c:out value="${room.description}"/></p>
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

            <!-- Cột phải: Card liên hệ chính chủ + Chat nhanh + Tin mới đăng -->
            <aside class="sidebar-stack">
                <c:set var="rawPhone" value="${room.contactPhone}" />
                <c:set var="maskedPhone" value="${fn:length(rawPhone) >= 6 ? fn:substring(rawPhone, 0, 6).concat(' ***') : rawPhone}" />

                <div class="owner-contact-card" id="ownerContactCard"
                     data-room-id="${room.id}"
                     data-chat-url="${pageContext.request.contextPath}/chat"
                     data-login-url="${pageContext.request.contextPath}/login"
                     data-csrf="${sessionScope.CSRF_TOKEN}"
                     data-logged-in="${not empty sessionScope.currentUser}">
                    <div class="owner-card-head">
                        <c:choose>
                            <c:when test="${not empty room.ownerAvatar}">
                                <img src="<c:out value='${room.ownerAvatar}'/>" alt="<c:out value='${room.contactName}'/>" class="owner-card-avatar">
                            </c:when>
                            <c:otherwise>
                                <div class="owner-card-avatar owner-card-avatar-fallback">
                                    <c:out value="${fn:toUpperCase(fn:substring(room.contactName, 0, 1))}"/>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        <div class="owner-card-meta">
                            <div class="owner-card-name"><c:out value="${room.contactName}"/></div>
                            <div class="owner-card-role">
                                <i class="fi fi-br-user" aria-hidden="true"></i>
                                <span>Chính chủ cho thuê</span>
                            </div>
                            <div class="owner-card-status">
                                <span class="owner-online-dot" aria-hidden="true"></span>
                                <span>Hoạt động gần đây</span>
                                <span class="owner-reply-rate">Phản hồi: <strong>96%</strong></span>
                            </div>
                        </div>
                    </div>

                    <div class="owner-card-stats">
                        <i class="fi fi-br-list" aria-hidden="true"></i>
                        <span>${ownerRoomCount > 0 ? ownerRoomCount : 1} tin đăng</span>
                        <span class="dot-sep">·</span>
                        <span>Xác thực trên TroTot3T</span>
                    </div>

                    <div class="owner-card-actions">
                        <button type="button" id="openChatBtn" class="owner-btn-chat" aria-expanded="false" aria-controls="roomChatDrawer">
                            <i class="fi fi-br-comment-alt" aria-hidden="true"></i>
                            <span>Chat<c:if test="${not empty chatMessages}"> (${fn:length(chatMessages)})</c:if></span>
                        </button>

                        <button type="button" id="revealPhoneBtn" class="owner-btn-phone tabular-nums"
                                data-phone="<c:out value='${rawPhone}'/>" data-revealed="false">
                            <i class="fi fi-br-phone-call" aria-hidden="true"></i>
                            <span>Hiện số <c:out value="${maskedPhone}"/></span>
                        </button>
                    </div>

                    <div class="quick-chat-row">
                        <span class="quick-chat-label">Chat nhanh:</span>
                        <div class="quick-chat-chips" id="quickChatChips">
                            <button type="button" class="quick-chat-chip" data-msg="Phòng này còn không ạ?">Phòng này còn không ạ?</button>
                            <button type="button" class="quick-chat-chip" data-msg="Tiền điện nước tính sao ạ?">Tiền điện nước tính sao ạ?</button>
                            <button type="button" class="quick-chat-chip" data-msg="Giờ giấc có tự do không?">Giờ giấc có tự do không?</button>
                            <button type="button" class="quick-chat-chip" data-msg="Khi nào qua xem phòng được ạ?">Khi nào qua xem phòng được ạ?</button>
                        </div>
                    </div>

                    <!-- Khung chat trực tiếp với chủ trọ -->
                    <div class="room-chat-drawer" id="roomChatDrawer" hidden>
                        <div class="room-chat-header">
                            <span>Nhắn tin với <strong><c:out value="${room.contactName}"/></strong></span>
                            <button type="button" id="closeChatBtn" class="room-chat-close" aria-label="Đóng khung chat">×</button>
                        </div>

                        <div class="room-chat-messages" id="roomChatMessages">
                            <c:choose>
                                <c:when test="${empty chatMessages}">
                                    <div class="room-chat-empty">Hãy gửi lời chào hoặc chọn câu hỏi nhanh ở trên để trao đổi trực tiếp với chủ phòng.</div>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="cm" items="${chatMessages}">
                                        <div class="chat-bubble-row ${cm.ownerMessage ? 'is-owner' : 'is-tenant'}">
                                            <div class="chat-bubble">
                                                <div class="chat-bubble-meta">
                                                    <strong><c:out value="${cm.senderName}"/></strong>
                                                    <span><fmt:formatDate value="${cm.createdAt}" pattern="HH:mm dd/MM"/></span>
                                                </div>
                                                <div class="chat-bubble-text"><c:out value="${cm.message}"/></div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <form id="roomChatForm" class="room-chat-form" action="${pageContext.request.contextPath}/chat" method="post">
                            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                            <input type="hidden" name="roomId" value="${room.id}">
                            <div class="room-chat-input-row">
                                <input type="text" name="message" id="roomChatInput" maxlength="500" required
                                       placeholder="Nhập tin nhắn hỏi chủ phòng...">
                                <button type="submit" class="room-chat-send-btn">Gửi</button>
                            </div>
                            <div id="roomChatStatus" class="room-chat-status" aria-live="polite"></div>
                        </form>
                    </div>

                    <c:if test="${canManage}">
                        <div style="display:flex; gap:8px; margin-top:12px; padding-top:12px; border-top:1px solid var(--border);">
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
