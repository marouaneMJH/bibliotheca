<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>

        <jsp:include page="/WEB-INF/views/fragments/layout-start.jsp">
            <jsp:param name="title" value="Labels" />
        </jsp:include>

        <div class="container main-content">
            <!-- Page Header -->
            <div class="flex items-center justify-between mb-6">
                <div>
                    <h1 class="m-0">Labels</h1>
                    <p class="text-secondary m-0">Tag your books with custom labels</p>
                </div>
                <a href="${pageContext.request.contextPath}/label/new" class="btn btn-primary">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="12" y1="5" x2="12" y2="19"></line>
                        <line x1="5" y1="12" x2="19" y2="12"></line>
                    </svg>
                    Add Label
                </a>
            </div>

            <c:choose>
                <c:when test="${empty labels}">
                    <div class="empty-state">
                        <div class="empty-state-icon"><svg xmlns="http://www.w3.org/2000/svg" width="48" height="48"
                                viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"
                                stroke-linecap="round" stroke-linejoin="round">
                                <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"></path>
                            </svg></div>
                        <h3 class="empty-state-title">No labels yet</h3>
                        <p class="empty-state-text">
                            Create labels to tag and organize your books.
                        </p>
                        <a href="${pageContext.request.contextPath}/label/new" class="btn btn-primary">
                            Create First Label
                        </a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="grid grid-cols-4">
                        <c:forEach var="label" items="${labels}">
                            <a href="${pageContext.request.contextPath}/label/${label.id}" class="card card-clickable"
                                style="text-decoration: none;">
                                <div class="card-body">
                                    <div class="flex items-center gap-3 mb-3">
                                        <span class="label-tag-dot"
                                            style="width: 16px; height: 16px; background: ${label.color};"></span>
                                        <h3 class="m-0" style="font-size: 1rem;">
                                            <c:out value="${label.name}" />
                                        </h3>
                                    </div>

                                    <c:if test="${not empty label.description}">
                                        <p class="text-secondary m-0 mb-2" style="font-size: 0.875rem;">
                                            <c:out value="${label.description}" />
                                        </p>
                                    </c:if>

                                    <div class="text-muted" style="font-size: 0.875rem;">
                                        ${label.books.size()} book<c:if test="${label.books.size() != 1}">s</c:if>
                                    </div>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <jsp:include page="/WEB-INF/views/fragments/layout-end.jsp" />