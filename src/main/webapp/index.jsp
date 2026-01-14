<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Bibliotheca - Personal Library Management</title>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/main.css">
            <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/components.css">
            <style>
                .hero {
                    padding: 6rem 0;
                    text-align: center;
                    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                    color: white;
                }

                .hero-title {
                    font-size: 3.5rem;
                    font-weight: 700;
                    margin-bottom: 1rem;
                }

                .hero-subtitle {
                    font-size: 1.25rem;
                    opacity: 0.9;
                    margin-bottom: 2rem;
                    max-width: 600px;
                    margin-left: auto;
                    margin-right: auto;
                }

                .hero-actions {
                    display: flex;
                    gap: 1rem;
                    justify-content: center;
                }

                .hero .btn-primary {
                    background: white;
                    color: #667eea;
                    border-color: white;
                }

                .hero .btn-primary:hover {
                    background: rgba(255, 255, 255, 0.9);
                }

                .hero .btn {
                    border-color: rgba(255, 255, 255, 0.5);
                    color: white;
                }

                .hero .btn:hover {
                    background: rgba(255, 255, 255, 0.1);
                }

                .features {
                    padding: 5rem 0;
                }

                .features-title {
                    text-align: center;
                    margin-bottom: 3rem;
                }

                .features-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
                    gap: 2rem;
                }

                .feature-card {
                    padding: 2rem;
                    background: var(--bg-card);
                    border: 1px solid var(--border-color);
                    border-radius: 12px;
                    text-align: center;
                    transition: all 0.3s;
                }

                .feature-card:hover {
                    transform: translateY(-4px);
                    box-shadow: var(--shadow-lg);
                }

                .feature-icon {
                    font-size: 3rem;
                    margin-bottom: 1rem;
                }

                .feature-title {
                    font-size: 1.25rem;
                    margin-bottom: 0.5rem;
                }

                .feature-text {
                    color: var(--text-secondary);
                    font-size: 0.95rem;
                }

                .cta-section {
                    padding: 4rem 0;
                    background: var(--bg-body);
                    text-align: center;
                }

                .cta-title {
                    font-size: 2rem;
                    margin-bottom: 1rem;
                }

                .cta-text {
                    color: var(--text-secondary);
                    margin-bottom: 2rem;
                }
            </style>
        </head>

        <body>
            <%@ include file="/WEB-INF/views/fragments/header.jsp" %>

                <section class="hero">
                    <div class="container">
                        <h1 class="hero-title">Bibliotheca</h1>
                        <p class="hero-subtitle">
                            Your personal library management system. Organize, track, and enjoy
                            your book collection with a beautiful, intuitive interface.
                        </p>
                        <div class="hero-actions">
                            <a href="${pageContext.request.contextPath}/books" class="btn btn-primary btn-lg">
                                Browse Library
                            </a>
                            <a href="${pageContext.request.contextPath}/book/new" class="btn btn-lg">
                                Add a Book
                            </a>
                        </div>
                    </div>
                </section>

                <section class="features">
                    <div class="container">
                        <h2 class="features-title">Everything You Need to Manage Your Library</h2>

                        <div class="features-grid">
                            <div class="feature-card">
                                <div class="feature-icon"><svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                        stroke="currentColor" stroke-width="2">
                                        <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20" />
                                    </svg></div>
                                <h3 class="feature-title">In-Browser Reading</h3>
                                <p class="feature-text">
                                    Read your PDF and EPUB books directly in the browser with
                                    progress tracking and bookmarks.
                                </p>
                            </div>

                            <div class="feature-card">
                                <div class="feature-icon"><svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                        stroke="currentColor" stroke-width="2">
                                        <path
                                            d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z" />
                                    </svg></div>
                                <h3 class="feature-title">Smart Organization</h3>
                                <p class="feature-text">
                                    Organize with hierarchical categories, custom labels,
                                    and powerful search capabilities.
                                </p>
                            </div>

                            <div class="feature-card">
                                <div class="feature-icon"><svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                        stroke="currentColor" stroke-width="2">
                                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                                        <circle cx="9" cy="7" r="4" />
                                    </svg></div>
                                <h3 class="feature-title">Author Management</h3>
                                <p class="feature-text">
                                    Track authors with biographies, nationalities, and browse
                                    all books by each author.
                                </p>
                            </div>

                            <div class="feature-card">
                                <div class="feature-icon"><svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                        stroke="currentColor" stroke-width="2">
                                        <path
                                            d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z" />
                                        <path d="m3.3 7 8.7 5 8.7-5" />
                                        <path d="M12 22V12" />
                                    </svg></div>
                                <h3 class="feature-title">Physical Inventory</h3>
                                <p class="feature-text">
                                    Track physical book copies, locations, and conditions
                                    alongside your digital collection.
                                </p>
                            </div>

                            <div class="feature-card">
                                <div class="feature-icon"><svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                        stroke="currentColor" stroke-width="2">
                                        <path d="M3 3v18h18" />
                                        <path d="m19 9-5 5-4-4-3 3" />
                                    </svg></div>
                                <h3 class="feature-title">Reading Progress</h3>
                                <p class="feature-text">
                                    Track your reading progress across all books and pick
                                    up right where you left off.
                                </p>
                            </div>

                            <div class="feature-card">
                                <div class="feature-icon"><svg width="32" height="32" viewBox="0 0 24 24" fill="none"
                                        stroke="currentColor" stroke-width="2">
                                        <polygon
                                            points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" />
                                    </svg></div>
                                <h3 class="feature-title">Favorites & Lists</h3>
                                <p class="feature-text">
                                    Mark favorites, create reading lists, and quickly access
                                    your most-loved books.
                                </p>
                            </div>
                        </div>
                    </div>
                </section>

                <section class="cta-section">
                    <div class="container">
                        <h2 class="cta-title">Ready to organize your library?</h2>
                        <p class="cta-text">Start adding books and experience the joy of a well-organized collection.
                        </p>
                        <a href="${pageContext.request.contextPath}/book/new" class="btn btn-primary btn-lg">
                            Add Your First Book
                        </a>
                    </div>
                </section>

                <%@ include file="/WEB-INF/views/fragments/footer.jsp" %>

                    <script src="${pageContext.request.contextPath}/static/js/main.js"></script>
                    <script>
                        window.contextPath = '${pageContext.request.contextPath}';
                    </script>
        </body>

        </html>