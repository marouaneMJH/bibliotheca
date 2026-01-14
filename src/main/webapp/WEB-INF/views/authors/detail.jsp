<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

            <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
                <jsp:param name="title" value="${author.name}" />
            </jsp:include>

            <div class="container main-content">
                <!-- Breadcrumb -->
                <nav class="mb-4" style="font-size: 0.875rem;">
                    <a href="${pageContext.request.contextPath}/authors">Authors</a>
                    <span class="text-muted"> / </span>
                    <span class="text-muted">
                        <c:out value="${author.name}" />
                    </span>
                </nav>

                <!-- Author Header -->
                <div class="card mb-6">
                    <div class="card-body">
                        <div class="flex gap-6" style="flex-wrap: wrap;">
                            <!-- Avatar -->
                            <div class="author-card-avatar" style="width: 120px; height: 120px; font-size: 3rem;">
                                <c:choose>
                                    <c:when test="${not empty author.imageUrl}">
                                        <img src="${author.imageUrl}" alt="${author.name}"
                                            style="width: 100%; height: 100%; object-fit: cover; border-radius: 50%;">
                                    </c:when>
                                    <c:otherwise>
                                        ${author.name.substring(0, 1)}
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- Info -->
                            <div style="flex: 1; min-width: 300px;">
                                <h1 class="m-0 mb-2">
                                    <c:out value="${author.name}" />
                                </h1>

                                <div class="flex gap-4 mb-4 text-secondary">
                                    <c:if test="${not empty author.nationality}">
                                        <span>🌍
                                            <c:out value="${author.nationality}" />
                                        </span>
                                    </c:if>
                                    <c:if test="${author.birthYear != null}">
                                        <span>
                                            📅
                                            <c:out value="${author.birthYear}" />
                                            <c:if test="${author.deathYear != null}">
                                                -
                                                <c:out value="${author.deathYear}" />
                                            </c:if>
                                        </span>
                                    </c:if>
                                    <span>📚 ${author.books.size()} book<c:if test="${author.books.size() != 1}">s
                                        </c:if></span>
                                </div>

                                <c:if test="${not empty author.biography}">
                                    <p class="text-secondary" style="line-height: 1.7;">
                                        <c:out value="${author.biography}" />
                                    </p>
                                </c:if>
                            </div>

                            <!-- Actions -->
                            <div class="flex gap-2">
                                <a href="${pageContext.request.contextPath}/author/${author.id}/edit" class="btn">
                                    ✏️ Edit
                                </a>
                                <form action="${pageContext.request.contextPath}/author/${author.id}/delete"
                                    method="post" style="display: inline;">
                                    <button type="submit" class="btn btn-danger"
                                        data-confirm="Are you sure you want to delete this author? This cannot be undone.">
                                        🗑️ Delete
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Books by Author -->
                <h2 class="mb-4">Books by
                    <c:out value="${author.name}" />
                </h2>

                <c:choose>
                    <c:when test="${empty books}">
                        <div class="empty-state">
                            <div class="empty-state-icon">📖</div>
                            <h3 class="empty-state-title">No books yet</h3>
                            <p class="empty-state-text">
                                This author doesn't have any books in your library yet.
                            </p>
                            <a href="${pageContext.request.contextPath}/book/new" class="btn btn-primary">
                                Add a Book
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="book-grid">
                            <c:forEach var="book" items="${books}">
                                <div class="book-card">
                                    <a href="${pageContext.request.contextPath}/book/${book.id}"
                                        class="book-card-cover">
                                        <c:choose>
                                            <c:when test="${not empty book.coverPath}">
                                                <img src="${pageContext.request.contextPath}/book/${book.id}/cover"
                                                    alt="${book.title}">
                                            </c:when>
                                            <c:otherwise>
                                                <div class="no-cover">
                                                    <span class="no-cover-icon">📖</span>
                                                    <span class="no-cover-title">
                                                        <c:out value="${book.title}" />
                                                    </span>
                                                </div>
                                            </c:otherwise>
                                        </c:choose>

                                        <div class="book-card-badges">
                                            <span class="book-card-format">${book.format}</span>
                                        </div>

                                        <c:if test="${book.pageCount > 0 && book.currentPage > 0}">
                                            <div class="book-card-progress">
                                                <div class="book-card-progress-bar"
                                                    style="width: ${(book.currentPage / book.pageCount) * 100}%"></div>
                                            </div>
                                        </c:if>
                                    </a>

                                    <div class="book-card-body">
                                        <h3 class="book-card-title">
                                            <a href="${pageContext.request.contextPath}/book/${book.id}">
                                                <c:out value="${book.title}" />
                                            </a>
                                        </h3>
                                        <c:if test="${book.publicationYear != null}">
                                            <div class="book-card-meta">
                                                <span>${book.publicationYear}</span>
                                            </div>
                                        </c:if>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />