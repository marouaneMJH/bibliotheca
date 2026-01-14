<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <header class="header">
            <div class="header-container">
                <!-- Logo -->
                <a href="${pageContext.request.contextPath}/" class="logo">
                    <svg class="logo-icon" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                    </svg>
                    <span class="logo-text">Bibliotheca</span>
                </a>

                <!-- Search -->
                <form class="search-form" action="${pageContext.request.contextPath}/books/search" method="get">
                    <div class="search-input-wrapper">
                        <svg class="search-icon" width="16" height="16" viewBox="0 0 24 24" fill="none"
                            stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="11" cy="11" r="8" />
                            <path d="m21 21-4.35-4.35" />
                        </svg>
                        <input type="search" name="q" class="search-input" placeholder="Search books, authors..."
                            value="<c:out value='${param.q}'/>">
                    </div>
                </form>

                <!-- Navigation -->
                <nav class="main-nav">
                    <a href="${pageContext.request.contextPath}/books"
                        class="nav-link ${pageContext.request.requestURI.contains('/books') ? 'active' : ''}">
                        <svg class="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none"
                            stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                        </svg>
                        <span class="nav-text">Books</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/authors"
                        class="nav-link ${pageContext.request.requestURI.contains('/authors') ? 'active' : ''}">
                        <svg class="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none"
                            stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                            <circle cx="9" cy="7" r="4" />
                            <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
                            <path d="M16 3.13a4 4 0 0 1 0 7.75" />
                        </svg>
                        <span class="nav-text">Authors</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/categories"
                        class="nav-link ${pageContext.request.requestURI.contains('/categories') ? 'active' : ''}">
                        <svg class="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none"
                            stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z" />
                        </svg>
                        <span class="nav-text">Categories</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/inventory"
                        class="nav-link ${pageContext.request.requestURI.contains('/inventory') ? 'active' : ''}">
                        <svg class="nav-icon" width="18" height="18" viewBox="0 0 24 24" fill="none"
                            stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="m7.5 4.27 9 5.15" />
                            <path
                                d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z" />
                            <path d="m3.3 7 8.7 5 8.7-5" />
                            <path d="M12 22V12" />
                        </svg>
                        <span class="nav-text">Inventory</span>
                    </a>
                </nav>

                <!-- Actions -->
                <div class="header-actions">
                    <a href="${pageContext.request.contextPath}/book/new" class="btn btn-primary btn-sm">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                            stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M12 5v14" />
                            <path d="M5 12h14" />
                        </svg>
                        <span>Add Book</span>
                    </a>
                </div>
            </div>
        </header>