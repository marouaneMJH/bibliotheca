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
                            <span>Low Stock</span>
                        </nav>

                        <div class="page-header">
                            <div>
                                <h1>
                                    <span class="badge badge-warning mr-2">!</span>
                                    Low Stock Books
                                </h1>
                                <p class="text-muted">Books with 1 copy or less that may need restocking</p>
                            </div>
                            <a href="${pageContext.request.contextPath}/inventory" class="btn btn-outline">
                                ← Back to Inventory
                            </a>
                        </div>

                        <c:choose>
                            <c:when test="${empty lowStockBooks}">
                                <div class="empty-state">
                                    <div class="empty-state-icon">
                                        <svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1"
                                            stroke-linecap="round" stroke-linejoin="round">
                                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                                            <polyline points="22 4 12 14.01 9 11.01"></polyline>
                                        </svg>
                                    </div>
                                    <h2>All Clear!</h2>
                                    <p>All your physical books have sufficient copies.</p>
                                    <a href="${pageContext.request.contextPath}/inventory" class="btn btn-primary">Back
                                        to Inventory</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="alert alert-warning mb-4">
                                    <strong>${lowStockBooks.size()}</strong> book(s) have only 1 copy or less.
                                    Consider restocking these titles if they're important to your collection.
                                </div>

                                <div class="table-responsive">
                                    <table class="table table-hover">
                                        <thead>
                                            <tr>
                                                <th>Book</th>
                                                <th>Location</th>
                                                <th class="text-center">Copies</th>
                                                <th class="text-center">Status</th>
                                                <th class="text-right">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="book" items="${lowStockBooks}">
                                                <tr>
                                                    <td>
                                                        <div class="book-inline">
                                                            <div class="book-inline-cover">
                                                                <c:choose>
                                                                    <c:when test="${not empty book.coverPath}">
                                                                        <img src="${pageContext.request.contextPath}/covers/${book.id}"
                                                                            alt="${book.title}">
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <div class="book-card-placeholder-sm">
                                                                            <span>${book.title.substring(0, 1)}</span>
                                                                        </div>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>
                                                            <div class="book-inline-info">
                                                                <a href="${pageContext.request.contextPath}/book/${book.id}"
                                                                    class="book-inline-title">${book.title}</a>
                                                                <c:if test="${not empty book.authors}">
                                                                    <span class="book-inline-author">
                                                                        <c:forEach var="author" items="${book.authors}"
                                                                            varStatus="status">
                                                                            ${author.name}<c:if test="${!status.last}">,
                                                                            </c:if>
                                                                        </c:forEach>
                                                                    </span>
                                                                </c:if>
                                                            </div>
                                                        </div>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${not empty book.physicalLocation}">
                                                                <span
                                                                    class="location-tag">${book.physicalLocation}</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="text-muted">No location set</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-center">
                                                        <span
                                                            class="badge ${book.copyCount == 0 ? 'badge-danger' : 'badge-warning'} badge-lg">
                                                            ${book.copyCount}
                                                        </span>
                                                    </td>
                                                    <td class="text-center">
                                                        <c:choose>
                                                            <c:when test="${book.copyCount == 0}">
                                                                <span class="status-indicator status-danger">Out of
                                                                    Stock</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="status-indicator status-warning">Low
                                                                    Stock</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-right">
                                                        <div class="btn-group">
                                                            <a href="${pageContext.request.contextPath}/book/${book.id}/edit"
                                                                class="btn btn-sm btn-outline">
                                                                Edit
                                                            </a>
                                                            <button type="button" class="btn btn-sm btn-primary"
                                                                onclick="openInventoryModal('${book.id}', '${book.title}', ${book.copyCount}, '${book.physicalLocation}')">
                                                                Restock
                                                            </button>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </main>

                    <!-- Inventory Update Modal -->
                    <div id="inventoryModal" class="modal">
                        <div class="modal-backdrop" onclick="closeInventoryModal()"></div>
                        <div class="modal-content">
                            <div class="modal-header">
                                <h3>Restock Book</h3>
                                <button type="button" class="modal-close"
                                    onclick="closeInventoryModal()">&times;</button>
                            </div>
                            <form id="inventoryForm" method="post"
                                action="${pageContext.request.contextPath}/inventory/update">
                                <input type="hidden" name="bookId" id="modalBookId">
                                <div class="modal-body">
                                    <p class="text-muted mb-3">Restocking: <strong id="modalBookTitle"></strong></p>

                                    <div class="form-group">
                                        <label for="modalCopyCount" class="form-label">New Copy Count</label>
                                        <input type="number" id="modalCopyCount" name="copyCount" class="form-control"
                                            min="0" required>
                                        <small class="form-hint">Enter the updated total number of copies</small>
                                    </div>

                                    <div class="form-group">
                                        <label for="modalLocation" class="form-label">Physical Location</label>
                                        <input type="text" id="modalLocation" name="location" class="form-control"
                                            placeholder="e.g., Shelf A-3, Living Room Bookcase">
                                    </div>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn btn-outline"
                                        onclick="closeInventoryModal()">Cancel</button>
                                    <button type="submit" class="btn btn-primary">Update Inventory</button>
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
                                        showToast('Inventory updated successfully', 'success');
                                        setTimeout(() => location.reload(), 1000);
                                    } else {
                                        const error = await response.json();
                                        showToast(error.error || 'Failed to update inventory', 'error');
                                    }
                                } catch (error) {
                                    console.error('Error:', error);
                                    showToast('Failed to update inventory', 'error');
                                }
                            });
                        </script>
            </body>

            </html>