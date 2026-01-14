<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="${isNew ? 'Add Author' : 'Edit Author'}" />
        </jsp:include>

        <div class="form-page">
            <!-- Breadcrumb -->
            <nav class="breadcrumb">
                <a href="${pageContext.request.contextPath}/authors">Authors</a>
                <span class="breadcrumb-separator">/</span>
                <c:choose>
                    <c:when test="${isNew}">
                        <span class="breadcrumb-current">Add Author</span>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/author/${author.id}">
                            <c:out value="${author.name}" />
                        </a>
                        <span class="breadcrumb-separator">/</span>
                        <span class="breadcrumb-current">Edit</span>
                    </c:otherwise>
                </c:choose>
            </nav>

            <div class="form-container">
                <header class="form-header">
                    <h1 class="form-title">${isNew ? 'Add New Author' : 'Edit Author'}</h1>
                    <p class="form-subtitle">${isNew ? 'Add a new author to your library' : 'Update author information'}
                    </p>
                </header>

                <form
                    action="${pageContext.request.contextPath}/author/${isNew ? 'new' : author.id.toString().concat('/edit')}"
                    method="post" class="author-form">

                    <fieldset class="form-fieldset">
                        <legend>Basic Information</legend>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="name" class="form-label required">Name</label>
                                <input type="text" id="name" name="name" class="form-input"
                                    value="<c:out value='${author.name}'/>" placeholder="Author's full name" required>
                            </div>
                        </div>

                        <div class="form-row form-row-2col">
                            <div class="form-group">
                                <label for="nationality" class="form-label">Nationality</label>
                                <input type="text" id="nationality" name="nationality" class="form-input"
                                    value="<c:out value='${author.nationality}'/>"
                                    placeholder="e.g., American, British, French">
                            </div>
                            <div class="form-group">
                                <label for="imageUrl" class="form-label">Photo URL</label>
                                <input type="url" id="imageUrl" name="imageUrl" class="form-input"
                                    value="<c:out value='${author.imageUrl}'/>"
                                    placeholder="https://example.com/photo.jpg">
                                <span class="form-hint">URL to author's photo or portrait</span>
                            </div>
                        </div>

                        <div class="form-row form-row-2col">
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
                    </fieldset>

                    <fieldset class="form-fieldset">
                        <legend>Biography</legend>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="biography" class="form-label">Biography</label>
                                <textarea id="biography" name="biography" class="form-textarea" rows="6"
                                    placeholder="Brief biography of the author..."><c:out value="${author.biography}"/></textarea>
                            </div>
                        </div>
                    </fieldset>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary btn-lg">
                            ${isNew ? 'Create Author' : 'Save Changes'}
                        </button>
                        <c:choose>
                            <c:when test="${isNew}">
                                <a href="${pageContext.request.contextPath}/authors"
                                    class="btn btn-secondary btn-lg">Cancel</a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/author/${author.id}"
                                    class="btn btn-secondary btn-lg">Cancel</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </form>
            </div>
        </div>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />