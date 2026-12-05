<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="TroTot — Tìm kiếm Phòng trọ & Căn hộ mini Đà Nẵng" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="search-band">
    <div class="container">
        <div class="search-head">
            <div>
                <h1>Tìm phòng trọ minh bạch tại Đà Nẵng</h1>
                <p>Thông tin kiểm duyệt rõ ràng theo quận, mức giá, diện tích và tiện ích thực tế.</p>
            </div>
            <c:if test="${not empty sessionScope.currentUser}">
                <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-primary">
                    Đăng tin cho thuê mới
                </a>
            </c:if>
        </div>

        <form action="${pageContext.request.contextPath}/home" method="get" class="filter-form" role="search">
            <input type="text" name="q" class="form-control" value="<c:out value='${q}'/>"
                   placeholder="Tìm theo tên đường, trường ĐH, tiện ích...">

            <select name="districtId" class="form-select" aria-label="Chọn quận">
                <option value="">Tất cả quận</option>
                <c:forEach var="d" items="${districts}">
                    <option value="${d.id}" ${districtId == d.id ? 'selected' : ''}>
                        <c:out value="${d.name}"/> (<c:out value="${d.roomCount}"/>)
                    </option>
                </c:forEach>
            </select>

            <select name="priceRange" class="form-select" aria-label="Khoảng giá">
                <option value="">Mọi mức giá</option>
                <option value="under2" ${priceRange == 'under2' ? 'selected' : ''}>Dưới 2 triệu</option>
                <option value="2to3.5" ${priceRange == '2to3.5' ? 'selected' : ''}>2 – 3,5 triệu</option>
                <option value="3.5to5" ${priceRange == '3.5to5' ? 'selected' : ''}>3,5 – 5 triệu</option>
                <option value="over5" ${priceRange == 'over5' ? 'selected' : ''}>Trên 5 triệu</option>
            </select>

            <select name="roomType" class="form-select" aria-label="Loại hình">
                <option value="">Tất cả loại hình</option>
                <option value="PHONG_TRO" ${roomType == 'PHONG_TRO' ? 'selected' : ''}>Phòng trọ</option>
                <option value="CAN_HO_MINI" ${roomType == 'CAN_HO_MINI' ? 'selected' : ''}>Căn hộ mini</option>
                <option value="NGUYEN_CAN" ${roomType == 'NGUYEN_CAN' ? 'selected' : ''}>Nhà nguyên căn</option>
                <option value="O_GHEP" ${roomType == 'O_GHEP' ? 'selected' : ''}>Ở ghép</option>
            </select>

            <select name="minArea" class="form-select" aria-label="Diện tích tối thiểu">
                <option value="">Diện tích</option>
                <option value="15" ${minArea == 15.0 ? 'selected' : ''}>Từ 15 m²</option>
                <option value="20" ${minArea == 20.0 ? 'selected' : ''}>Từ 20 m²</option>
                <option value="30" ${minArea == 30.0 ? 'selected' : ''}>Từ 30 m²</option>
                <option value="50" ${minArea == 50.0 ? 'selected' : ''}>Từ 50 m²</option>
            </select>

            <input type="hidden" name="sort" value="<c:out value='${sort}'/>">
            <button type="submit" class="btn btn-primary">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <circle cx="11" cy="11" r="8"></circle>
                    <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                </svg>
                Tìm kiếm
            </button>
        </form>

        <div class="district-strip" aria-label="Lọc nhanh theo quận">
            <a href="${pageContext.request.contextPath}/home" class="district-pill ${empty districtId ? 'active' : ''}">
                Tất cả khu vực
            </a>
            <c:forEach var="d" items="${districts}">
                <a href="${pageContext.request.contextPath}/home?districtId=${d.id}"
                   class="district-pill ${districtId == d.id ? 'active' : ''}">
                    <span><c:out value="${d.name}"/></span>
                    <span class="count tabular-nums">(<c:out value="${d.roomCount}"/>)</span>
                </a>
            </c:forEach>
        </div>
    </div>
</section>

<section class="section-main">
    <div class="container">
        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>

        <div class="results-toolbar">
            <div class="results-meta">
                Tìm thấy <strong class="tabular-nums"><c:out value="${totalRooms}"/></strong> phòng trọ phù hợp
                <c:if test="${not empty q or not empty districtId or not empty roomType or not empty priceRange or not empty minArea}">
                    · <a href="${pageContext.request.contextPath}/home" style="color: var(--color-primary); font-weight: 500;">Xóa bộ lọc</a>
                </c:if>
            </div>

            <form action="${pageContext.request.contextPath}/home" method="get" class="sort-group">
                <input type="hidden" name="q" value="<c:out value='${q}'/>">
                <c:if test="${not empty districtId}"><input type="hidden" name="districtId" value="${districtId}"></c:if>
                <input type="hidden" name="priceRange" value="<c:out value='${priceRange}'/>">
                <input type="hidden" name="roomType" value="<c:out value='${roomType}'/>">
                <c:if test="${not empty minArea}"><input type="hidden" name="minArea" value="${minArea}"></c:if>
                <label for="sortSelect">Sắp xếp:</label>
                <select id="sortSelect" name="sort" class="form-select" onchange="this.form.submit()">
                    <option value="newest" ${sort == 'newest' ? 'selected' : ''}>Mới đăng nhất</option>
                    <option value="price_asc" ${sort == 'price_asc' ? 'selected' : ''}>Giá thấp đến cao</option>
                    <option value="price_desc" ${sort == 'price_desc' ? 'selected' : ''}>Giá cao đến thấp</option>
                    <option value="area_desc" ${sort == 'area_desc' ? 'selected' : ''}>Diện tích lớn nhất</option>
                    <option value="views_desc" ${sort == 'views_desc' ? 'selected' : ''}>Xem nhiều nhất</option>
                </select>
            </form>
        </div>

        <c:choose>
            <c:when test="${empty rooms}">
                <div class="empty-state">
                    <h3>Không tìm thấy phòng trọ phù hợp</h3>
                    <p>Hãy thử nới lỏng khoảng giá, chọn khu vực khác hoặc xóa từ khóa tìm kiếm.</p>
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-outline">Xem tất cả phòng trọ</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="room-grid">
                    <c:forEach var="r" items="${rooms}">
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
                                <h2 class="room-title"><c:out value="${r.title}"/></h2>
                                <div class="room-location">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                        <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                        <circle cx="12" cy="10" r="3"></circle>
                                    </svg>
                                    <span><c:out value="${r.address}"/>, <c:out value="${r.districtName}"/></span>
                                </div>
                                <c:if test="${not empty r.amenityList}">
                                    <div class="room-amenities">
                                        <c:forEach var="am" items="${r.amenityList}" varStatus="st">
                                            <c:if test="${st.index < 3}">
                                                <span class="amenity-chip"><c:out value="${am}"/></span>
                                            </c:if>
                                        </c:forEach>
                                        <c:if test="${r.amenityList.size() > 3}">
                                            <span class="amenity-chip">+${r.amenityList.size() - 3}</span>
                                        </c:if>
                                    </div>
                                </c:if>
                                <div class="room-footer">
                                    <span><c:out value="${r.contactName}"/></span>
                                    <span class="tabular-nums"><c:out value="${r.views}"/> lượt xem</span>
                                </div>
                            </div>
                        </a>
                    </c:forEach>
                </div>

                <c:if test="${totalPages > 1}">
                    <nav class="pagination" aria-label="Phân trang">
                        <c:forEach begin="1" end="${totalPages}" var="p">
                            <c:url var="pageUrl" value="/home">
                                <c:param name="page" value="${p}"/>
                                <c:if test="${not empty q}"><c:param name="q" value="${q}"/></c:if>
                                <c:if test="${not empty districtId}"><c:param name="districtId" value="${districtId}"/></c:if>
                                <c:if test="${not empty priceRange}"><c:param name="priceRange" value="${priceRange}"/></c:if>
                                <c:if test="${not empty roomType}"><c:param name="roomType" value="${roomType}"/></c:if>
                                <c:if test="${not empty minArea}"><c:param name="minArea" value="${minArea}"/></c:if>
                                <c:if test="${not empty sort}"><c:param name="sort" value="${sort}"/></c:if>
                            </c:url>
                            <a href="${pageUrl}" class="page-btn tabular-nums ${p == currentPage ? 'active' : ''}">${p}</a>
                        </c:forEach>
                    </nav>
                </c:if>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
