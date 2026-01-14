<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="${isNew ? 'Add Label' : 'Edit Label'}" />
        </jsp:include>

        <div class="form-page">
            <!-- Breadcrumb -->
            <nav class="breadcrumb">
                <a href="${pageContext.request.contextPath}/labels">Labels</a>
                <span class="breadcrumb-separator">/</span>
                <c:choose>
                    <c:when test="${isNew}">
                        <span class="breadcrumb-current">Add Label</span>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/label/${label.id}">
                            <c:out value="${label.name}" />
                        </a>
                        <span class="breadcrumb-separator">/</span>
                        <span class="breadcrumb-current">Edit</span>
                    </c:otherwise>
                </c:choose>
            </nav>

            <div class="form-container">
                <header class="form-header">
                    <h1 class="form-title">${isNew ? 'Add New Label' : 'Edit Label'}</h1>
                    <p class="form-subtitle">${isNew ? 'Create a custom label to tag your books' : 'Update label
                        information'}</p>
                </header>

                <form
                    action="${pageContext.request.contextPath}/label/${isNew ? 'new' : label.id.toString().concat('/edit')}"
                    method="post" class="label-form">

                    <fieldset class="form-fieldset">
                        <legend>Label Details</legend>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="name" class="form-label required">Name</label>
                                <input type="text" id="name" name="name" class="form-input"
                                    value="<c:out value='${label.name}'/>" placeholder="Label name" required
                                    maxlength="50">
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="color" class="form-label">Color</label>
                                <div class="flex gap-4 items-center">
                                    <input type="color" id="color" name="color"
                                        value="${not empty label.color ? label.color : '#6366f1'}"
                                        class="form-color-input">
                                    <span class="form-hint" style="margin: 0;">Choose a color for this label</span>
                                </div>

                                <!-- Quick color swatches -->
                                <div class="label-colors">
                                    <button type="button" class="label-color-swatch" style="background: #ef4444;"
                                        data-color="#ef4444" title="Red"></button>
                                    <button type="button" class="label-color-swatch" style="background: #f97316;"
                                        data-color="#f97316" title="Orange"></button>
                                    <button type="button" class="label-color-swatch" style="background: #f59e0b;"
                                        data-color="#f59e0b" title="Amber"></button>
                                    <button type="button" class="label-color-swatch" style="background: #84cc16;"
                                        data-color="#84cc16" title="Lime"></button>
                                    <button type="button" class="label-color-swatch" style="background: #22c55e;"
                                        data-color="#22c55e" title="Green"></button>
                                    <button type="button" class="label-color-swatch" style="background: #14b8a6;"
                                        data-color="#14b8a6" title="Teal"></button>
                                    <button type="button" class="label-color-swatch" style="background: #06b6d4;"
                                        data-color="#06b6d4" title="Cyan"></button>
                                    <button type="button" class="label-color-swatch" style="background: #3b82f6;"
                                        data-color="#3b82f6" title="Blue"></button>
                                    <button type="button" class="label-color-swatch" style="background: #6366f1;"
                                        data-color="#6366f1" title="Indigo"></button>
                                    <button type="button" class="label-color-swatch" style="background: #8b5cf6;"
                                        data-color="#8b5cf6" title="Violet"></button>
                                    <button type="button" class="label-color-swatch" style="background: #a855f7;"
                                        data-color="#a855f7" title="Purple"></button>
                                    <button type="button" class="label-color-swatch" style="background: #ec4899;"
                                        data-color="#ec4899" title="Pink"></button>
                                </div>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="description" class="form-label">Description</label>
                                <input type="text" id="description" name="description" class="form-input"
                                    value="<c:out value='${label.description}'/>"
                                    placeholder="Brief description of this label" maxlength="255">
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label class="form-label">Preview</label>
                                <div>
                                    <span class="label-tag" id="labelPreview"
                                        style="background-color: ${not empty label.color ? label.color : '#6366f1'}20; color: ${not empty label.color ? label.color : '#6366f1'};">
                                        <span class="label-tag-dot" id="previewDot"
                                            style="background-color: ${not empty label.color ? label.color : '#6366f1'};"></span>
                                        <span id="previewName">${not empty label.name ? label.name : 'Label
                                            Name'}</span>
                                    </span>
                                </div>
                            </div>
                        </div>
                    </fieldset>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary btn-lg">
                            ${isNew ? 'Create Label' : 'Save Changes'}
                        </button>
                        <c:choose>
                            <c:when test="${isNew}">
                                <a href="${pageContext.request.contextPath}/labels"
                                    class="btn btn-secondary btn-lg">Cancel</a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/label/${label.id}"
                                    class="btn btn-secondary btn-lg">Cancel</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </form>
            </div>
        </div>

        <script>
            // Color swatch selection
            document.querySelectorAll('.label-color-swatch').forEach(function (swatch) {
                swatch.addEventListener('click', function () {
                    var color = this.dataset.color;
                    document.getElementById('color').value = color;
                    updatePreview();

                    // Update selected state
                    document.querySelectorAll('.label-color-swatch').forEach(function (s) {
                        s.classList.remove('selected');
                    });
                    this.classList.add('selected');
                });
            });

            // Live preview
            document.getElementById('name').addEventListener('input', updatePreview);
            document.getElementById('color').addEventListener('input', updatePreview);

            function updatePreview() {
                var name = document.getElementById('name').value || 'Label Name';
                var color = document.getElementById('color').value;

                document.getElementById('previewName').textContent = name;
                document.getElementById('previewDot').style.backgroundColor = color;
                document.getElementById('labelPreview').style.backgroundColor = color + '20';
                document.getElementById('labelPreview').style.color = color;
            }
        </script>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />