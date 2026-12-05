<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${not empty pageTitle ? pageTitle : 'TroTot — Tìm kiếm Nhà trọ Đà Nẵng'}" /></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<header class="site-header">
    <div class="container header-inner">
        <a href="${pageContext.request.contextPath}/home" class="brand" aria-label="TroTot Trang chủ">
            <span class="brand-mark" aria-hidden="true">
                <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M3 10.5L12 3l9 7.5"></path>
                    <path d="M5 9.5V20a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V9.5"></path>
                    <path d="M9 21V13h6v8"></path>
                </svg>
            </span>
            <span>TroTot</span>
        </a>

        <nav class="nav-links" aria-label="Điều hướng chính">
            <a href="${pageContext.request.contextPath}/home" class="nav-link ${activeNav == 'home' ? 'active' : ''}">Tìm phòng trọ</a>
            <c:if test="${not empty sessionScope.currentUser}">
                <a href="${pageContext.request.contextPath}/user/my-rooms" class="nav-link ${activeNav == 'my-rooms' ? 'active' : ''}">Tin của tôi</a>
            </c:if>
            <c:if test="${not empty sessionScope.currentUser and sessionScope.currentUser.admin}">
                <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-link ${activeNav == 'admin' ? 'active' : ''}">Quản trị hệ thống</a>
            </c:if>
        </nav>

        <div class="header-actions">
            <c:choose>
                <c:when test="${not empty sessionScope.currentUser}">
                    <a href="${pageContext.request.contextPath}/user/room/create" class="btn btn-primary btn-sm">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <line x1="12" y1="5" x2="12" y2="19"></line>
                            <line x1="5" y1="12" x2="19" y2="12"></line>
                        </svg>
                        Đăng tin
                    </a>
                    <div class="user-chip">
                        <span><c:out value="${sessionScope.currentUser.fullName}" /></span>
                        <span class="role-tag ${sessionScope.currentUser.admin ? 'admin' : 'user'}">
                            <c:out value="${sessionScope.currentUser.role}" />
                        </span>
                    </div>
                    <form action="${pageContext.request.contextPath}/logout" method="post" class="inline-form">
                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                        <button type="submit" class="btn btn-ghost btn-sm">Đăng xuất</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <span class="role-tag guest">GUEST</span>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-outline btn-sm">Đăng nhập</a>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-sm">Đăng ký</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</header>
<main>
