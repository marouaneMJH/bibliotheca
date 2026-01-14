<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="${isNew ? 'Add Category' : 'Edit Category'}" />
        </jsp:include>

        <div class="container container-narrow main-content">
            <!-- Breadcrumb -->
            <nav class="mb-4" style="font-size: 0.875rem;">
                <a href="${pageContext.request.contextPath}/categories">Categories</a>
                <span class="text-muted"> / </span>
                <c:choose>
                    <c:when test="${isNew}">
                        <span class="text-muted">Add Category</span>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/category/${category.id}">
                            <c:out value="${category.name}" />
                        </a>
                        <span class="text-muted"> / </span>
                        <span class="text-muted">Edit</span>
                    </c:otherwise>
                </c:choose>
            </nav>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title m-0">
                        ${isNew ? 'Add New Category' : 'Edit Category'}
                    </h2>
                </div>
                <div class="card-body">
                    <form
                        action="${pageContext.request.contextPath}/category/${isNew ? 'new' : category.id.toString().concat('/edit')}"
                        method="post" data-validate>

                        <!-- Name -->
                        <div class="form-group">
                            <label for="name" class="form-label required">Name</label>
                            <input type="text" id="name" name="name" class="form-input"
                                value="<c:out value='${category.name}'/>" placeholder="Category name" required>
                        </div>

                        <!-- Icon -->
                        <div class="form-group">
                            <label for="icon" class="form-label">Icon (Optional Emoji)</label>
                            <input type="text" id="icon" name="icon" class="form-input"
                                value="<c:out value='${category.icon}'/>" placeholder="e.g. A, B, or emoji"
                                maxlength="10" style="max-width: 100px;">
                            <span class="form-hint">Single character or emoji for the category</span>
                        </div>

                        <!-- Parent Category -->
                        <div class="form-group">
                            <label for="parentId" class="form-label">Parent Category</label>
                            <select id="parentId" name="parentId" class="form-select">
                                <option value="">None (Root Category)</option>
                                <c:forEach var="cat" items="${allCategories}">
                                    <c:if test="${cat.id != category.id}">
                                        <option value="${cat.id}" <c:if
                                            test="${category.parent != null && category.parent.id == cat.id}">selected
                                    </c:if>>
                                    <c:forEach begin="1" end="${cat.depth}">— </c:forEach>
                                    <c:out value="${cat.name}" />
                                    </option>
                                    </c:if>
                                </c:forEach>
                            </select>
                            <span class="form-hint">Select a parent to create a subcategory</span>
                        </div>

                        <!-- Description -->
                        <div class="form-group">
                            <label for="description" class="form-label">Description</label>
                            <textarea id="description" name="description" class="form-textarea" rows="3"
                                placeholder="Brief description of this category..."><c:out value="${category.description}"/></textarea>
                        </div>

                        <!-- Actions -->
                        <div class="flex gap-3 justify-end mt-6">
                            <c:choose>
                                <c:when test="${isNew}">
                                    <a href="${pageContext.request.contextPath}/categories" class="btn">Cancel</a>
                                </c:when>
                                <c:otherwise>
                                    <a href="${pageContext.request.contextPath}/category/${category.id}"
                                        class="btn">Cancel</a>
                                </c:otherwise>
                            </c:choose>
                            <button type="submit" class="btn btn-primary">
                                ${isNew ? 'Create Category' : 'Save Changes'}
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />