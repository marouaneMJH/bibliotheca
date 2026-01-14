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
                        <div class="page-header">
                            <div>
                                <h1>Physical Inventory</h1>
                                <p class="text-muted">Track and manage your physical book collection</p>
                            </div>
                        </div>

                        <!-- Stats Overview -->
                        <div class="stats-grid">
                            <div class="stat-card">
                                <div class="stat-icon stat-icon-primary">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
                                        <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${totalPhysicalBooks}</span>
                                    <span class="stat-label">Physical Titles</span>
                                </div>
                            </div>

                            <div class="stat-card">
                                <div class="stat-icon stat-icon-success">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <rect x="2" y="7" width="20" height="14" rx="2" ry="2"></rect>
                                        <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"></path>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${totalCopies}</span>
                                    <span class="stat-label">Total Copies</span>
                                </div>
                            </div>

                            <div class="stat-card">
                                <div class="stat-icon stat-icon-info">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                        <circle cx="12" cy="10" r="3"></circle>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${locationCounts.size()}</span>
                                    <span class="stat-label">Locations</span>
                                </div>
                                <a href="${pageContext.request.contextPath}/inventory/locations" class="stat-link">View
                                    →</a>
                            </div>

                            <div class="stat-card ${lowStockBooks.size() > 0 ? 'stat-card-warning' : ''}">
                                <div class="stat-icon stat-icon-warning">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"
                                        fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                        stroke-linejoin="round">
                                        <path
                                            d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z">
                                        </path>
                                        <line x1="12" y1="9" x2="12" y2="13"></line>
                                        <line x1="12" y1="17" x2="12.01" y2="17"></line>
                                    </svg>
                                </div>
                                <div class="stat-content">
                                    <span class="stat-value">${lowStockBooks.size()}</span>
                                    <span class="stat-label">Low Stock</span>
                                </div>
                                <a href="${pageContext.request.contextPath}/inventory/low-stock" class="stat-link">View
                                    →</a>
                            </div>
                        </div>

                        <!-- Locations Summary -->
                        <c:if test="${not empty locationCounts}">
                            <div class="dashboard-section">
                                <div class="section-header">
                                    <h2>By Location</h2>
                                    <a href="${pageContext.request.contextPath}/inventory/locations"
                                        class="btn btn-sm btn-outline">View all</a>
                                </div>
                                <div class="location-grid">
                                    <c:forEach var="entry" items="${locationCounts}">
                                        <a href="${pageContext.request.contextPath}/inventory/locations?location=${entry.key}"
                                            class="location-card">
                                            <div class="location-icon">
                                                <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"
                                                    viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                                    stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                                    <circle cx="12" cy="10" r="3"></circle>
                                                </svg>
                                            </div>
                                            <div class="location-info">
                                                <span class="location-name">${entry.key}</span>
                                                <span class="location-count">${entry.value} books</span>
                                            </div>
                                        </a>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:if>

                        <!-- Low Stock Alert -->
                        <c:if test="${not empty lowStockBooks}">
                            <div class="dashboard-section">
                                <div class="section-header">
                                    <h2>
                                        <span class="badge badge-warning mr-2">!</span>
                                        Low Stock Books
                                    </h2>
                                    <a href="${pageContext.request.contextPath}/inventory/low-stock"
                                        class="btn btn-sm btn-outline">View all</a>
                                </div>
                                <div class="alert alert-warning">
                                    <strong>${lowStockBooks.size()}</strong> books have only 1 copy or less remaining.
                                </div>
                                <div class="table-responsive">
                                    <table class="table">
                                        <thead>
                                            <tr>
                                                <th>Book</th>
                                                <th>Location</th>
                                                <th class="text-center">Copies</th>
                                                <th class="text-right">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="book" items="${lowStockBooks}" end="4">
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
                                                        <span class="text-muted">${not empty book.physicalLocation ?
                                                            book.physicalLocation : '—'}</span>
                                                    </td>
                                                    <td class="text-center">
                                                        <span
                                                            class="badge ${book.copyCount <= 1 ? 'badge-danger' : 'badge-warning'}">${book.copyCount}</span>
                                                    </td>
                                                    <td class="text-right">
                                                        <button type="button" class="btn btn-sm btn-outline"
                                                            onclick="openInventoryModal('${book.id}', '${book.title}', ${book.copyCount}, '${book.physicalLocation}')">
                                                            Update
                                                        </button>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </c:if>

                        <!-- All Physical Books -->
                        <div class="dashboard-section">
                            <div class="section-header">
                                <h2>All Physical Books</h2>
                                <a href="${pageContext.request.contextPath}/books?physical=true"
                                    class="btn btn-sm btn-outline">View in library</a>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Book</th>
                                            <th>Location</th>
                                            <th class="text-center">Copies</th>
                                            <th class="text-right">Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="book" items="${physicalBooks}">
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
                                                    <span class="text-muted">${not empty book.physicalLocation ?
                                                        book.physicalLocation : '—'}</span>
                                                </td>
                                                <td class="text-center">
                                                    <span class="badge badge-info">${book.copyCount}</span>
                                                </td>
                                                <td class="text-right">
                                                    <button type="button" class="btn btn-sm btn-outline"
                                                        onclick="openInventoryModal('${book.id}', '${book.title}', ${book.copyCount}, '${book.physicalLocation}')">
                                                        Update
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </main>

                    <!-- Inventory Update Modal -->
                    <div id="inventoryModal" class="modal">
                        <div class="modal-backdrop" onclick="closeInventoryModal()"></div>
                        <div class="modal-content">
                            <div class="modal-header">
                                <h3>Update Inventory</h3>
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

                            // Handle form submission with AJAX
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