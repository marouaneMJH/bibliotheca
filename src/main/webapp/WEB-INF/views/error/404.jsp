<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Page Not Found - Bibliotheca</title>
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
                    color: var(--color-primary);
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
            </style>
        </head>

        <body>
            <div class="error-page">
                <div class="error-content">
                    <div class="error-illustration"><svg width="96" height="96" viewBox="0 0 24 24" fill="none"
                            stroke="var(--navy)" stroke-width="1.5">
                            <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                        </svg></div>
                    <div class="error-code">404</div>
                    <h1 class="error-title">Page Not Found</h1>
                    <p class="error-message">
                        Oops! The page you're looking for seems to have wandered off the shelves.
                        It might have been moved, deleted, or never existed.
                    </p>
                    <div class="error-actions">
                        <a href="${pageContext.request.contextPath}/" class="btn btn-primary">
                            Go Home
                        </a>
                        <a href="${pageContext.request.contextPath}/books" class="btn">
                            Browse Books
                        </a>
                    </div>
                </div>
            </div>
        </body>

        </html>