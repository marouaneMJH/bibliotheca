<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    </main>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/views/fragments/footer.jsp" />
    </div>

    <!-- JavaScript -->
    <script src="${pageContext.request.contextPath}/static/js/main.js"></script>
    <c:if test="${not empty additionalJs}">
        <script src="${pageContext.request.contextPath}/static/js/${additionalJs}.js"></script>
    </c:if>
    </body>

    </html>