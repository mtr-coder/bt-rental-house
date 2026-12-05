<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${not empty pageTitle ? pageTitle : 'TroTot — Không gian sống tại Đà Nẵng'}" /></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&family=Playfair+Display:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=2">
</head>
<body class="${not empty bodyClass ? bodyClass : ''}">
<header id="siteNav" class="site-nav ${bodyClass == 'page-home' ? '' : 'solid'}">
    <div class="nav-left">
        <a href="${pageContext.request.contextPath}/home" class="nav-logo">TroTot</a>
        <span class="nav-divider" aria-hidden="true"></span>
        <span class="nav-city">Đà Nẵng</span>
    </div>

    <nav class="nav-center" aria-label="Điều hướng chính">
        <a href="${pageContext.request.contextPath}/home#stays" class="nav-item ${activeNav == 'home' ? 'active' : ''}">Khám phá phòng</a>
        <c:if test="${not empty sessionScope.currentUser}">
            <a href="${pageContext.request.contextPath}/user/my-rooms" class="nav-item ${activeNav == 'my-rooms' ? 'active' : ''}">Phòng &amp; Lịch hẹn</a>
        </c:if>
        <c:if test="${not empty sessionScope.currentUser and sessionScope.currentUser.admin}">
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-item ${activeNav == 'admin' ? 'active' : ''}">Quản trị</a>
        </c:if>
    </nav>

    <div class="nav-right">
        <c:choose>
            <c:when test="${not empty sessionScope.currentUser}">
                <a href="${pageContext.request.contextPath}/user/room/create" class="nav-host-link">Đăng tin cho thuê</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/register" class="nav-host-link">Trở thành chủ trọ</a>
            </c:otherwise>
        </c:choose>

        <div class="nav-account-wrap">
            <button type="button" id="accountPillBtn" class="nav-pill-btn" aria-label="Tài khoản">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
                    <line x1="4" y1="7" x2="20" y2="7"></line>
                    <line x1="4" y1="12" x2="20" y2="12"></line>
                    <line x1="4" y1="17" x2="20" y2="17"></line>
                </svg>
                <span class="nav-user-dot" aria-hidden="true">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="currentColor">
                        <circle cx="12" cy="8" r="4"></circle>
                        <path d="M4 20c0-4 3.6-7 8-7s8 3 8 7"></path>
                    </svg>
                </span>
            </button>

            <div id="accountMenu" class="account-menu">
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <div class="account-menu-head">
                            <div class="account-menu-name"><c:out value="${sessionScope.currentUser.fullName}"/></div>
                            <div class="account-menu-sub"><c:out value="${sessionScope.currentUser.email}"/></div>
                        </div>
                        <a href="${pageContext.request.contextPath}/user/room/create" class="account-menu-link">Đăng tin mới</a>
                        <a href="${pageContext.request.contextPath}/user/my-rooms" class="account-menu-link">Phòng &amp; Lịch hẹn của tôi</a>
                        <c:if test="${sessionScope.currentUser.admin}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="account-menu-link">Bảng điều khiển quản trị</a>
                        </c:if>
                        <form action="${pageContext.request.contextPath}/logout" method="post" style="margin:4px 0 0; border-top:1px solid var(--hairline); padding-top:4px;">
                            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                            <button type="submit" class="account-menu-link danger">Đăng xuất</button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="account-menu-link" style="font-weight:600;">Đăng nhập</a>
                        <a href="${pageContext.request.contextPath}/register" class="account-menu-link">Đăng ký thành viên</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</header>
<main>
