<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="TroTot — Không gian sống & Phòng trọ Đà Nẵng" scope="request"/>
<c:set var="bodyClass" value="page-home" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<!-- ================= HERO 3 SLIDE ĐIỆN ẢNH ================= -->
<section id="heroSection" class="hero">
    <div class="hero-slides">
        <div class="hero-slide active">
            <div class="hero-photo" style="background-image:url('https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=2000&q=85'); background-position:center 58%;"></div>
            <div class="hero-tint"></div>
            <h1 class="hero-title"><span class="hero-title-word">SỐNG ĐẸP ĐÀ NẴNG</span></h1>
        </div>
        <div class="hero-slide">
            <div class="hero-photo" style="background-image:url('https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=2000&q=85'); background-position:center 55%;"></div>
            <div class="hero-tint"></div>
            <h1 class="hero-title"><span class="hero-title-word">TÌM CHỐN AN CƯ</span></h1>
        </div>
        <div class="hero-slide">
            <div class="hero-photo" style="background-image:url('https://images.unsplash.com/photo-1493809842364-78817add7ffb?auto=format&fit=crop&w=2000&q=85'); background-position:center 48%;"></div>
            <div class="hero-tint"></div>
            <h1 class="hero-title"><span class="hero-title-word">KHÁM PHÁ KHÔNG GIAN</span></h1>
        </div>
    </div>

    <div id="heroMist" class="hero-mist" aria-hidden="true"></div>
    <div class="hero-bottom-fade" aria-hidden="true"></div>

    <!-- Cột ảnh tròn bên phải trên vòng đồng tâm -->
    <div class="hero-rail">
        <div id="railCaption" class="rail-caption">
            <div class="rail-bar" aria-hidden="true"></div>
            <div>
                <h2 id="railCapTitle">Khám phá Đà Nẵng</h2>
                <p id="railCapDesc">Những căn phòng ngập nắng, gần trung tâm và biển Mỹ Khê được tuyển chọn kỹ lưỡng.</p>
            </div>
        </div>
        <div class="rail-connector" aria-hidden="true"></div>
        <div class="rail-thumbs">
            <div class="rail-ring inner" aria-hidden="true"></div>
            <div class="rail-ring outer" aria-hidden="true"></div>
            <button type="button" class="rail-thumb active" aria-label="Slide 1"
                    data-title="Khám phá Đà Nẵng"
                    data-desc="Những căn phòng ngập nắng, gần trung tâm và biển Mỹ Khê được tuyển chọn kỹ lưỡng.">
                <img src="https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=300&q=80" alt="">
            </button>
            <button type="button" class="rail-thumb" aria-label="Slide 2"
                    data-title="Chốn an cư lý tưởng"
                    data-desc="Từ phòng trọ sinh viên gọn gàng đến căn hộ mini đầy đủ nội thất, minh bạch giá thuê.">
                <img src="https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=300&q=80" alt="">
            </button>
            <button type="button" class="rail-thumb" aria-label="Slide 3"
                    data-title="Đặt lịch xem trực tiếp"
                    data-desc="Kết nối thẳng với chủ nhà, xem phòng thực tế trước khi ký hợp đồng an toàn.">
                <img src="https://images.unsplash.com/photo-1493809842364-78817add7ffb?auto=format&fit=crop&w=300&q=80" alt="">
            </button>
        </div>
    </div>

    <!-- Thanh tìm kiếm trắng nổi -->
    <div class="hero-search-wrap">
        <form action="${pageContext.request.contextPath}/home#stays" method="get" class="hero-search" role="search">
            <div class="search-field">
                <div class="search-field-top">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                        <circle cx="12" cy="10" r="3"></circle>
                    </svg>
                    <span>Khu vực</span>
                </div>
                <select name="districtId" aria-label="Chọn quận">
                    <option value="">Tất cả quận Đà Nẵng</option>
                    <c:forEach var="d" items="${districts}">
                        <option value="${d.id}" ${districtId == d.id ? 'selected' : ''}>
                            <c:out value="${d.name}"/> (<c:out value="${d.roomCount}"/>)
                        </option>
                    </c:forEach>
                </select>
            </div>

            <div class="search-field">
                <div class="search-field-top">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <line x1="12" y1="1" x2="12" y2="23"></line>
                        <path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"></path>
                    </svg>
                    <span>Mức giá</span>
                </div>
                <select name="priceRange" aria-label="Khoảng giá">
                    <option value="">Mọi mức giá</option>
                    <option value="under2" ${priceRange == 'under2' ? 'selected' : ''}>Dưới 2 triệu</option>
                    <option value="2to3.5" ${priceRange == '2to3.5' ? 'selected' : ''}>2 – 3,5 triệu</option>
                    <option value="3.5to5" ${priceRange == '3.5to5' ? 'selected' : ''}>3,5 – 5 triệu</option>
                    <option value="over5" ${priceRange == 'over5' ? 'selected' : ''}>Trên 5 triệu</option>
                </select>
            </div>

            <div class="search-field">
                <div class="search-field-top">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <path d="M3 10.5L12 3l9 7.5"></path>
                        <path d="M5 9.5V20a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V9.5"></path>
                    </svg>
                    <span>Loại hình</span>
                </div>
                <select name="roomType" aria-label="Loại hình">
                    <option value="">Tất cả loại hình</option>
                    <option value="PHONG_TRO" ${roomType == 'PHONG_TRO' ? 'selected' : ''}>Phòng trọ</option>
                    <option value="CAN_HO_MINI" ${roomType == 'CAN_HO_MINI' ? 'selected' : ''}>Căn hộ mini</option>
                    <option value="NGUYEN_CAN" ${roomType == 'NGUYEN_CAN' ? 'selected' : ''}>Nhà nguyên căn</option>
                    <option value="O_GHEP" ${roomType == 'O_GHEP' ? 'selected' : ''}>Ở ghép</option>
                </select>
            </div>

            <div class="search-field">
                <div class="search-field-top">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                        <circle cx="11" cy="11" r="8"></circle>
                        <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                    </svg>
                    <span>Từ khóa</span>
                </div>
                <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Đường, ĐH Bách Khoa, ban công...">
            </div>

            <button type="submit" class="search-send-btn" aria-label="Tìm kiếm">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="22" y1="2" x2="11" y2="13"></line>
                    <polygon points="22 2 15 22 11 13 2 9 22 2"></polygon>
                </svg>
            </button>
        </form>
    </div>
</section>

<!-- ================= KHÔNG GIAN NỔI BẬT (4 CỘT ẢNH DỌC) ================= -->
<section id="stays" class="stays-section">
    <c:if test="${not empty sessionScope.flashSuccess}">
        <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
        <c:remove var="flashSuccess" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.flashWarning}">
        <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
        <c:remove var="flashWarning" scope="session"/>
    </c:if>

    <div class="section-header-row">
        <h2 class="section-serif-title">Không gian gợi ý dành cho bạn</h2>
        <div class="section-actions-right">
            <form action="${pageContext.request.contextPath}/home#stays" method="get" style="margin:0;">
                <input type="hidden" name="q" value="<c:out value='${q}'/>">
                <c:if test="${not empty districtId}"><input type="hidden" name="districtId" value="${districtId}"></c:if>
                <input type="hidden" name="priceRange" value="<c:out value='${priceRange}'/>">
                <input type="hidden" name="roomType" value="<c:out value='${roomType}'/>">
                <select name="sort" class="pill-outline-btn" onchange="this.form.submit()" aria-label="Sắp xếp">
                    <option value="newest" ${sort == 'newest' ? 'selected' : ''}>Mới nhất</option>
                    <option value="price_asc" ${sort == 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                    <option value="price_desc" ${sort == 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                    <option value="area_desc" ${sort == 'area_desc' ? 'selected' : ''}>Rộng nhất</option>
                </select>
            </form>
            <c:if test="${not empty q or not empty districtId or not empty roomType or not empty priceRange}">
                <a href="${pageContext.request.contextPath}/home#stays" class="pill-outline-btn">Xem tất cả</a>
            </c:if>
        </div>
    </div>

    <div class="district-bar" aria-label="Lọc nhanh theo quận">
        <a href="${pageContext.request.contextPath}/home#stays" class="district-chip ${empty districtId ? 'active' : ''}">Tất cả (${totalRooms})</a>
        <c:forEach var="d" items="${districts}">
            <a href="${pageContext.request.contextPath}/home?districtId=${d.id}#stays"
               class="district-chip ${districtId == d.id ? 'active' : ''}">
                <c:out value="${d.name}"/>
            </a>
        </c:forEach>
    </div>

    <c:choose>
        <c:when test="${empty rooms}">
            <div class="card-box" style="text-align:center; padding:56px 20px;">
                <h3 style="font-family:var(--font-serif); font-size:24px; margin:0 0 8px;">Chưa tìm thấy phòng phù hợp</h3>
                <p style="color:var(--ink-muted); margin:0 0 20px;">Hãy thử mở rộng mức giá hoặc chọn khu vực khác tại Đà Nẵng.</p>
                <a href="${pageContext.request.contextPath}/home#stays" class="btn btn-primary">Xem toàn bộ danh sách</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="stay-grid">
                <c:forEach var="r" items="${rooms}">
                    <a href="${pageContext.request.contextPath}/room?id=${r.id}" class="stay-card">
                        <img src="<c:out value='${r.imageUrl}'/>" alt="<c:out value='${r.title}'/>" class="stay-card-img" loading="lazy">
                        <div class="stay-card-grad"></div>

                        <div class="stay-price-pill tabular-nums">
                            <c:out value="${r.formattedPrice}"/>
                        </div>

                        <button type="button" class="stay-heart-btn" data-room-id="${r.id}" aria-label="Lưu yêu thích">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9">
                                <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                            </svg>
                        </button>

                        <div class="stay-card-info">
                            <h3 class="stay-card-title"><c:out value="${r.title}"/></h3>
                            <div class="stay-card-loc">
                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                    <circle cx="12" cy="10" r="3"></circle>
                                </svg>
                                <span><c:out value="${r.districtName}"/> · <fmt:formatNumber value="${r.area}" maxFractionDigits="0"/> m²</span>
                            </div>
                            <div class="stay-card-stars">
                                <svg width="12" height="12" viewBox="0 0 24 24"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>
                                <svg width="12" height="12" viewBox="0 0 24 24"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>
                                <svg width="12" height="12" viewBox="0 0 24 24"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>
                                <svg width="12" height="12" viewBox="0 0 24 24"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>
                                <svg width="12" height="12" viewBox="0 0 24 24"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>
                                <span style="margin-left:4px;">4,8</span>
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
                            <c:if test="${not empty sort}"><c:param name="sort" value="${sort}"/></c:if>
                        </c:url>
                        <a href="${pageUrl}#stays" class="page-num tabular-nums ${p == currentPage ? 'active' : ''}">${p}</a>
                    </c:forEach>
                </nav>
            </c:if>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="fragments/footer.jsp" %>
