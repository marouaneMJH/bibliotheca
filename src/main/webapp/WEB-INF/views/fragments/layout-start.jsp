<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <!DOCTYPE html>
            <html lang="en" data-theme="light">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>
                    <c:out value="${pageTitle}" default="Bibliotheca" /> - Personal Library
                </title>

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
                    <c:if test="${not empty sessionScope.successMessage}">
                        <div class="alert alert-success" role="alert">
                            <span class="alert-icon">✓</span>
                            <span class="alert-message">
                                <c:out value="${sessionScope.successMessage}" />
                            </span>
                            <button type="button" class="alert-close" onclick="this.parentElement.remove()">×</button>
                        </div>
                        <c:remove var="successMessage" scope="session" />
                    </c:if>

                    <c:if test="${not empty sessionScope.errorMessage}">
                        <div class="alert alert-error" role="alert">
                            <span class="alert-icon">⚠</span>
                            <span class="alert-message">
                                <c:out value="${sessionScope.errorMessage}" />
                            </span>
                            <button type="button" class="alert-close" onclick="this.parentElement.remove()">×</button>
                        </div>
                        <c:remove var="errorMessage" scope="session" />
                    </c:if>

                    <!-- Main content -->
                    <main class="main-content">