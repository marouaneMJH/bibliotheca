<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="Categories" />
        </jsp:include>

        <div class="container main-content">
            <!-- Page Header -->
            <div class="flex items-center justify-between mb-6">
                <div>
                    <h1 class="m-0">Categories</h1>
                    <p class="text-secondary m-0">Organize your books with hierarchical categories</p>
                </div>
                <a href="${pageContext.request.contextPath}/category/new" class="btn btn-primary">
                    ➕ Add Category
                </a>
            </div>

            <c:choose>
                <c:when test="${empty rootCategories}">
                    <div class="empty-state">
                        <div class="empty-state-icon">🗂️</div>
                        <h3 class="empty-state-title">No categories yet</h3>
                        <p class="empty-state-text">
                            Create categories to organize your book collection.
                        </p>
                        <a href="${pageContext.request.contextPath}/category/new" class="btn btn-primary">
                            Create First Category
                        </a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card">
                        <ul class="category-tree">
                            <c:forEach var="category" items="${rootCategories}">
                                <li class="category-tree-item">
                                    <a href="${pageContext.request.contextPath}/category/${category.id}"
                                        class="category-tree-link">
                                        <span class="category-tree-name">
                                            <span class="category-tree-icon">
                                                <c:out value="${not empty category.icon ? category.icon : '📁'}" />
                                            </span>
                                            <c:out value="${category.name}" />
                                        </span>
                                        <span class="category-tree-count">
                                            ${category.books.size()}
                                        </span>
                                    </a>

                                    <c:if test="${not empty category.children}">
                                        <ul class="category-tree-children">
                                            <c:forEach var="child" items="${category.children}">
                                                <li class="category-tree-item">
                                                    <a href="${pageContext.request.contextPath}/category/${child.id}"
                                                        class="category-tree-link">
                                                        <span class="category-tree-name">
                                                            <span class="category-tree-icon">
                                                                <c:out
                                                                    value="${not empty child.icon ? child.icon : '📂'}" />
                                                            </span>
                                                            <c:out value="${child.name}" />
                                                        </span>
                                                        <span class="category-tree-count">
                                                            ${child.books.size()}
                                                        </span>
                                                    </a>

                                                    <c:if test="${not empty child.children}">
                                                        <ul class="category-tree-children">
                                                            <c:forEach var="grandchild" items="${child.children}">
                                                                <li class="category-tree-item">
                                                                    <a href="${pageContext.request.contextPath}/category/${grandchild.id}"
                                                                        class="category-tree-link">
                                                                        <span class="category-tree-name">
                                                                            <span class="category-tree-icon">
                                                                                <c:out
                                                                                    value="${not empty grandchild.icon ? grandchild.icon : '📄'}" />
                                                                            </span>
                                                                            <c:out value="${grandchild.name}" />
                                                                        </span>
                                                                        <span class="category-tree-count">
                                                                            ${grandchild.books.size()}
                                                                        </span>
                                                                    </a>
                                                                </li>
                                                            </c:forEach>
                                                        </ul>
                                                    </c:if>
                                                </li>
                                            </c:forEach>
                                        </ul>
                                    </c:if>
                                </li>
                            </c:forEach>
                        </ul>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />