<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <header class="header">
            <div class="header-container">
                <!-- Logo -->
                <a href="${pageContext.request.contextPath}/" class="logo">
                    <span class="logo-icon">📚</span>
                    <span class="logo-text">Bibliotheca</span>
                </a>

                <!-- Search -->
                <form class="search-form" action="${pageContext.request.contextPath}/books/search" method="get">
                    <div class="search-input-wrapper">
                        <input type="search" name="q" class="search-input" placeholder="Search books, authors..."
                            value="<c:out value='${param.q}'/>">
                        <button type="submit" class="search-button">
                            <span class="search-icon">🔍</span>
                        </button>
                    </div>
                </form>

                <!-- Navigation -->
                <nav class="main-nav">
                    <a href="${pageContext.request.contextPath}/books" class="nav-link">
                        <span class="nav-icon">📖</span>
                        <span class="nav-text">Books</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/authors" class="nav-link">
                        <span class="nav-icon">✍️</span>
                        <span class="nav-text">Authors</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/categories" class="nav-link">
                        <span class="nav-icon">📂</span>
                        <span class="nav-text">Categories</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/inventory" class="nav-link">
                        <span class="nav-icon">📦</span>
                        <span class="nav-text">Inventory</span>
                    </a>
                </nav>

                <!-- Actions -->
                <div class="header-actions">
                    <a href="${pageContext.request.contextPath}/book/new" class="btn btn-primary btn-sm">
                        <span>+ Add Book</span>
                    </a>
                    <button type="button" class="theme-toggle" id="themeToggle" title="Toggle dark mode">
                        <span class="theme-icon-light">☀️</span>
                        <span class="theme-icon-dark">🌙</span>
                    </button>
                </div>
            </div>
        </header>