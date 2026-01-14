<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>${pageTitle} - Bibliotheca</title>
                <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/main.css">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/components.css">
            </head>

            <body>
                <%@ include file="/WEB-INF/views/fragments/header.jsp" %>

                    <main class="container">
                        <div class="page-header">
                            <h1>Dashboard</h1>
                            <p class="text-muted">Your library at a glance</p>
                        </div>

                        <!-- Stats Cards -->
                        <div class="stats-grid">
                            <div class="stat-card">
                                <div class="stat-icon">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
                                        <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${totalBooks}</span>
                                    <span class="stat-label">Total Books</span>
                                </div>
                                <a href="${pageContext.request.contextPath}/books" class="stat-link">View all →</a>
                            </div>

                            <div class="stat-card">
                                <div class="stat-icon">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                        <circle cx="12" cy="7" r="4"></circle>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${totalAuthors}</span>
                                    <span class="stat-label">Authors</span>
                                </div>
                                <a href="${pageContext.request.contextPath}/authors" class="stat-link">View all →</a>
                            </div>

                            <div class="stat-card">
                                <div class="stat-icon">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <path
                                            d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z">
                                        </path>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${totalCategories}</span>
                                    <span class="stat-label">Categories</span>
                                </div>
                                <a href="${pageContext.request.contextPath}/categories" class="stat-link">View all →</a>
                            </div>

                            <div class="stat-card">
                                <div class="stat-icon">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <path
                                            d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z">
                                        </path>
                                        <line x1="7" y1="7" x2="7.01" y2="7"></line>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${totalLabels}</span>
                                    <span class="stat-label">Labels</span>
                                </div>
                                <a href="${pageContext.request.contextPath}/labels" class="stat-link">View all →</a>
                            </div>
                        </div>

                        <!-- Reading Progress Section -->
                        <div class="dashboard-section">
                            <h2>Reading Progress</h2>
                            <div class="progress-stats">
                                <div class="progress-stat">
                                    <span class="progress-stat-value">${inProgressBooks}</span>
                                    <span class="progress-stat-label">In Progress</span>
                                </div>
                                <div class="progress-stat">
                                    <span class="progress-stat-value">${completedBooks}</span>
                                    <span class="progress-stat-label">Completed</span>
                                </div>
                                <div class="progress-stat">
                                    <span class="progress-stat-value">${physicalBooks}</span>
                                    <span class="progress-stat-label">Physical Books</span>
                                </div>
                            </div>
                        </div>

                        <!-- Currently Reading -->
                        <c:if test="${not empty currentlyReading}">
                            <div class="dashboard-section">
                                <div class="section-header">
                                    <h2>Currently Reading</h2>
                                    <a href="${pageContext.request.contextPath}/books?status=in-progress"
                                        class="btn btn-sm btn-outline">View all</a>
                                </div>
                                <div class="book-grid book-grid-sm">
                                    <c:forEach var="book" items="${currentlyReading}">
                                        <div class="book-card">
                                            <a href="${pageContext.request.contextPath}/book/${book.id}"
                                                class="book-card-cover">
                                                <c:choose>
                                                    <c:when test="${not empty book.coverPath}">
                                                        <img src="${pageContext.request.contextPath}/covers/${book.id}"
                                                            alt="${book.title}">
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="book-card-placeholder">
                                                            <span>${book.title.substring(0, 1)}</span>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </a>
                                            <div class="book-card-content">
                                                <h3 class="book-card-title">
                                                    <a
                                                        href="${pageContext.request.contextPath}/book/${book.id}">${book.title}</a>
                                                </h3>
                                                <c:if test="${book.pageCount != null && book.pageCount > 0}">
                                                    <div class="reading-progress">
                                                        <div class="progress progress-sm">
                                                            <div class="progress-bar"
                                                                style="width: ${(book.currentPage / book.pageCount) * 100}%">
                                                            </div>
                                                        </div>
                                                        <span class="progress-text">${book.currentPage} /
                                                            ${book.pageCount} pages</span>
                                                    </div>
                                                </c:if>
                                                <a href="${pageContext.request.contextPath}/read/${book.id}"
                                                    class="btn btn-sm btn-primary mt-2">
                                                    Continue Reading
                                                </a>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>

                        <!-- Recent Books -->
                        <c:if test="${not empty recentBooks}">
                            <div class="dashboard-section">
                                <div class="section-header">
                                    <h2>Recently Added</h2>
                                    <a href="${pageContext.request.contextPath}/books?sort=createdAt&order=desc"
                                        class="btn btn-sm btn-outline">View all</a>
                                </div>
                                <div class="book-grid">
                                    <c:forEach var="book" items="${recentBooks}">
                                        <div class="book-card">
                                            <a href="${pageContext.request.contextPath}/book/${book.id}"
                                                class="book-card-cover">
                                                <c:choose>
                                                    <c:when test="${not empty book.coverPath}">
                                                        <img src="${pageContext.request.contextPath}/covers/${book.id}"
                                                            alt="${book.title}">
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="book-card-placeholder">
                                                            <span>${book.title.substring(0, 1)}</span>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                                <c:if test="${book.favorite}">
                                                    <span class="book-card-badge badge badge-warning">★</span>
                                                </c:if>
                                            </a>
                                            <div class="book-card-content">
                                                <h3 class="book-card-title">
                                                    <a
                                                        href="${pageContext.request.contextPath}/book/${book.id}">${book.title}</a>
                                                </h3>
                                                <c:if test="${not empty book.authors}">
                                                    <p class="book-card-author">
                                                        <c:forEach var="author" items="${book.authors}"
                                                            varStatus="status">
                                                            ${author.name}<c:if test="${!status.last}">, </c:if>
                                                        </c:forEach>
                                                    </p>
                                                </c:if>
                                                <div class="book-card-meta">
                                                    <span
                                                        class="badge badge-${book.fileType == 'PDF' ? 'danger' : 'primary'}">${book.fileType}</span>
                                                    <c:if test="${book.hasPhysicalCopy}">
                                                        <span class="badge badge-success">Physical</span>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>

                        <!-- Favorites -->
                        <c:if test="${not empty favorites}">
                            <div class="dashboard-section">
                                <div class="section-header">
                                    <h2>Favorites</h2>
                                    <a href="${pageContext.request.contextPath}/books?favorite=true"
                                        class="btn btn-sm btn-outline">View all</a>
                                </div>
                                <div class="book-list">
                                    <c:forEach var="book" items="${favorites}">
                                        <div class="book-list-item">
                                            <div class="book-list-cover">
                                                <c:choose>
                                                    <c:when test="${not empty book.coverPath}">
                                                        <img src="${pageContext.request.contextPath}/covers/${book.id}"
                                                            alt="${book.title}">
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="book-card-placeholder">
                                                            <span>${book.title.substring(0, 1)}</span>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                            <div class="book-list-content">
                                                <h3 class="book-list-title">
                                                    <a
                                                        href="${pageContext.request.contextPath}/book/${book.id}">${book.title}</a>
                                                </h3>
                                                <c:if test="${not empty book.authors}">
                                                    <p class="book-list-author">
                                                        <c:forEach var="author" items="${book.authors}"
                                                            varStatus="status">
                                                            ${author.name}<c:if test="${!status.last}">, </c:if>
                                                        </c:forEach>
                                                    </p>
                                                </c:if>
                                            </div>
                                            <div class="book-list-actions">
                                                <a href="${pageContext.request.contextPath}/read/${book.id}"
                                                    class="btn btn-sm btn-primary">Read</a>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>

                        <!-- Quick Actions -->
                        <div class="dashboard-section">
                            <h2>Quick Actions</h2>
                            <div class="quick-actions">
                                <a href="${pageContext.request.contextPath}/book/new" class="quick-action-card">
                                    <div class="quick-action-icon">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                                            stroke-linecap="round" stroke-linejoin="round">
                                            <line x1="12" y1="5" x2="12" y2="19"></line>
                                            <line x1="5" y1="12" x2="19" y2="12"></line>
                                        </svg>
                                    </div>
                                    <span>Add Book</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/author/new" class="quick-action-card">
                                    <div class="quick-action-icon">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                                            stroke-linecap="round" stroke-linejoin="round">
                                            <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                                            <circle cx="8.5" cy="7" r="4"></circle>
                                            <line x1="20" y1="8" x2="20" y2="14"></line>
                                            <line x1="23" y1="11" x2="17" y2="11"></line>
                                        </svg>
                                    </div>
                                    <span>Add Author</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/category/new" class="quick-action-card">
                                    <div class="quick-action-icon">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                                            stroke-linecap="round" stroke-linejoin="round">
                                            <path
                                                d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z">
                                            </path>
                                            <line x1="12" y1="11" x2="12" y2="17"></line>
                                            <line x1="9" y1="14" x2="15" y2="14"></line>
                                        </svg>
                                    </div>
                                    <span>Add Category</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/inventory" class="quick-action-card">
                                    <div class="quick-action-icon">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                                            stroke-linecap="round" stroke-linejoin="round">
                                            <path
                                                d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z">
                                            </path>
                                            <polyline points="3.27 6.96 12 12.01 20.73 6.96"></polyline>
                                            <line x1="12" y1="22.08" x2="12" y2="12"></line>
                                        </svg>
                                    </div>
                                    <span>Inventory</span>
                                </a>
                            </div>
                        </div>
                    </main>

                    <%@ include file="/WEB-INF/views/fragments/footer.jsp" %>
                        <script src="${pageContext.request.contextPath}/static/js/main.js"></script>
            </body>

            </html>