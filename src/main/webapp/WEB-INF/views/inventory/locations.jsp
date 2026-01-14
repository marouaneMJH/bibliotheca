<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>${pageTitle} - Bibliotheca</title>
                <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/main.css">
                <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/components.css">
            </head>

            <body>
                <%@ include file="/WEB-INF/views/fragments/header.jsp" %>

                    <main class="container">
                        <nav class="breadcrumb">
                            <a href="${pageContext.request.contextPath}/">Home</a>
                            <span class="breadcrumb-separator">/</span>
                            <a href="${pageContext.request.contextPath}/inventory">Inventory</a>
                            <span class="breadcrumb-separator">/</span>
                            <span>Locations</span>
                        </nav>

                        <div class="page-header">
                            <div>
                                <h1>Book Locations</h1>
                                <p class="text-muted">Browse your physical collection by storage location</p>
                            </div>
                            <a href="${pageContext.request.contextPath}/inventory" class="btn btn-outline">
                                ← Back to Inventory
                            </a>
                        </div>

                        <c:if test="${not empty selectedLocation}">
                            <div class="alert alert-info mb-4">
                                Showing books in: <strong>${selectedLocation}</strong>
                                <a href="${pageContext.request.contextPath}/inventory/locations"
                                    class="btn btn-sm btn-outline ml-3">
                                    Clear filter
                                </a>
                            </div>
                        </c:if>

                        <c:choose>
                            <c:when test="${empty booksByLocation}">
                                <div class="empty-state">
                                    <div class="empty-state-icon">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1"
                                            stroke-linecap="round" stroke-linejoin="round">
                                            <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                            <circle cx="12" cy="10" r="3"></circle>
                                        </svg>
                                    </div>
                                    <h2>No Locations Found</h2>
                                    <p>No physical books have been assigned locations yet.</p>
                                    <a href="${pageContext.request.contextPath}/books?physical=true"
                                        class="btn btn-primary">View Physical Books</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="locationEntry" items="${booksByLocation}">
                                    <div class="location-section">
                                        <div class="location-header">
                                            <div class="location-title">
                                                <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20"
                                                    viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                                    stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                                    <circle cx="12" cy="10" r="3"></circle>
                                                </svg>
                                                <h2>${locationEntry.key}</h2>
                                                <span class="badge badge-secondary">${locationEntry.value.size()}
                                                    books</span>
                                            </div>
                                        </div>

                                        <div class="book-grid">
                                            <c:forEach var="book" items="${locationEntry.value}">
                                                <div class="book-card">
                                                    <a href="${pageContext.request.contextPath}/book/${book.id}"
                                                        class="book-card-cover">
                                                        <c:choose>
                                                            <c:when test="${not empty book.coverPath}">
                                                                <img src="${pageContext.request.contextPath}/covers/${book.id}"
                                                                    alt="${book.title}">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <div class="book-card-placeholder">
                                                                    <span>${book.title.substring(0, 1)}</span>
                                                                </div>
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <span class="book-card-badge badge badge-info">${book.copyCount}
                                                            copies</span>
                                                    </a>
                                                    <div class="book-card-content">
                                                        <h3 class="book-card-title">
                                                            <a
                                                                href="${pageContext.request.contextPath}/book/${book.id}">${book.title}</a>
                                                        </h3>
                                                        <c:if test="${not empty book.authors}">
                                                            <p class="book-card-author">
                                                                <c:forEach var="author" items="${book.authors}"
                                                                    varStatus="status">
                                                                    ${author.name}<c:if test="${!status.last}">, </c:if>
                                                                </c:forEach>
                                                            </p>
                                                        </c:if>
                                                        <div class="book-card-actions mt-2">
                                                            <button type="button" class="btn btn-sm btn-outline"
                                                                onclick="openInventoryModal('${book.id}', '${book.title}', ${book.copyCount}, '${book.physicalLocation}')">
                                                                Update
                                                            </button>
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </main>

                    <!-- Inventory Update Modal -->
                    <div id="inventoryModal" class="modal">
                        <div class="modal-backdrop" onclick="closeInventoryModal()"></div>
                        <div class="modal-content">
                            <div class="modal-header">
                                <h3>Update Location</h3>
                                <button type="button" class="modal-close"
                                    onclick="closeInventoryModal()">&times;</button>
                            </div>
                            <form id="inventoryForm" method="post"
                                action="${pageContext.request.contextPath}/inventory/update">
                                <input type="hidden" name="bookId" id="modalBookId">
                                <div class="modal-body">
                                    <p class="text-muted mb-3">Updating: <strong id="modalBookTitle"></strong></p>

                                    <div class="form-group">
                                        <label for="modalCopyCount" class="form-label">Number of Copies</label>
                                        <input type="number" id="modalCopyCount" name="copyCount" class="form-control"
                                            min="0" required>
                                    </div>

                                    <div class="form-group">
                                        <label for="modalLocation" class="form-label">Physical Location</label>
                                        <input type="text" id="modalLocation" name="location" class="form-control"
                                            placeholder="e.g., Shelf A-3, Living Room Bookcase">
                                        <small class="form-hint">Where is this book stored?</small>
                                    </div>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn btn-outline"
                                        onclick="closeInventoryModal()">Cancel</button>
                                    <button type="submit" class="btn btn-primary">Update</button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <%@ include file="/WEB-INF/views/fragments/footer.jsp" %>
                        <script src="${pageContext.request.contextPath}/static/js/main.js"></script>
                        <script>
                            function openInventoryModal(bookId, title, copyCount, location) {
                                document.getElementById('modalBookId').value = bookId;
                                document.getElementById('modalBookTitle').textContent = title;
                                document.getElementById('modalCopyCount').value = copyCount || 0;
                                document.getElementById('modalLocation').value = location || '';
                                document.getElementById('inventoryModal').classList.add('show');
                            }

                            function closeInventoryModal() {
                                document.getElementById('inventoryModal').classList.remove('show');
                            }

                            document.getElementById('inventoryForm').addEventListener('submit', async function (e) {
                                e.preventDefault();

                                const formData = new FormData(this);
                                const data = {
                                    bookId: formData.get('bookId'),
                                    copyCount: parseInt(formData.get('copyCount')),
                                    location: formData.get('location')
                                };

                                try {
                                    const response = await fetch('${pageContext.request.contextPath}/inventory/update', {
                                        method: 'POST',
                                        headers: {
                                            'Content-Type': 'application/json',
                                            'X-Requested-With': 'XMLHttpRequest'
                                        },
                                        body: JSON.stringify(data)
                                    });

                                    if (response.ok) {
                                        closeInventoryModal();
                                        showToast('Location updated successfully', 'success');
                                        setTimeout(() => location.reload(), 1000);
                                    } else {
                                        const error = await response.json();
                                        showToast(error.error || 'Failed to update location', 'error');
                                    }
                                } catch (error) {
                                    console.error('Error:', error);
                                    showToast('Failed to update location', 'error');
                                }
                            });
                        </script>
            </body>

            </html>