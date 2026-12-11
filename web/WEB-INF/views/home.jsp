<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Cho thuê phòng trọ Đà Nẵng, giá rẻ mới nhất — TroTot" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<!-- Thanh tìm kiếm nhanh kiểu Phongtro123 (KHÔNG Hero Banner) -->
<section class="search-strip-wrap">
    <div class="container">
        <div class="search-strip">
            <form action="${pageContext.request.contextPath}/home" method="get" class="search-strip-form" role="search">
                <div class="search-input-box">
                    <i class="fi fi-br-search" aria-hidden="true"></i>
                    <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Tìm tên đường, gần trường ĐH, tiện ích...">
                </div>

                <div class="search-input-box">
                    <i class="fi fi-br-home" aria-hidden="true"></i>
                    <select name="roomType" aria-label="Loại phòng">
                        <option value="">Tất cả loại hình</option>
                        <option value="PHONG_TRO" ${roomType == 'PHONG_TRO' ? 'selected' : ''}>Phòng trọ</option>
                        <option value="CAN_HO_MINI" ${roomType == 'CAN_HO_MINI' ? 'selected' : ''}>Căn hộ mini</option>
                        <option value="NGUYEN_CAN" ${roomType == 'NGUYEN_CAN' ? 'selected' : ''}>Nhà nguyên căn</option>
                        <option value="O_GHEP" ${roomType == 'O_GHEP' ? 'selected' : ''}>Ở ghép</option>
                    </select>
                </div>

                <div class="search-input-box">
                    <i class="fi fi-br-marker" aria-hidden="true"></i>
                    <select name="districtId" aria-label="Khu vực Đà Nẵng">
                        <option value="">Toàn Đà Nẵng</option>
                        <c:forEach var="d" items="${districts}">
                            <option value="${d.id}" ${districtId == d.id ? 'selected' : ''}>
                                <c:out value="${d.name}"/> (<c:out value="${d.roomCount}"/>)
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="search-input-box">
                    <i class="fi fi-br-coins" aria-hidden="true"></i>
                    <select name="priceRange" aria-label="Chọn giá">
                        <option value="">Chọn mức giá</option>
                        <option value="under2" ${priceRange == 'under2' ? 'selected' : ''}>Dưới 2 triệu</option>
                        <option value="2to3.5" ${priceRange == '2to3.5' ? 'selected' : ''}>2 – 3,5 triệu</option>
                        <option value="3.5to5" ${priceRange == '3.5to5' ? 'selected' : ''}>3,5 – 5 triệu</option>
                        <option value="over5" ${priceRange == 'over5' ? 'selected' : ''}>Trên 5 triệu</option>
                    </select>
                </div>

                <div class="search-input-box">
                    <i class="fi fi-br-expand" aria-hidden="true"></i>
                    <select name="areaRange" aria-label="Chọn diện tích">
                        <option value="">Chọn diện tích</option>
                        <option value="under20" ${areaRange == 'under20' ? 'selected' : ''}>Dưới 20 m²</option>
                        <option value="20to30" ${areaRange == '20to30' ? 'selected' : ''}>20 – 30 m²</option>
                        <option value="30to50" ${areaRange == '30to50' ? 'selected' : ''}>30 – 50 m²</option>
                        <option value="over50" ${areaRange == 'over50' ? 'selected' : ''}>Trên 50 m²</option>
                    </select>
                </div>

                <button type="submit" class="search-submit-btn">
                    <i class="fi fi-br-search" aria-hidden="true"></i>
                    <span>Tìm kiếm</span>
                </button>
            </form>
        </div>
    </div>
</section>

<div class="container">
    <div class="page-intro">
        <h1>Cho Thuê Phòng Trọ Đà Nẵng, Giá Rẻ, Chính Chủ Mới Nhất</h1>
        <p>Hiện có <strong class="tabular-nums"><c:out value="${totalRooms}"/></strong> tin đăng phòng trọ, căn hộ mini phù hợp tại Đà Nẵng.</p>
    </div>

    <c:if test="${not empty sessionScope.flashSuccess}">
        <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
        <c:remove var="flashSuccess" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.flashWarning}">
        <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
        <c:remove var="flashWarning" scope="session"/>
    </c:if>

    <!-- Lọc nhanh theo quận -->
    <div class="district-quick-links" aria-label="Khu vực phổ biến">
        <a href="${pageContext.request.contextPath}/home" class="district-tab ${empty districtId ? 'active' : ''}">Tất cả khu vực</a>
        <c:forEach var="d" items="${districts}">
            <a href="${pageContext.request.contextPath}/home?districtId=${d.id}"
               class="district-tab ${districtId == d.id ? 'active' : ''}">
                <c:out value="${d.name}"/> <span>(<c:out value="${d.roomCount}"/>)</span>
            </a>
        </c:forEach>
        <c:if test="${not empty q or not empty districtId or not empty roomType or not empty priceRange or not empty areaRange}">
            <a href="${pageContext.request.contextPath}/home" class="district-tab" style="color:var(--red); border-color:#FECACA;">× Xóa bộ lọc</a>
        </c:if>
    </div>

    <!-- Bố cục 2 cột chuẩn Phongtro123 -->
    <div class="portal-grid">
        <!-- Cột trái: Danh sách tin đăng -->
        <div class="listing-box">
            <div class="listing-box-head">
                <h2>Danh sách tin đăng (<span class="tabular-nums"><c:out value="${totalRooms}"/></span>)</h2>
                <c:url var="uNewest" value="/home">
                    <c:param name="sort" value="newest"/>
                    <c:if test="${not empty q}"><c:param name="q" value="${q}"/></c:if>
                    <c:if test="${not empty districtId}"><c:param name="districtId" value="${districtId}"/></c:if>
                    <c:if test="${not empty roomType}"><c:param name="roomType" value="${roomType}"/></c:if>
                    <c:if test="${not empty priceRange}"><c:param name="priceRange" value="${priceRange}"/></c:if>
                    <c:if test="${not empty areaRange}"><c:param name="areaRange" value="${areaRange}"/></c:if>
                </c:url>
                <c:url var="uPriceAsc" value="/home">
                    <c:param name="sort" value="price_asc"/>
                    <c:if test="${not empty q}"><c:param name="q" value="${q}"/></c:if>
                    <c:if test="${not empty districtId}"><c:param name="districtId" value="${districtId}"/></c:if>
                    <c:if test="${not empty roomType}"><c:param name="roomType" value="${roomType}"/></c:if>
                    <c:if test="${not empty priceRange}"><c:param name="priceRange" value="${priceRange}"/></c:if>
                    <c:if test="${not empty areaRange}"><c:param name="areaRange" value="${areaRange}"/></c:if>
                </c:url>
                <c:url var="uPriceDesc" value="/home">
                    <c:param name="sort" value="price_desc"/>
                    <c:if test="${not empty q}"><c:param name="q" value="${q}"/></c:if>
                    <c:if test="${not empty districtId}"><c:param name="districtId" value="${districtId}"/></c:if>
                    <c:if test="${not empty roomType}"><c:param name="roomType" value="${roomType}"/></c:if>
                    <c:if test="${not empty priceRange}"><c:param name="priceRange" value="${priceRange}"/></c:if>
                    <c:if test="${not empty areaRange}"><c:param name="areaRange" value="${areaRange}"/></c:if>
                </c:url>
                <c:url var="uAreaDesc" value="/home">
                    <c:param name="sort" value="area_desc"/>
                    <c:if test="${not empty q}"><c:param name="q" value="${q}"/></c:if>
                    <c:if test="${not empty districtId}"><c:param name="districtId" value="${districtId}"/></c:if>
                    <c:if test="${not empty roomType}"><c:param name="roomType" value="${roomType}"/></c:if>
                    <c:if test="${not empty priceRange}"><c:param name="priceRange" value="${priceRange}"/></c:if>
                    <c:if test="${not empty areaRange}"><c:param name="areaRange" value="${areaRange}"/></c:if>
                </c:url>

                <c:set var="currentSortLabel" value="Tin mới nhất"/>
                <c:choose>
                    <c:when test="${sort == 'price_asc'}"><c:set var="currentSortLabel" value="Giá thấp trước"/></c:when>
                    <c:when test="${sort == 'price_desc'}"><c:set var="currentSortLabel" value="Giá cao trước"/></c:when>
                    <c:when test="${sort == 'area_desc'}"><c:set var="currentSortLabel" value="Diện tích lớn nhất"/></c:when>
                </c:choose>

                <div class="sort-dropdown-wrap">
                    <button type="button" id="sortMenuBtn" class="sort-dropdown-btn" aria-haspopup="true" aria-expanded="false" aria-controls="sortMenu">
                        <span><c:out value="${currentSortLabel}"/></span>
                        <i class="fi fi-br-angle-small-down" aria-hidden="true"></i>
                    </button>

                    <div id="sortMenu" class="sort-dropdown-menu" role="menu">
                        <div class="sort-dropdown-title">Sắp xếp theo</div>

                        <a href="${uNewest}" class="sort-dropdown-item ${empty sort || sort == 'newest' ? 'active' : ''}" role="menuitemradio" aria-checked="${empty sort || sort == 'newest'}">
                            <span>Tin mới nhất</span>
                            <span class="sort-radio-indicator" aria-hidden="true">
                                <i class="fi fi-br-check"></i>
                            </span>
                        </a>

                        <a href="${uPriceAsc}" class="sort-dropdown-item ${sort == 'price_asc' ? 'active' : ''}" role="menuitemradio" aria-checked="${sort == 'price_asc'}">
                            <span>Giá thấp trước</span>
                            <span class="sort-radio-indicator" aria-hidden="true">
                                <i class="fi fi-br-check"></i>
                            </span>
                        </a>

                        <a href="${uPriceDesc}" class="sort-dropdown-item ${sort == 'price_desc' ? 'active' : ''}" role="menuitemradio" aria-checked="${sort == 'price_desc'}">
                            <span>Giá cao trước</span>
                            <span class="sort-radio-indicator" aria-hidden="true">
                                <i class="fi fi-br-check"></i>
                            </span>
                        </a>

                        <a href="${uAreaDesc}" class="sort-dropdown-item ${sort == 'area_desc' ? 'active' : ''}" role="menuitemradio" aria-checked="${sort == 'area_desc'}">
                            <span>Diện tích lớn nhất</span>
                            <span class="sort-radio-indicator" aria-hidden="true">
                                <i class="fi fi-br-check"></i>
                            </span>
                        </a>
                    </div>
                </div>
            </div>

            <c:choose>
                <c:when test="${empty rooms}">
                    <div style="padding:48px 20px; text-align:center;">
                        <h3 style="margin:0 0 8px; font-size:17px;">Không tìm thấy tin đăng phù hợp</h3>
                        <p style="margin:0 0 16px; color:var(--ink-muted);">Bạn hãy thử mở rộng khoảng giá, diện tích hoặc chọn quận khác.</p>
                        <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Xem tất cả tin đăng</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="r" items="${rooms}">
                        <article class="listing-item">
                            <a href="${pageContext.request.contextPath}/room?id=${r.id}" class="listing-thumb-wrap">
                                <img src="<c:out value='${r.imageUrl}'/>" alt="<c:out value='${r.title}'/>" loading="lazy">
                                <span class="listing-views-tag tabular-nums"><c:out value="${r.views}"/> lượt xem</span>
                                <button type="button" class="stay-heart-btn"
                                        data-room-id="${r.id}"
                                        data-title="<c:out value='${r.title}'/>"
                                        data-price="<c:out value='${r.formattedPrice}'/>"
                                        data-img="<c:out value='${r.imageUrl}'/>"
                                        data-url="${pageContext.request.contextPath}/room?id=${r.id}"
                                        aria-label="Lưu tin">
                                    <i class="fi fi-br-heart" aria-hidden="true"></i>
                                </button>
                            </a>

                            <div class="listing-content">
                                <h3 class="listing-title">
                                    <a href="${pageContext.request.contextPath}/room?id=${r.id}"><c:out value="${r.title}"/></a>
                                </h3>

                                <div class="listing-meta-line">
                                    <span class="listing-price tabular-nums"><c:out value="${r.formattedPrice}"/></span>
                                    <span class="listing-area tabular-nums"><fmt:formatNumber value="${r.area}" maxFractionDigits="1"/> m²</span>
                                    <a href="${pageContext.request.contextPath}/home?districtId=${r.districtId}" class="listing-loc">
                                        <c:out value="${r.districtName}"/>, Đà Nẵng
                                    </a>
                                </div>

                                <p class="listing-desc"><c:out value="${r.description}"/></p>

                                <div class="listing-footer">
                                    <div class="listing-owner">
                                        <c:choose>
                                            <c:when test="${not empty r.ownerAvatar}">
                                                <img src="<c:out value='${r.ownerAvatar}'/>" alt="<c:out value='${r.contactName}'/>" class="owner-circle owner-avatar-img">
                                            </c:when>
                                            <c:otherwise>
                                                <span class="owner-circle"><c:out value="${r.contactName.substring(0, 1).toUpperCase()}"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                        <span><c:out value="${r.contactName}"/> · <span style="color:var(--ink-muted);"><fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy"/></span></span>
                                    </div>
                                    <a href="tel:<c:out value='${r.contactPhone}'/>" class="listing-call-btn tabular-nums">
                                        <i class="fi fi-br-phone-call" aria-hidden="true"></i>
                                        Gọi <c:out value="${r.contactPhone}"/>
                                    </a>
                                </div>
                            </div>
                        </article>
                    </c:forEach>

                    <c:if test="${totalPages > 1}">
                        <nav class="pagination" aria-label="Phân trang">
                            <c:forEach begin="1" end="${totalPages}" var="p">
                                <c:url var="pageUrl" value="/home">
                                    <c:param name="page" value="${p}"/>
                                    <c:if test="${not empty q}"><c:param name="q" value="${q}"/></c:if>
                                    <c:if test="${not empty districtId}"><c:param name="districtId" value="${districtId}"/></c:if>
                                    <c:if test="${not empty priceRange}"><c:param name="priceRange" value="${priceRange}"/></c:if>
                                    <c:if test="${not empty areaRange}"><c:param name="areaRange" value="${areaRange}"/></c:if>
                                    <c:if test="${not empty roomType}"><c:param name="roomType" value="${roomType}"/></c:if>
                                    <c:if test="${not empty sort}"><c:param name="sort" value="${sort}"/></c:if>
                                </c:url>
                                <a href="${pageUrl}" class="page-num tabular-nums ${p == currentPage ? 'active' : ''}">${p}</a>
                            </c:forEach>
                        </nav>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Cột phải: Sidebar Phongtro123 -->
        <aside class="sidebar-stack">
            <div class="sidebar-box">
                <h3 class="sidebar-title">Xem theo khoảng giá</h3>
                <div class="sidebar-links-2col">
                    <a href="${pageContext.request.contextPath}/home?priceRange=under2" class="sidebar-link ${priceRange == 'under2' ? 'active' : ''}">› Dưới 2 triệu</a>
                    <a href="${pageContext.request.contextPath}/home?priceRange=2to3.5" class="sidebar-link ${priceRange == '2to3.5' ? 'active' : ''}">› 2 – 3,5 triệu</a>
                    <a href="${pageContext.request.contextPath}/home?priceRange=3.5to5" class="sidebar-link ${priceRange == '3.5to5' ? 'active' : ''}">› 3,5 – 5 triệu</a>
                    <a href="${pageContext.request.contextPath}/home?priceRange=over5" class="sidebar-link ${priceRange == 'over5' ? 'active' : ''}">› Trên 5 triệu</a>
                </div>
            </div>

            <div class="sidebar-box">
                <h3 class="sidebar-title">Xem theo diện tích</h3>
                <div class="sidebar-links-2col">
                    <a href="${pageContext.request.contextPath}/home?areaRange=under20" class="sidebar-link ${areaRange == 'under20' ? 'active' : ''}">› Dưới 20 m²</a>
                    <a href="${pageContext.request.contextPath}/home?areaRange=20to30" class="sidebar-link ${areaRange == '20to30' ? 'active' : ''}">› 20 – 30 m²</a>
                    <a href="${pageContext.request.contextPath}/home?areaRange=30to50" class="sidebar-link ${areaRange == '30to50' ? 'active' : ''}">› 30 – 50 m²</a>
                    <a href="${pageContext.request.contextPath}/home?areaRange=over50" class="sidebar-link ${areaRange == 'over50' ? 'active' : ''}">› Trên 50 m²</a>
                </div>
            </div>

            <div class="sidebar-box">
                <h3 class="sidebar-title">Khu vực Đà Nẵng</h3>
                <c:forEach var="d" items="${districts}">
                    <a href="${pageContext.request.contextPath}/home?districtId=${d.id}"
                       class="sidebar-district-row ${districtId == d.id ? 'active' : ''}">
                        <span>› Quận <c:out value="${d.name}"/></span>
                        <span class="tabular-nums">(<c:out value="${d.roomCount}"/>)</span>
                    </a>
                </c:forEach>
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

<%@ include file="fragments/footer.jsp" %>
