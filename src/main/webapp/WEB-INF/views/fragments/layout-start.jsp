<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <meta name="theme-color" content="#0a0a0b">
                <title>
                    <c:out value="${pageTitle}" default="Bibliotheca" /> - Personal Library
                </title>

                <!-- Preconnect for fonts -->
                <link rel="preconnect" href="https://fonts.googleapis.com">
                <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
                <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap"
                    rel="stylesheet">

                <!-- CSS -->
                <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/main.css">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/components.css">
                <c:if test="${not empty additionalCss}">
                    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/${additionalCss}.css">
                </c:if>

                <!-- Favicon -->
                <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/static/images/favicon.png">
            </head>

            <body>
                <div class="app-container">
                    <!-- Include header -->
                    <jsp:include page="/WEB-INF/views/fragments/header.jsp" />

                    <!-- Flash messages -->
                    <div class="container">
                        <c:if test="${not empty sessionScope.successMessage}">
                            <div class="alert alert-success" role="alert">
                                <svg class="alert-icon" width="16" height="16" viewBox="0 0 24 24" fill="none"
                                    stroke="currentColor" stroke-width="2">
                                    <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
                                    <polyline points="22 4 12 14.01 9 11.01" />
                                </svg>
                                <span class="alert-message">
                                    <c:out value="${sessionScope.successMessage}" />
                                </span>
                                <button type="button" class="alert-close"
                                    onclick="this.parentElement.remove()">&times;</button>
                            </div>
                            <c:remove var="successMessage" scope="session" />
                        </c:if>

                        <c:if test="${not empty sessionScope.errorMessage}">
                            <div class="alert alert-error" role="alert">
                                <svg class="alert-icon" width="16" height="16" viewBox="0 0 24 24" fill="none"
                                    stroke="currentColor" stroke-width="2">
                                    <circle cx="12" cy="12" r="10" />
                                    <line x1="12" y1="8" x2="12" y2="12" />
                                    <line x1="12" y1="16" x2="12.01" y2="16" />
                                </svg>
                                <span class="alert-message">
                                    <c:out value="${sessionScope.errorMessage}" />
                                </span>
                                <button type="button" class="alert-close"
                                    onclick="this.parentElement.remove()">&times;</button>
                            </div>
                            <c:remove var="errorMessage" scope="session" />
                        </c:if>
                    </div>

                    <!-- Main content -->
                    <main class="main-content container">