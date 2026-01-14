<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <c:set var="pageTitle" value="${book.title}" scope="request" />
            <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp" />

            <div class="book-detail">
                <!-- Breadcrumb -->
                <nav class="breadcrumb">
                    <a href="${pageContext.request.contextPath}/">Home</a>
                    <span class="breadcrumb-separator">›</span>
                    <a href="${pageContext.request.contextPath}/books">Books</a>
                    <span class="breadcrumb-separator">›</span>
                    <span class="breadcrumb-current">
                        <c:out value="${book.title}" />
                    </span>
                </nav>

                <div class="book-detail-grid">
                    <!-- Cover Section -->
                    <aside class="book-cover-section">
                        <div class="book-cover-large">
                            <c:choose>
                                <c:when test="${not empty book.coverImagePath}">
                                    <img src="${pageContext.request.contextPath}/read/${book.id}/cover"
                                        alt="<c:out value='${book.title}'/>" class="book-cover-image">
                                </c:when>
                                <c:otherwise>
                                    <div class="book-cover-placeholder-large">
                                        <span class="book-cover-icon"><svg width="64" height="64" viewBox="0 0 24 24"
                                                fill="none" stroke="currentColor" stroke-width="1.5">
                                                <path
                                                    d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                                            </svg></span>
                                        <span class="book-cover-text">
                                            <c:out value="${book.title}" />
                                        </span>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- Action buttons -->
                        <div class="book-actions-vertical">
                            <c:if test="${book.hasDigitalCopy()}">
                                <a href="${pageContext.request.contextPath}/read/${book.id}"
                                    class="btn btn-primary btn-lg btn-block">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                                    </svg>
                                    Read Now
                                </a>
                            </c:if>

                            <form action="${pageContext.request.contextPath}/book/${book.id}/favorite" method="post">
                                <button type="submit"
                                    class="btn ${book.favorite ? 'btn-danger' : 'btn-secondary'} btn-block">
                                    <svg width="18" height="18" viewBox="0 0 24 24"
                                        fill="${book.favorite ? 'currentColor' : 'none'}" stroke="currentColor"
                                        stroke-width="2">
                                        <path
                                            d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z" />
                                    </svg>
                                    ${book.favorite ? 'Remove from Favorites' : 'Add to Favorites'}
                                </button>
                            </form>

                            <a href="${pageContext.request.contextPath}/book/${book.id}/edit"
                                class="btn btn-secondary btn-block">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2">
                                    <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
                                    <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
                                </svg>
                                Edit
                            </a>

                            <form action="${pageContext.request.contextPath}/book/${book.id}/delete" method="post"
                                onsubmit="return confirm('Are you sure you want to delete this book?');">
                                <button type="submit" class="btn btn-danger btn-outline btn-block">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <path d="M3 6h18" />
                                        <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6" />
                                        <path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
                                    </svg>
                                    Delete
                                </button>
                            </form>
                        </div>
                    </aside>

                    <!-- Book Info Section -->
                    <section class="book-info-section">
                        <header class="book-header">
                            <h1 class="book-title-large">
                                <c:out value="${book.title}" />
                            </h1>
                            <c:if test="${not empty book.subtitle}">
                                <h2 class="book-subtitle">
                                    <c:out value="${book.subtitle}" />
                                </h2>
                            </c:if>

                            <div class="book-authors-large">
                                by
                                <c:forEach var="author" items="${book.authors}" varStatus="status">
                                    <a href="${pageContext.request.contextPath}/author/${author.id}">
                                        <c:out value="${author.name}" />
                                    </a>
                                    <c:if test="${!status.last}">, </c:if>
                                </c:forEach>
                                <c:if test="${empty book.authors}">
                                    <span class="text-muted">Unknown Author</span>
                                </c:if>
                            </div>
                        </header>

                        <!-- Metadata -->
                        <div class="book-metadata">
                            <dl class="metadata-list">
                                <c:if test="${book.publicationYear != null}">
                                    <div class="metadata-item">
                                        <dt>Publication Year</dt>
                                        <dd>${book.publicationYear}</dd>
                                    </div>
                                </c:if>

                                <c:if test="${not empty book.publisher}">
                                    <div class="metadata-item">
                                        <dt>Publisher</dt>
                                        <dd>
                                            <c:out value="${book.publisher}" />
                                        </dd>
                                    </div>
                                </c:if>

                                <c:if test="${not empty book.isbn}">
                                    <div class="metadata-item">
                                        <dt>ISBN</dt>
                                        <dd>
                                            <c:out value="${book.isbn}" />
                                        </dd>
                                    </div>
                                </c:if>

                                <c:if test="${book.pageCount != null}">
                                    <div class="metadata-item">
                                        <dt>Pages</dt>
                                        <dd>${book.pageCount}</dd>
                                    </div>
                                </c:if>

                                <c:if test="${not empty book.language}">
                                    <div class="metadata-item">
                                        <dt>Language</dt>
                                        <dd>${book.language}</dd>
                                    </div>
                                </c:if>

                                <c:if test="${book.format != null}">
                                    <div class="metadata-item">
                                        <dt>Format</dt>
                                        <dd>
                                            <span class="badge badge-format">${book.format.displayName}</span>
                                            <span class="text-muted">(${book.formattedFileSize})</span>
                                        </dd>
                                    </div>
                                </c:if>
                            </dl>
                        </div>

                        <!-- Physical Book Info -->
                        <c:if test="${book.physical}">
                            <div class="physical-book-info card">
                                <h3 class="card-title">Physical Copy</h3>
                                <div class="physical-details">
                                    <div class="stock-info ${book.outOfStock ? 'out-of-stock' : 'in-stock'}">
                                        <span class="stock-label">Stock:</span>
                                        <span class="stock-value">
                                            ${book.physicalQuantity}
                                            ${book.physicalQuantity == 1 ? 'copy' : 'copies'}
                                        </span>
                                        <c:if test="${book.outOfStock}">
                                            <span class="badge badge-warning">Out of Stock</span>
                                        </c:if>
                                    </div>
                                    <c:if test="${not empty book.shelfLocation}">
                                        <div class="shelf-location">
                                            <span class="shelf-label">Location:</span>
                                            <span class="shelf-value">
                                                <c:out value="${book.shelfLocation}" />
                                            </span>
                                        </div>
                                    </c:if>
                                </div>
                            </div>
                        </c:if>

                        <!-- Categories -->
                        <c:if test="${not empty book.categories}">
                            <div class="book-categories">
                                <h3>Categories</h3>
                                <div class="category-list">
                                    <c:forEach var="category" items="${book.categories}">
                                        <a href="${pageContext.request.contextPath}/category/${category.id}"
                                            class="category-tag">
                                            <c:out value="${category.fullPath}" />
                                        </a>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>

                        <!-- Labels -->
                        <c:if test="${not empty book.labels}">
                            <div class="book-labels">
                                <h3>Labels</h3>
                                <div class="label-list">
                                    <c:forEach var="label" items="${book.labels}">
                                        <a href="${pageContext.request.contextPath}/books?label=${label.id}"
                                            class="label-tag" style="background-color: ${label.color}">
                                            <c:out value="${label.name}" />
                                        </a>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>

                        <!-- Description -->
                        <c:if test="${not empty book.description}">
                            <div class="book-description">
                                <h3>Description</h3>
                                <div class="description-text">
                                    <c:out value="${book.description}" />
                                </div>
                            </div>
                        </c:if>

                        <!-- Reading Progress -->
                        <c:if test="${book.currentPage > 0 && book.pageCount > 0}">
                            <div class="reading-progress-detail card">
                                <h3 class="card-title">Reading Progress</h3>
                                <div class="progress-bar-large">
                                    <div class="progress-fill" data-progress="${book.readingProgress}"></div>
                                </div>
                                <p class="progress-details">
                                    Page ${book.currentPage} of ${book.pageCount}
                                    (
                                    <fmt:formatNumber value="${book.readingProgress}" maxFractionDigits="1" />%)
                                </p>
                                <c:if test="${book.lastReadAt != null}">
                                    <p class="last-read text-muted">
                                        Last read:
                                        <fmt:formatDate value="${book.lastReadAt}" pattern="MMMM d, yyyy" />
                                    </p>
                                </c:if>
                            </div>
                        </c:if>
                    </section>
                </div>
            </div>

            <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />