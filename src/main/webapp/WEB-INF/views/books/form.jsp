<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <c:set var="pageTitle" value="${isEdit ? 'Edit Book' : 'Add New Book'}" scope="request" />
        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp" />

        <div class="form-page">
            <!-- Breadcrumb -->
            <nav class="breadcrumb">
                <a href="${pageContext.request.contextPath}/">Home</a>
                <span class="breadcrumb-separator">›</span>
                <a href="${pageContext.request.contextPath}/books">Books</a>
                <span class="breadcrumb-separator">›</span>
                <span class="breadcrumb-current">${isEdit ? 'Edit' : 'Add New'}</span>
            </nav>

            <div class="form-container">
                <header class="form-header">
                    <h1 class="form-title">${isEdit ? 'Edit Book' : 'Add New Book'}</h1>
                    <p class="form-subtitle">
                        ${isEdit ? 'Update the book information below' : 'Fill in the details for your new book'}
                    </p>
                </header>

                <!-- Validation errors -->
                <c:if test="${not empty validationErrors}">
                    <div class="validation-errors alert alert-error">
                        <strong>Please correct the following errors:</strong>
                        <ul>
                            <c:forEach var="entry" items="${validationErrors}">
                                <c:forEach var="error" items="${entry.value}">
                                    <li>
                                        <c:out value="${entry.key}" />:
                                        <c:out value="${error}" />
                                    </li>
                                </c:forEach>
                            </c:forEach>
                        </ul>
                    </div>
                </c:if>

                <form
                    action="${pageContext.request.contextPath}/book/${isEdit ? book.id.toString().concat('/edit') : 'new'}"
                    method="post" class="book-form" enctype="multipart/form-data">

                    <!-- Basic Information -->
                    <fieldset class="form-fieldset">
                        <legend>Basic Information</legend>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="title" class="form-label required">Title</label>
                                <input type="text" id="title" name="title"
                                    class="form-input ${not empty validationErrors.title ? 'is-invalid' : ''}"
                                    value="<c:out value='${book.title}'/>" required maxlength="500"
                                    placeholder="Enter book title">
                                <c:if test="${not empty validationErrors.title}">
                                    <span class="form-error">
                                        <c:out value="${validationErrors.title[0]}" />
                                    </span>
                                </c:if>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="subtitle" class="form-label">Subtitle</label>
                                <input type="text" id="subtitle" name="subtitle" class="form-input"
                                    value="<c:out value='${book.subtitle}'/>" maxlength="500"
                                    placeholder="Enter subtitle (optional)">
                            </div>
                        </div>

                        <div class="form-row form-row-2col">
                            <div class="form-group">
                                <label for="isbn" class="form-label">ISBN</label>
                                <input type="text" id="isbn" name="isbn"
                                    class="form-input ${not empty validationErrors.isbn ? 'is-invalid' : ''}"
                                    value="<c:out value='${book.isbn}'/>" maxlength="20"
                                    placeholder="e.g., 978-3-16-148410-0">
                            </div>

                            <div class="form-group">
                                <label for="publicationYear" class="form-label">Publication Year</label>
                                <input type="number" id="publicationYear" name="publicationYear" class="form-input"
                                    value="${book.publicationYear}" min="0" max="2100" placeholder="e.g., 2023">
                            </div>
                        </div>

                        <div class="form-row form-row-2col">
                            <div class="form-group">
                                <label for="publisher" class="form-label">Publisher</label>
                                <input type="text" id="publisher" name="publisher" class="form-input"
                                    value="<c:out value='${book.publisher}'/>" maxlength="255"
                                    placeholder="Publisher name">
                            </div>

                            <div class="form-group">
                                <label for="language" class="form-label">Language</label>
                                <select id="language" name="language" class="form-select">
                                    <option value="en" ${book.language=='en' ? 'selected' : '' }>English</option>
                                    <option value="fr" ${book.language=='fr' ? 'selected' : '' }>French</option>
                                    <option value="es" ${book.language=='es' ? 'selected' : '' }>Spanish</option>
                                    <option value="de" ${book.language=='de' ? 'selected' : '' }>German</option>
                                    <option value="ar" ${book.language=='ar' ? 'selected' : '' }>Arabic</option>
                                    <option value="zh" ${book.language=='zh' ? 'selected' : '' }>Chinese</option>
                                    <option value="ja" ${book.language=='ja' ? 'selected' : '' }>Japanese</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="pageCount" class="form-label">Page Count</label>
                                <input type="number" id="pageCount" name="pageCount" class="form-input"
                                    value="${book.pageCount}" min="0" placeholder="Number of pages">
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="description" class="form-label">Description</label>
                                <textarea id="description" name="description" class="form-textarea" rows="5"
                                    placeholder="Enter book description..."><c:out value='${book.description}'/></textarea>
                            </div>
                        </div>
                    </fieldset>

                    <!-- Authors, Categories, Labels -->
                    <fieldset class="form-fieldset">
                        <legend>Organization</legend>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="authorIds" class="form-label">Authors</label>
                                <select id="authorIds" name="authorIds" class="form-select-multiple" multiple>
                                    <c:forEach var="author" items="${authors}">
                                        <option value="${author.id}" <c:forEach var="bookAuthor"
                                            items="${book.authors}">
                                            <c:if test="${bookAuthor.id == author.id}">selected</c:if>
                                    </c:forEach>
                                    >
                                    <c:out value="${author.name}" />
                                    </option>
                                    </c:forEach>
                                </select>
                                <span class="form-hint">Hold Ctrl/Cmd to select multiple authors</span>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="categoryIds" class="form-label">Categories</label>
                                <select id="categoryIds" name="categoryIds" class="form-select-multiple" multiple>
                                    <c:forEach var="category" items="${categories}">
                                        <option value="${category.id}" <c:forEach var="bookCategory"
                                            items="${book.categories}">
                                            <c:if test="${bookCategory.id == category.id}">selected</c:if>
                                    </c:forEach>
                                    >
                                    <c:out value="${category.fullPath}" />
                                    </option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group form-group-lg">
                                <label for="labels" class="form-label">Labels</label>
                                <input type="text" id="labels" name="labels" class="form-input"
                                    value="<c:forEach var='label' items='${book.labels}' varStatus='s'><c:out value='${label.name}'/><c:if test='${!s.last}'>, </c:if></c:forEach>"
                                    placeholder="Enter labels separated by commas (e.g., fiction, classic, must-read)">
                                <span class="form-hint">Separate labels with commas. New labels will be created
                                    automatically.</span>
                            </div>
                        </div>
                    </fieldset>

                    <!-- Physical Book -->
                    <fieldset class="form-fieldset">
                        <legend>Physical Book Inventory</legend>

                        <div class="form-row">
                            <div class="form-group">
                                <label class="form-checkbox">
                                    <input type="checkbox" id="physical" name="physical" ${book.physical ? 'checked'
                                        : '' } onchange="togglePhysicalFields()">
                                    <span class="checkbox-label">This book has physical copies</span>
                                </label>
                            </div>
                        </div>

                        <div id="physicalFields" class="${book.physical ? '' : 'hidden'}">
                            <div class="form-row form-row-2col">
                                <div class="form-group">
                                    <label for="physicalQuantity" class="form-label">Quantity in Stock</label>
                                    <input type="number" id="physicalQuantity" name="physicalQuantity"
                                        class="form-input" value="${book.physicalQuantity}" min="0" placeholder="0">
                                </div>

                                <div class="form-group">
                                    <label for="shelfLocation" class="form-label">Shelf Location</label>
                                    <input type="text" id="shelfLocation" name="shelfLocation" class="form-input"
                                        value="<c:out value='${book.shelfLocation}'/>" maxlength="100"
                                        placeholder="e.g., A-3-15">
                                </div>
                            </div>
                        </div>
                    </fieldset>

                    <!-- File Uploads (only for edit) -->
                    <c:if test="${isEdit}">
                        <fieldset class="form-fieldset">
                            <legend>Digital Files</legend>

                            <div class="form-row form-row-2col">
                                <div class="form-group">
                                    <label class="form-label">Book File (PDF/EPUB)</label>
                                    <c:if test="${not empty book.filePath}">
                                        <div class="current-file">
                                            <span class="file-icon"><svg width="20" height="20" viewBox="0 0 24 24"
                                                    fill="none" stroke="currentColor" stroke-width="2">
                                                    <path
                                                        d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
                                                    <path d="M14 2v6h6" />
                                                </svg></span>
                                            <span class="file-info">
                                                ${book.format.displayName} - ${book.formattedFileSize}
                                            </span>
                                        </div>
                                    </c:if>
                                    <div class="file-upload-hint">
                                        Use the separate upload form after saving to upload book files.
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Cover Image</label>
                                    <c:if test="${not empty book.coverImagePath}">
                                        <div class="current-cover">
                                            <img src="${pageContext.request.contextPath}/read/${book.id}/cover"
                                                alt="Current cover" class="cover-preview">
                                        </div>
                                    </c:if>
                                    <div class="file-upload-hint">
                                        Use the separate upload form after saving to upload cover images.
                                    </div>
                                </div>
                            </div>
                        </fieldset>
                    </c:if>

                    <!-- Options -->
                    <fieldset class="form-fieldset">
                        <legend>Options</legend>

                        <div class="form-row">
                            <div class="form-group">
                                <label class="form-checkbox">
                                    <input type="checkbox" name="favorite" ${book.favorite ? 'checked' : '' }>
                                    <span class="checkbox-label">Mark as favorite</span>
                                </label>
                            </div>
                        </div>
                    </fieldset>

                    <!-- Submit -->
                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary btn-lg">
                            ${isEdit ? 'Save Changes' : 'Create Book'}
                        </button>
                        <a href="${pageContext.request.contextPath}/books" class="btn btn-secondary btn-lg">
                            Cancel
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <script>
            function togglePhysicalFields() {
                const checkbox = document.getElementById('physical');
                const fields = document.getElementById('physicalFields');
                if (checkbox.checked) {
                    fields.classList.remove('hidden');
                } else {
                    fields.classList.add('hidden');
                }
            }
        </script>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />