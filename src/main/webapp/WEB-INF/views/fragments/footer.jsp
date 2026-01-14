<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <footer class="footer">
            <div class="footer-container">
                <div class="footer-section">
                    <h4>Bibliotheca</h4>
                    <p>Your personal library management system</p>
                </div>
                <div class="footer-section">
                    <h4>Quick Links</h4>
                    <ul class="footer-links">
                        <li><a href="${pageContext.request.contextPath}/books">All Books</a></li>
                        <li><a href="${pageContext.request.contextPath}/books/favorites">Favorites</a></li>
                        <li><a href="${pageContext.request.contextPath}/books/recent">Recently Added</a></li>
                        <li><a href="${pageContext.request.contextPath}/inventory">Inventory</a></li>
                    </ul>
                </div>
                <div class="footer-section">
                    <h4>Manage</h4>
                    <ul class="footer-links">
                        <li><a href="${pageContext.request.contextPath}/book/new">Add Book</a></li>
                        <li><a href="${pageContext.request.contextPath}/author/new">Add Author</a></li>
                        <li><a href="${pageContext.request.contextPath}/category/new">Add Category</a></li>
                    </ul>
                </div>
                <div class="footer-copyright">
                    <p>&copy; <%= java.time.Year.now().getValue() %> Bibliotheca. All rights reserved.</p>
                </div>
            </div>
        </footer>