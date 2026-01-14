<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

            <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
                <jsp:param name="title" value="Authors" />
            </jsp:include>

            <div class="container main-content">
                <!-- Page Header -->
                <div class="flex items-center justify-between mb-6">
                    <div>
                        <h1 class="m-0">Authors</h1>
                        <p class="text-secondary m-0">Browse and manage book authors</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/author/new" class="btn btn-primary">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                            stroke-width="2">
                            <path d="M12 5v14" />
                            <path d="M5 12h14" />
                        </svg>
                        Add Author
                    </a>
                </div>

                <!-- Search Bar -->
                <div class="card mb-6">
                    <div class="card-body p-4">
                        <form action="${pageContext.request.contextPath}/authors" method="get" class="flex gap-3">
                            <input type="text" name="search" class="form-input" placeholder="Search authors by name..."
                                value="${search}" style="flex: 1;">
                            <button type="submit" class="btn btn-primary">Search</button>
                            <c:if test="${not empty search}">
                                <a href="${pageContext.request.contextPath}/authors" class="btn">Clear</a>
                            </c:if>
                        </form>
                    </div>
                </div>

                <!-- Authors Grid -->
                <c:choose>
                    <c:when test="${empty authors}">
                        <div class="empty-state">
                            <div class="empty-state-icon"><svg width="48" height="48" viewBox="0 0 24 24" fill="none"
                                    stroke="var(--navy)" stroke-width="1.5">
                                    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                                    <circle cx="9" cy="7" r="4" />
                                </svg></div>
                            <h3 class="empty-state-title">No authors found</h3>
                            <p class="empty-state-text">
                                <c:choose>
                                    <c:when test="${not empty search}">
                                        No authors match your search criteria.
                                    </c:when>
                                    <c:otherwise>
                                        Start by adding authors to your library.
                                    </c:otherwise>
                                </c:choose>
                            </p>
                            <a href="${pageContext.request.contextPath}/author/new" class="btn btn-primary">
                                Add First Author
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="author-grid">
                            <c:forEach var="author" items="${authors}">
                                <div class="author-card">
                                    <div class="author-card-avatar">
                                        <c:choose>
                                            <c:when test="${not empty author.imageUrl}">
                                                <img src="${author.imageUrl}" alt="${author.name}">
                                            </c:when>
                                            <c:otherwise>
                                                ${author.name.substring(0, 1)}
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div class="author-card-content">
                                        <h3 class="author-card-name">
                                            <a href="${pageContext.request.contextPath}/author/${author.id}">
                                                <c:out value="${author.name}" />
                                            </a>
                                        </h3>
                                        <div class="author-card-meta">
                                            <c:if test="${not empty author.nationality}">
                                                <c:out value="${author.nationality}" />
                                            </c:if>
                                            <c:if test="${author.birthYear != null}">
                                                <c:if test="${not empty author.nationality}"> • </c:if>
                                                <c:out value="${author.birthYear}" />
                                                <c:if test="${author.deathYear != null}">
                                                    -
                                                    <c:out value="${author.deathYear}" />
                                                </c:if>
                                            </c:if>
                                        </div>
                                        <div class="author-card-books">
                                            ${author.books.size()} book<c:if test="${author.books.size() != 1}">s</c:if>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>

                        <!-- Pagination -->
                        <c:if test="${totalPages > 1}">
                            <jsp:include page="/WEB-INF/views/fragments/pagination.jsp">
                                <jsp:param name="currentPage" value="${currentPage}" />
                                <jsp:param name="totalPages" value="${totalPages}" />
                                <jsp:param name="baseUrl" value="${pageContext.request.contextPath}/authors" />
                            </jsp:include>
                        </c:if>
                    </c:otherwise>
                </c:choose>
            </div>

            <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />