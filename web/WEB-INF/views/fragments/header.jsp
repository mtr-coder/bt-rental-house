<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${not empty pageTitle ? pageTitle : 'TroTot — Kênh thông tin phòng trọ Đà Nẵng'}" /></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=10">
</head>
<body>
<header class="top-header">
    <div class="container top-header-inner">
        <a href="${pageContext.request.contextPath}/home" class="brand-link" title="TroTot — Kênh thông tin phòng trọ Đà Nẵng">
            <%@ include file="brand-logo.jspf" %>
            <span class="brand-sub">Kênh thông tin phòng trọ Đà Nẵng</span>
        </a>

        <div class="header-right">
            <div class="dropdown-wrap">
                <button type="button" id="savedMenuBtn" class="header-action-link">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                    </svg>
                    <span>Tin đã lưu</span>
                    <span id="savedCountBadge" class="saved-badge" style="display:none;">0</span>
                </button>
                <div id="savedMenu" class="popover-menu" style="width:300px;">
                    <div class="popover-head">
                        <strong>Phòng trọ đã lưu</strong>
                        <span>Danh sách bạn đã đánh dấu</span>
                    </div>
                    <div id="savedMenuList"></div>
                </div>
            </div>

            <c:choose>
                <c:when test="${not empty sessionScope.currentUser}">
                    <div class="dropdown-wrap">
                        <button type="button" id="accountMenuBtn" class="account-btn">
                            <c:choose>
                                <c:when test="${not empty sessionScope.currentUser.avatarUrl}">
                                    <img src="<c:out value='${sessionScope.currentUser.avatarUrl}'/>" alt="<c:out value='${sessionScope.currentUser.fullName}'/>" class="user-avatar-sm user-avatar-sm-img">
                                </c:when>
                                <c:otherwise>
                                    <span class="user-avatar-sm"><c:out value="${sessionScope.currentUser.fullName.substring(0, 1).toUpperCase()}"/></span>
                                </c:otherwise>
                            </c:choose>
                            <span><c:out value="${sessionScope.currentUser.fullName}"/></span>
                        </button>
                        <div id="accountMenu" class="popover-menu">
                            <div class="popover-head">
                                <strong><c:out value="${sessionScope.currentUser.fullName}"/></strong>
                                <span><c:out value="${sessionScope.currentUser.email}"/></span>
                            </div>
                            <a href="${pageContext.request.contextPath}/user/my-rooms" class="popover-link">Quản lý tin &amp; lịch hẹn</a>
                            <a href="${pageContext.request.contextPath}/user/room/create" class="popover-link">Đăng tin mới</a>
                            <c:if test="${sessionScope.currentUser.admin}">
                                <a href="${pageContext.request.contextPath}/admin/dashboard" class="popover-link">Quản trị hệ thống</a>
                            </c:if>
                            <form action="${pageContext.request.contextPath}/logout" method="post" style="margin:4px 0 0; border-top:1px solid var(--border); padding-top:4px;">
                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                <button type="submit" class="popover-link danger">Đăng xuất</button>
                            </form>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login" class="header-action-link">Đăng nhập</a>
                    <a href="${pageContext.request.contextPath}/register" class="header-action-link">Đăng ký</a>
                </c:otherwise>
            </c:choose>

            <a href="${pageContext.request.contextPath}/user/room/create" class="btn-post-free">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                    <path d="M12 20h9"></path>
                    <path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"></path>
                </svg>
                <span>Đăng tin miễn phí</span>
            </a>
        </div>
    </div>

    <nav class="cat-nav" aria-label="Danh mục cho thuê">
        <div class="container cat-nav-inner">
            <a href="${pageContext.request.contextPath}/home" class="cat-link ${activeNav == 'home' and empty roomType ? 'active' : ''}">Trang chủ</a>
            <a href="${pageContext.request.contextPath}/home?roomType=PHONG_TRO" class="cat-link ${roomType == 'PHONG_TRO' ? 'active' : ''}">Cho thuê phòng trọ</a>
            <a href="${pageContext.request.contextPath}/home?roomType=CAN_HO_MINI" class="cat-link ${roomType == 'CAN_HO_MINI' ? 'active' : ''}">Căn hộ mini</a>
            <a href="${pageContext.request.contextPath}/home?roomType=NGUYEN_CAN" class="cat-link ${roomType == 'NGUYEN_CAN' ? 'active' : ''}">Nhà nguyên căn</a>
            <a href="${pageContext.request.contextPath}/home?roomType=O_GHEP" class="cat-link ${roomType == 'O_GHEP' ? 'active' : ''}">Tìm người ở ghép</a>
            <c:if test="${not empty sessionScope.currentUser}">
                <a href="${pageContext.request.contextPath}/user/my-rooms" class="cat-link ${activeNav == 'my-rooms' ? 'active' : ''}">Quản lý tin</a>
            </c:if>
            <c:if test="${not empty sessionScope.currentUser and sessionScope.currentUser.admin}">
                <a href="${pageContext.request.contextPath}/admin/dashboard" class="cat-link ${activeNav == 'admin' ? 'active' : ''}">Quản trị</a>
            </c:if>
        </div>
    </nav>
</header>
<main>
