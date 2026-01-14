<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <c:if test="${totalPages > 1}">
            <nav class="pagination" aria-label="Page navigation">
                <ul class="pagination-list">
                    <!-- Previous -->
                    <li class="pagination-item ${!hasPrevious ? 'disabled' : ''}">
                        <c:choose>
                            <c:when test="${hasPrevious}">
                                <a href="?page=${currentPage - 1}&pageSize=${pageSize}" class="pagination-link"
                                    aria-label="Previous page">
                                    ← Previous
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="pagination-link" aria-disabled="true">← Previous</span>
                            </c:otherwise>
                        </c:choose>
                    </li>

                    <!-- Page numbers -->
                    <c:set var="startPage" value="${currentPage - 2 < 0 ? 0 : currentPage - 2}" />
                    <c:set var="endPage" value="${startPage + 4 > totalPages - 1 ? totalPages - 1 : startPage + 4}" />

                    <c:if test="${startPage > 0}">
                        <li class="pagination-item">
                            <a href="?page=0&pageSize=${pageSize}" class="pagination-link">1</a>
                        </li>
                        <c:if test="${startPage > 1}">
                            <li class="pagination-ellipsis">...</li>
                        </c:if>
                    </c:if>

                    <c:forEach begin="${startPage}" end="${endPage}" var="i">
                        <li class="pagination-item ${currentPage == i ? 'active' : ''}">
                            <c:choose>
                                <c:when test="${currentPage == i}">
                                    <span class="pagination-link current" aria-current="page">${i + 1}</span>
                                </c:when>
                                <c:otherwise>
                                    <a href="?page=${i}&pageSize=${pageSize}" class="pagination-link">${i + 1}</a>
                                </c:otherwise>
                            </c:choose>
                        </li>
                    </c:forEach>

                    <c:if test="${endPage < totalPages - 1}">
                        <c:if test="${endPage < totalPages - 2}">
                            <li class="pagination-ellipsis">...</li>
                        </c:if>
                        <li class="pagination-item">
                            <a href="?page=${totalPages - 1}&pageSize=${pageSize}"
                                class="pagination-link">${totalPages}</a>
                        </li>
                    </c:if>

                    <!-- Next -->
                    <li class="pagination-item ${!hasNext ? 'disabled' : ''}">
                        <c:choose>
                            <c:when test="${hasNext}">
                                <a href="?page=${currentPage + 1}&pageSize=${pageSize}" class="pagination-link"
                                    aria-label="Next page">
                                    Next →
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="pagination-link" aria-disabled="true">Next →</span>
                            </c:otherwise>
                        </c:choose>
                    </li>
                </ul>

                <div class="pagination-info">
                    Showing ${currentPage * pageSize + 1} - ${(currentPage + 1) * pageSize > totalCount ? totalCount :
                    (currentPage + 1) * pageSize} of ${totalCount}
                </div>
            </nav>
        </c:if>