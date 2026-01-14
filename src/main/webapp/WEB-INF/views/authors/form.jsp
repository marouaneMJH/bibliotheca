<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="${isNew ? 'Add Author' : 'Edit Author'}" />
        </jsp:include>

        <div class="container container-narrow main-content">
            <!-- Breadcrumb -->
            <nav class="mb-4" style="font-size: 0.875rem;">
                <a href="${pageContext.request.contextPath}/authors">Authors</a>
                <span class="text-muted"> / </span>
                <c:choose>
                    <c:when test="${isNew}">
                        <span class="text-muted">Add Author</span>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/author/${author.id}">
                            <c:out value="${author.name}" />
                        </a>
                        <span class="text-muted"> / </span>
                        <span class="text-muted">Edit</span>
                    </c:otherwise>
                </c:choose>
            </nav>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title m-0">
                        ${isNew ? 'Add New Author' : 'Edit Author'}
                    </h2>
                </div>
                <div class="card-body">
                    <form
                        action="${pageContext.request.contextPath}/author/${isNew ? 'new' : author.id.toString().concat('/edit')}"
                        method="post" data-validate>

                        <!-- Name -->
                        <div class="form-group">
                            <label for="name" class="form-label required">Name</label>
                            <input type="text" id="name" name="name" class="form-input"
                                value="<c:out value='${author.name}'/>" placeholder="Author's full name" required>
                        </div>

                        <!-- Nationality -->
                        <div class="form-group">
                            <label for="nationality" class="form-label">Nationality</label>
                            <input type="text" id="nationality" name="nationality" class="form-input"
                                value="<c:out value='${author.nationality}'/>"
                                placeholder="e.g., American, British, French">
                        </div>

                        <!-- Birth/Death Years -->
                        <div class="form-row">
                            <div class="form-group">
                                <label for="birthYear" class="form-label">Birth Year</label>
                                <input type="number" id="birthYear" name="birthYear" class="form-input"
                                    value="${author.birthYear}" min="1000" max="2100" placeholder="e.g., 1950">
                            </div>
                            <div class="form-group">
                                <label for="deathYear" class="form-label">Death Year</label>
                                <input type="number" id="deathYear" name="deathYear" class="form-input"
                                    value="${author.deathYear}" min="1000" max="2100"
                                    placeholder="Leave blank if alive">
                            </div>
                        </div>

                        <!-- Image URL -->
                        <div class="form-group">
                            <label for="imageUrl" class="form-label">Photo URL</label>
                            <input type="url" id="imageUrl" name="imageUrl" class="form-input"
                                value="<c:out value='${author.imageUrl}'/>" placeholder="https://example.com/photo.jpg">
                            <span class="form-hint">URL to author's photo or portrait</span>
                        </div>

                        <!-- Biography -->
                        <div class="form-group">
                            <label for="biography" class="form-label">Biography</label>
                            <textarea id="biography" name="biography" class="form-textarea" rows="5"
                                placeholder="Brief biography of the author..."><c:out value="${author.biography}"/></textarea>
                        </div>

                        <!-- Actions -->
                        <div class="flex gap-3 justify-end mt-6">
                            <c:choose>
                                <c:when test="${isNew}">
                                    <a href="${pageContext.request.contextPath}/authors" class="btn">Cancel</a>
                                </c:when>
                                <c:otherwise>
                                    <a href="${pageContext.request.contextPath}/author/${author.id}"
                                        class="btn">Cancel</a>
                                </c:otherwise>
                            </c:choose>
                            <button type="submit" class="btn btn-primary">
                                ${isNew ? 'Create Author' : 'Save Changes'}
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />