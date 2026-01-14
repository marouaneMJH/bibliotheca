<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Server Error - Bibliotheca</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/main.css">
            <style>
                .error-page {
                    min-height: 100vh;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    padding: 2rem;
                }

                .error-content {
                    text-align: center;
                    max-width: 500px;
                }

                .error-code {
                    font-size: 8rem;
                    font-weight: 700;
                    color: var(--color-danger);
                    line-height: 1;
                    margin-bottom: 1rem;
                }

                .error-title {
                    font-size: 1.5rem;
                    margin-bottom: 1rem;
                    color: var(--text-primary);
                }

                .error-message {
                    color: var(--text-secondary);
                    margin-bottom: 2rem;
                }

                .error-actions {
                    display: flex;
                    gap: 1rem;
                    justify-content: center;
                }

                .error-illustration {
                    font-size: 6rem;
                    margin-bottom: 2rem;
                }

                .error-details {
                    margin-top: 2rem;
                    padding: 1rem;
                    background: var(--bg-body);
                    border-radius: 8px;
                    text-align: left;
                    font-size: 0.875rem;
                    color: var(--text-muted);
                }

                .error-details summary {
                    cursor: pointer;
                    font-weight: 500;
                    color: var(--text-secondary);
                }

                .error-details pre {
                    margin-top: 1rem;
                    padding: 1rem;
                    background: var(--bg-card);
                    border-radius: 4px;
                    overflow-x: auto;
                    font-size: 0.75rem;
                }
            </style>
        </head>

        <body>
            <div class="error-page">
                <div class="error-content">
                    <div class="error-illustration"><svg width="96" height="96" viewBox="0 0 24 24" fill="none"
                            stroke="var(--navy)" stroke-width="1.5">
                            <circle cx="12" cy="12" r="10" />
                            <line x1="12" y1="8" x2="12" y2="12" />
                            <line x1="12" y1="16" x2="12.01" y2="16" />
                        </svg></div>
                    <div class="error-code">500</div>
                    <h1 class="error-title">Something Went Wrong</h1>
                    <p class="error-message">
                        We're sorry, but something unexpected happened on our end.
                        Our librarians have been notified and are working to fix the issue.
                    </p>
                    <div class="error-actions">
                        <a href="${pageContext.request.contextPath}/" class="btn btn-primary">
                            Go Home
                        </a>
                        <button onclick="history.back()" class="btn">
                            Go Back
                        </button>
                    </div>

                    <%-- Show error details in development --%>
                        <c:if test="${pageContext.exception != null}">
                            <details class="error-details">
                                <summary>Technical Details</summary>
                                <pre><c:out value="${pageContext.exception.message}"/>

Stack Trace:
<c:forEach var="element" items="${pageContext.exception.stackTrace}"><c:out value="${element}"/>
</c:forEach></pre>
                            </details>
                        </c:if>
                </div>
            </div>
        </body>

        </html>