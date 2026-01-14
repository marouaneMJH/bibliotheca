<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <c:set var="pageTitle" value="Books" scope="request" />
        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp" />

        <div class="page-header">
            <div class="page-header-content">
                <h1 class="page-title">
                    <c:out value="${viewTitle}" default="Library" />
                </h1>
                <p class="page-subtitle">
                    <c:out value="${totalCount}" /> books in your collection
                </p>
            </div>
            <div class="page-actions">
                <a href="${pageContext.request.contextPath}/book/new" class="btn btn-primary">
                    + Add Book
                </a>
            </div>
        </div>

        <!-- Filters -->
        <div class="filter-bar">
            <form method="get" action="${pageContext.request.contextPath}/books" class="filter-form">
                <div class="filter-group">
                    <label for="filterTitle" class="filter-label">Search</label>
                    <input type="text" id="filterTitle" name="title" class="filter-input"
                        placeholder="Filter by title..." value="<c:out value='${filterTitle}'/>">
                </div>

                <div class="filter-group">
                    <label for="filterLanguage" class="filter-label">Language</label>
                    <select id="filterLanguage" name="language" class="filter-select">
                        <option value="">All Languages</option>
                        <option value="en" ${filterLanguage=='en' ? 'selected' : '' }>English</option>
                        <option value="fr" ${filterLanguage=='fr' ? 'selected' : '' }>French</option>
                        <option value="es" ${filterLanguage=='es' ? 'selected' : '' }>Spanish</option>
                        <option value="de" ${filterLanguage=='de' ? 'selected' : '' }>German</option>
                        <option value="ar" ${filterLanguage=='ar' ? 'selected' : '' }>Arabic</option>
                    </select>
                </div>

                <div class="filter-group">
                    <label for="filterSort" class="filter-label">Sort By</label>
                    <select id="filterSort" name="sortBy" class="filter-select">
                        <option value="createdAt" ${filterSortBy=='createdAt' ? 'selected' : '' }>Date Added</option>
                        <option value="title" ${filterSortBy=='title' ? 'selected' : '' }>Title</option>
                        <option value="publicationYear" ${filterSortBy=='publicationYear' ? 'selected' : '' }>Year
                        </option>
                    </select>
                </div>

                <div class="filter-actions">
                    <button type="submit" class="btn btn-secondary">Apply Filters</button>
                    <a href="${pageContext.request.contextPath}/books" class="btn btn-ghost">Clear</a>
                </div>
            </form>
        </div>

        <!-- Book Grid -->
        <c:choose>
            <c:when test="${empty books}">
                <div class="empty-state">
                    <div class="empty-state-icon"><svg width="48" height="48" viewBox="0 0 24 24" fill="none"
                            stroke="var(--navy)" stroke-width="1.5">
                            <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                        </svg></div>
                    <h2 class="empty-state-title">No books found</h2>
                    <p class="empty-state-text">
                        <c:choose>
                            <c:when test="${not empty filterTitle}">
                                No books match your search criteria. Try adjusting your filters.
                            </c:when>
                            <c:otherwise>
                                Your library is empty. Start by adding your first book!
                            </c:otherwise>
                        </c:choose>
                    </p>
                    <a href="${pageContext.request.contextPath}/book/new" class="btn btn-primary">
                        Add Your First Book
                    </a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="book-grid">
                    <c:forEach var="book" items="${books}">
                        <article class="book-card">
                            <a href="${pageContext.request.contextPath}/book/${book.id}" class="book-card-link">
                                <div class="book-cover">
                                    <c:choose>
                                        <c:when test="${not empty book.coverImagePath}">
                                            <img src="${pageContext.request.contextPath}/read/${book.id}/cover"
                                                alt="<c:out value='${book.title}'/>" class="book-cover-image"
                                                loading="lazy">
                                        </c:when>
                                        <c:otherwise>
                                            <div class="book-cover-placeholder">
                                                <span class="book-cover-icon"><svg width="32" height="32"
                                                        viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                                        stroke-width="1.5">
                                                        <path
                                                            d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                                                    </svg></span>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>

                                    <!-- Badges -->
                                    <div class="book-badges">
                                        <c:if test="${book.favorite}">
                                            <span class="badge badge-favorite" title="Favorite"><svg width="12"
                                                    height="12" viewBox="0 0 24 24" fill="#ef4444" stroke="#ef4444"
                                                    stroke-width="2">
                                                    <path
                                                        d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
                                                </svg></span>
                                        </c:if>
                                        <c:if test="${book.format != null}">
                                            <span class="badge badge-format">${book.format}</span>
                                        </c:if>
                                        <c:if test="${book.physical && book.outOfStock}">
                                            <span class="badge badge-warning">Out of Stock</span>
                                        </c:if>
                                    </div>
                                </div>

                                <div class="book-info">
                                    <h3 class="book-title">
                                        <c:out value="${book.title}" />
                                    </h3>
                                    <p class="book-authors">
                                        <c:out value="${book.authorsDisplay}" />
                                    </p>
                                    <div class="book-meta">
                                        <c:if test="${book.publicationYear != null}">
                                            <span class="book-year">${book.publicationYear}</span>
                                        </c:if>
                                        <c:if test="${book.language != null}">
                                            <span class="book-language">${book.language}</span>
                                        </c:if>
                                    </div>

                                    <!-- Reading progress -->
                                    <c:if test="${book.currentPage > 0 && book.pageCount > 0}">
                                        <div class="reading-progress">
                                            <div class="progress-bar">
                                                <div class="progress-fill" style="width: ${book.readingProgress}%">
                                                </div>
                                            </div>
                                            <span class="progress-text">${book.currentPage} / ${book.pageCount}</span>
                                        </div>
                                    </c:if>
                                </div>
                            </a>

                            <!-- Quick actions -->
                            <div class="book-actions">
                                <c:if test="${book.hasDigitalCopy()}">
                                    <a href="${pageContext.request.contextPath}/read/${book.id}"
                                        class="btn btn-sm btn-primary" title="Read">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2">
                                            <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                                        </svg>
                                        Read
                                    </a>
                                </c:if>
                                <form action="${pageContext.request.contextPath}/book/${book.id}/favorite" method="post"
                                    class="inline-form">
                                    <button type="submit"
                                        class="btn btn-sm btn-ghost favorite-btn ${book.favorite ? 'is-favorite' : ''}"
                                        title="${book.favorite ? 'Remove from favorites' : 'Add to favorites'}">
                                        <svg width="16" height="16" viewBox="0 0 24 24"
                                            fill="${book.favorite ? '#ef4444' : 'none'}"
                                            stroke="${book.favorite ? '#ef4444' : 'currentColor'}" stroke-width="2">
                                            <path
                                                d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
                                        </svg>
                                    </button>
                                </form>
                            </div>
                        </article>
                    </c:forEach>
                </div>

                <!-- Pagination -->
                <jsp:include page="/WEB-INF/views/fragments/pagination.jsp" />
            </c:otherwise>
        </c:choose>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />