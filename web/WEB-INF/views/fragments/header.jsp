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
    <link rel="stylesheet" href="https://cdn-uicons.flaticon.com/2.6.0/uicons-bold-rounded/css/uicons-bold-rounded.css">
    <link rel="stylesheet" href="https://cdn-uicons.flaticon.com/2.6.0/uicons-solid-rounded/css/uicons-solid-rounded.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=49">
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
                <button type="button" id="savedMenuBtn" class="header-action-link"
                        data-logged-in="${not empty sessionScope.currentUser}"
                        data-user-id="${not empty sessionScope.currentUser ? sessionScope.currentUser.id : ''}"
                        data-login-url="${pageContext.request.contextPath}/login">
                    <i class="fi fi-br-heart" aria-hidden="true"></i>
                    <span>Tin đã lưu</span>
                    <span id="savedCountBadge" class="saved-badge" style="display:none;">0</span>
                </button>
                <div id="savedMenu" class="popover-menu" style="width:300px;">
                    <div class="popover-head">
                        <strong>Phòng trọ đã lưu</strong>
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
                            <a href="${pageContext.request.contextPath}/user/profile" class="popover-link">Thông tin tài khoản</a>
                            <a href="${pageContext.request.contextPath}/user/my-rooms" class="popover-link">Quản lý tin</a>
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
                <i class="fi fi-br-edit" aria-hidden="true"></i>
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
