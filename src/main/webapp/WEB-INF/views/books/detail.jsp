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
                                        <span class="book-cover-icon">📖</span>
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
                                    📖 Read Now
                                </a>
                            </c:if>

                            <form action="${pageContext.request.contextPath}/book/${book.id}/favorite" method="post">
                                <button type="submit"
                                    class="btn ${book.favorite ? 'btn-danger' : 'btn-secondary'} btn-block">
                                    ${book.favorite ? '❤️ Remove from Favorites' : '🤍 Add to Favorites'}
                                </button>
                            </form>

                            <a href="${pageContext.request.contextPath}/book/${book.id}/edit"
                                class="btn btn-secondary btn-block">
                                ✏️ Edit
                            </a>

                            <form action="${pageContext.request.contextPath}/book/${book.id}/delete" method="post"
                                onsubmit="return confirm('Are you sure you want to delete this book?');">
                                <button type="submit" class="btn btn-danger btn-outline btn-block">
                                    🗑️ Delete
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
                                <h3 class="card-title">📦 Physical Copy</h3>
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
                                <h3 class="card-title">📖 Reading Progress</h3>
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