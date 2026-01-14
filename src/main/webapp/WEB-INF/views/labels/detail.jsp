<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="${label.name}" />
        </jsp:include>

        <div class="container main-content">
            <!-- Breadcrumb -->
            <nav class="mb-4" style="font-size: 0.875rem;">
                <a href="${pageContext.request.contextPath}/labels">Labels</a>
                <span class="text-muted"> / </span>
                <span class="text-muted">
                    <c:out value="${label.name}" />
                </span>
            </nav>

            <!-- Label Header -->
            <div class="card mb-6">
                <div class="card-body">
                    <div class="flex items-start justify-between gap-4">
                        <div>
                            <div class="flex items-center gap-3 mb-2">
                                <span class="label-tag-dot"
                                    style="width: 24px; height: 24px; background-color: <c:out value='${label.color}'/>; border-radius: 50%;"></span>
                                <h1 class="m-0">
                                    <c:out value="${label.name}" />
                                </h1>
                            </div>

                            <c:if test="${not empty label.description}">
                                <p class="text-secondary m-0 mb-4">
                                    <c:out value="${label.description}" />
                                </p>
                            </c:if>

                            <div class="text-muted" style="font-size: 0.875rem;">
                                📚 ${label.books.size()} book<c:if test="${label.books.size() != 1}">s</c:if> tagged
                            </div>
                        </div>

                        <div class="flex gap-2">
                            <a href="${pageContext.request.contextPath}/label/${label.id}/edit" class="btn">
                                ✏️ Edit
                            </a>
                            <form action="${pageContext.request.contextPath}/label/${label.id}/delete" method="post"
                                style="display: inline;">
                                <button type="submit" class="btn btn-danger"
                                    data-confirm="Are you sure you want to delete this label?">
                                    🗑️ Delete
                                </button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Books with this Label -->
            <h2 class="mb-4">Books with this Label</h2>

            <c:choose>
                <c:when test="${empty books}">
                    <div class="empty-state">
                        <div class="empty-state-icon">📖</div>
                        <h3 class="empty-state-title">No books with this label</h3>
                        <p class="empty-state-text">
                            Add this label to books to see them here.
                        </p>
                        <a href="${pageContext.request.contextPath}/books" class="btn btn-primary">
                            Browse Books
                        </a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="book-grid">
                        <c:forEach var="book" items="${books}">
                            <div class="book-card">
                                <a href="${pageContext.request.contextPath}/book/${book.id}" class="book-card-cover">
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
                                </a>

                                <div class="book-card-body">
                                    <h3 class="book-card-title">
                                        <a href="${pageContext.request.contextPath}/book/${book.id}">
                                            <c:out value="${book.title}" />
                                        </a>
                                    </h3>
                                    <c:if test="${not empty book.authors}">
                                        <div class="book-card-author">
                                            <c:forEach var="author" items="${book.authors}" varStatus="status">
                                                <c:out value="${author.name}" />
                                                <c:if test="${!status.last}">, </c:if>
                                            </c:forEach>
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