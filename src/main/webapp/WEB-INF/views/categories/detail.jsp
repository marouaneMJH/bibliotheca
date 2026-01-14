<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="${category.name}" />
        </jsp:include>

        <div class="container main-content">
            <!-- Breadcrumb -->
            <nav class="mb-4" style="font-size: 0.875rem;">
                <a href="${pageContext.request.contextPath}/categories">Categories</a>
                <c:if test="${category.parent != null}">
                    <span class="text-muted"> / </span>
                    <a href="${pageContext.request.contextPath}/category/${category.parent.id}">
                        <c:out value="${category.parent.name}" />
                    </a>
                </c:if>
                <span class="text-muted"> / </span>
                <span class="text-muted">
                    <c:out value="${category.name}" />
                </span>
            </nav>

            <!-- Category Header -->
            <div class="card mb-6">
                <div class="card-body">
                    <div class="flex items-start justify-between gap-4">
                        <div>
                            <h1 class="m-0 mb-2">
                                <span style="margin-right: 0.5rem; color: var(--navy);">
                                    <c:choose>
                                        <c:when test="${not empty category.icon}">
                                            <c:out value="${category.icon}" />
                                        </c:when>
                                        <c:otherwise><svg width="24" height="24" viewBox="0 0 24 24" fill="none"
                                                stroke="currentColor" stroke-width="2">
                                                <path
                                                    d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z" />
                                            </svg></c:otherwise>
                                    </c:choose>
                                </span>
                                <c:out value="${category.name}" />
                            </h1>

                            <c:if test="${not empty category.description}">
                                <p class="text-secondary m-0">
                                    <c:out value="${category.description}" />
                                </p>
                            </c:if>

                            <div class="flex gap-4 mt-4 text-secondary" style="font-size: 0.875rem;">
                                <span><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2" style="vertical-align: middle; margin-right: 4px;">
                                        <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                                    </svg>${category.books.size()} book<c:if test="${category.books.size() != 1}">s
                                    </c:if></span>
                                <c:if test="${not empty subcategories}">
                                    <span><svg width="14" height="14" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2"
                                            style="vertical-align: middle; margin-right: 4px;">
                                            <path
                                                d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z" />
                                        </svg>${subcategories.size()} subcategor<c:choose>
                                            <c:when test="${subcategories.size() == 1}">y</c:when>
                                            <c:otherwise>ies</c:otherwise>
                                        </c:choose></span>
                                </c:if>
                            </div>
                        </div>

                        <div class="flex gap-2">
                            <a href="${pageContext.request.contextPath}/category/${category.id}/edit" class="btn">
                                Edit
                            </a>
                            <form action="${pageContext.request.contextPath}/category/${category.id}/delete"
                                method="post" style="display: inline;">
                                <button type="submit" class="btn btn-danger"
                                    data-confirm="Are you sure you want to delete this category?">
                                    Delete
                                </button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Subcategories -->
            <c:if test="${not empty subcategories}">
                <h2 class="mb-4">Subcategories</h2>
                <div class="grid grid-cols-4 mb-6">
                    <c:forEach var="subcat" items="${subcategories}">
                        <a href="${pageContext.request.contextPath}/category/${subcat.id}" class="card card-clickable"
                            style="text-decoration: none;">
                            <div class="card-body text-center">
                                <div style="font-size: 2rem; margin-bottom: 0.5rem; color: var(--navy);">
                                    <c:choose>
                                        <c:when test="${not empty subcat.icon}">
                                            <c:out value="${subcat.icon}" />
                                        </c:when>
                                        <c:otherwise><svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                                stroke="currentColor" stroke-width="2">
                                                <path
                                                    d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z" />
                                            </svg></c:otherwise>
                                    </c:choose>
                                </div>
                                <h4 class="m-0">
                                    <c:out value="${subcat.name}" />
                                </h4>
                                <p class="text-muted m-0" style="font-size: 0.875rem;">
                                    ${subcat.books.size()} books
                                </p>
                            </div>
                        </a>
                    </c:forEach>

                    <!-- Add subcategory link -->
                    <a href="${pageContext.request.contextPath}/category/new?parentId=${category.id}" class="card"
                        style="text-decoration: none; border-style: dashed;">
                        <div class="card-body text-center text-muted">
                            <div style="font-size: 2rem; margin-bottom: 0.5rem;"><svg width="32" height="32"
                                    viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M12 5v14" />
                                    <path d="M5 12h14" />
                                </svg></div>
                            <span>Add Subcategory</span>
                        </div>
                    </a>
                </div>
            </c:if>

            <!-- Books in Category -->
            <h2 class="mb-4">Books in this Category</h2>

            <c:choose>
                <c:when test="${empty books}">
                    <div class="empty-state">
                        <div class="empty-state-icon"><svg width="48" height="48" viewBox="0 0 24 24" fill="none"
                                stroke="var(--navy)" stroke-width="1.5">
                                <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                            </svg></div>
                        <h3 class="empty-state-title">No books in this category</h3>
                        <p class="empty-state-text">
                            Add books to this category to see them here.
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
                                <a href="${pageContext.request.contextPath}/book/${book.id}" class="book-card-cover">
                                    <c:choose>
                                        <c:when test="${not empty book.coverPath}">
                                            <img src="${pageContext.request.contextPath}/book/${book.id}/cover"
                                                alt="${book.title}">
                                        </c:when>
                                        <c:otherwise>
                                            <div class="no-cover">
                                                <span class="no-cover-icon"><svg width="32" height="32"
                                                        viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                                        stroke-width="1.5">
                                                        <path
                                                            d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                                                    </svg></span>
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