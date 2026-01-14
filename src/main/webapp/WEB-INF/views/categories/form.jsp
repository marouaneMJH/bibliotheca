<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="${isNew ? 'Add Category' : 'Edit Category'}" />
        </jsp:include>

        <div class="form-page">
            <!-- Breadcrumb -->
            <nav class="breadcrumb">
                <a href="${pageContext.request.contextPath}/categories">Categories</a>
                <span class="breadcrumb-separator">/</span>
                <c:choose>
                    <c:when test="${isNew}">
                        <span class="breadcrumb-current">Add Category</span>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/category/${category.id}">
                            <c:out value="${category.name}" />
                        </a>
                        <span class="breadcrumb-separator">/</span>
                        <span class="breadcrumb-current">Edit</span>
                    </c:otherwise>
                </c:choose>
            </nav>

            <div class="form-container">
                <header class="form-header">
                    <h1 class="form-title">${isNew ? 'Add New Category' : 'Edit Category'}</h1>
                    <p class="form-subtitle">${isNew ? 'Create a new category to organize your books' : 'Update category
                        information'}</p>
                </header>

                <form
                    action="${pageContext.request.contextPath}/category/${isNew ? 'new' : category.id.toString().concat('/edit')}"
                    method="post" class="category-form">

                    <fieldset class="form-fieldset">
                        <legend>Category Details</legend>

                        <div class="form-row form-row-2col">
                            <div class="form-group">
                                <label for="name" class="form-label required">Name</label>
                                <input type="text" id="name" name="name" class="form-input"
                                    value="<c:out value='${category.name}'/>" placeholder="Category name" required>
                            </div>
                            <div class="form-group" style="max-width: 120px;">
                                <label for="icon" class="form-label">Icon</label>
                                <input type="text" id="icon" name="icon" class="form-input"
                                    value="<c:out value='${category.icon}'/>" placeholder="A" maxlength="10"
                                    style="text-align: center;">
                                <span class="form-hint">Single character</span>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="parentId" class="form-label">Parent Category</label>
                                <select id="parentId" name="parentId" class="form-select">
                                    <option value="">None (Root Category)</option>
                                    <c:forEach var="cat" items="${allCategories}">
                                        <c:if test="${cat.id != category.id}">
                                            <option value="${cat.id}" <c:if
                                                test="${category.parent != null && category.parent.id == cat.id}">
                                                selected
                                        </c:if>>
                                        <c:forEach begin="1" end="${cat.depth}">— </c:forEach>
                                        <c:out value="${cat.name}" />
                                        </option>
                                        </c:if>
                                    </c:forEach>
                                </select>
                                <span class="form-hint">Select a parent to create a subcategory</span>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="description" class="form-label">Description</label>
                                <textarea id="description" name="description" class="form-textarea" rows="4"
                                    placeholder="Brief description of this category..."><c:out value="${category.description}"/></textarea>
                            </div>
                        </div>
                    </fieldset>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary btn-lg">
                            ${isNew ? 'Create Category' : 'Save Changes'}
                        </button>
                        <c:choose>
                            <c:when test="${isNew}">
                                <a href="${pageContext.request.contextPath}/categories"
                                    class="btn btn-secondary btn-lg">Cancel</a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/category/${category.id}"
                                    class="btn btn-secondary btn-lg">Cancel</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </form>
            </div>
        </div>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />