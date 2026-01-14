<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Reading:
                <c:out value="${book.title}" /> - Bibliotheca
            </title>

            <!-- EPUB.js -->
            <script src="https://cdnjs.cloudflare.com/ajax/libs/jszip/3.10.1/jszip.min.js"></script>
            <script src="https://cdnjs.cloudflare.com/ajax/libs/epub.js/0.3.93/epub.min.js"></script>

            <style>
                :root {
                    --reader-bg: #f5f5f5;
                    --reader-bg-dark: #1a1a2e;
                    --toolbar-bg: #1a1a2e;
                    --toolbar-text: #ffffff;
                    --text-color: #333;
                    --text-color-dark: #e0e0e0;
                }

                * {
                    margin: 0;
                    padding: 0;
                    box-sizing: border-box;
                }

                body {
                    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                    overflow: hidden;
                }

                body.theme-light {
                    background: var(--reader-bg);
                    color: var(--text-color);
                }

                body.theme-dark {
                    background: var(--reader-bg-dark);
                    color: var(--text-color-dark);
                }

                body.theme-sepia {
                    background: #f4ecd8;
                    color: #5b4636;
                }

                .reader-container {
                    display: flex;
                    flex-direction: column;
                    height: 100vh;
                }

                .reader-toolbar {
                    background: var(--toolbar-bg);
                    color: var(--toolbar-text);
                    padding: 0.75rem 1rem;
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    z-index: 100;
                }

                .toolbar-section {
                    display: flex;
                    align-items: center;
                    gap: 0.75rem;
                }

                .toolbar-title {
                    font-size: 1rem;
                    font-weight: 500;
                    max-width: 300px;
                    overflow: hidden;
                    text-overflow: ellipsis;
                    white-space: nowrap;
                }

                .btn-toolbar {
                    background: rgba(255, 255, 255, 0.1);
                    border: none;
                    color: white;
                    padding: 0.5rem 0.75rem;
                    border-radius: 4px;
                    cursor: pointer;
                    font-size: 0.875rem;
                    transition: background 0.2s;
                }

                .btn-toolbar:hover {
                    background: rgba(255, 255, 255, 0.2);
                }

                .epub-viewer {
                    flex: 1;
                    position: relative;
                }

                #viewer {
                    width: 100%;
                    height: 100%;
                }

                .nav-arrow {
                    position: absolute;
                    top: 50%;
                    transform: translateY(-50%);
                    background: rgba(0, 0, 0, 0.3);
                    color: white;
                    border: none;
                    padding: 2rem 1rem;
                    cursor: pointer;
                    font-size: 1.5rem;
                    opacity: 0;
                    transition: opacity 0.3s;
                    z-index: 10;
                }

                .epub-viewer:hover .nav-arrow {
                    opacity: 1;
                }

                .nav-arrow:hover {
                    background: rgba(0, 0, 0, 0.5);
                }

                .nav-prev {
                    left: 0;
                    border-radius: 0 8px 8px 0;
                }

                .nav-next {
                    right: 0;
                    border-radius: 8px 0 0 8px;
                }

                .progress-bar {
                    height: 4px;
                    background: rgba(0, 0, 0, 0.1);
                }

                .progress-fill {
                    height: 100%;
                    background: #3b82f6;
                    transition: width 0.3s;
                    width: 0%;
                }

                .loading-overlay {
                    position: fixed;
                    inset: 0;
                    background: rgba(0, 0, 0, 0.8);
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    z-index: 1000;
                }

                .loading-spinner {
                    width: 50px;
                    height: 50px;
                    border: 4px solid rgba(255, 255, 255, 0.2);
                    border-top-color: white;
                    border-radius: 50%;
                    animation: spin 1s linear infinite;
                }

                @keyframes spin {
                    to {
                        transform: rotate(360deg);
                    }
                }

                .back-link {
                    color: white;
                    text-decoration: none;
                    font-size: 1.25rem;
                }

                /* TOC Sidebar */
                .toc-sidebar {
                    position: fixed;
                    left: -320px;
                    top: 0;
                    bottom: 0;
                    width: 320px;
                    background: white;
                    box-shadow: 2px 0 10px rgba(0, 0, 0, 0.2);
                    transition: left 0.3s;
                    z-index: 200;
                    overflow-y: auto;
                }

                .toc-sidebar.open {
                    left: 0;
                }

                .theme-dark .toc-sidebar {
                    background: #2a2a3e;
                    color: white;
                }

                .toc-header {
                    padding: 1rem;
                    border-bottom: 1px solid rgba(0, 0, 0, 0.1);
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                }

                .toc-list {
                    list-style: none;
                    padding: 0;
                }

                .toc-item {
                    border-bottom: 1px solid rgba(0, 0, 0, 0.05);
                }

                .toc-link {
                    display: block;
                    padding: 0.75rem 1rem;
                    color: inherit;
                    text-decoration: none;
                    transition: background 0.2s;
                }

                .toc-link:hover {
                    background: rgba(0, 0, 0, 0.05);
                }

                .toc-overlay {
                    position: fixed;
                    inset: 0;
                    background: rgba(0, 0, 0, 0.5);
                    z-index: 150;
                    display: none;
                }

                .toc-overlay.open {
                    display: block;
                }

                /* Settings dropdown */
                .settings-dropdown {
                    position: absolute;
                    top: 100%;
                    right: 0;
                    background: white;
                    border-radius: 8px;
                    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.2);
                    padding: 1rem;
                    min-width: 200px;
                    display: none;
                    z-index: 100;
                }

                .settings-dropdown.open {
                    display: block;
                }

                .settings-group {
                    margin-bottom: 1rem;
                }

                .settings-label {
                    font-size: 0.75rem;
                    text-transform: uppercase;
                    color: #666;
                    margin-bottom: 0.5rem;
                    display: block;
                }

                .theme-buttons {
                    display: flex;
                    gap: 0.5rem;
                }

                .theme-btn {
                    width: 32px;
                    height: 32px;
                    border-radius: 50%;
                    border: 2px solid transparent;
                    cursor: pointer;
                }

                .theme-btn.active {
                    border-color: #3b82f6;
                }

                .theme-btn-light {
                    background: #f5f5f5;
                }

                .theme-btn-dark {
                    background: #1a1a2e;
                }

                .theme-btn-sepia {
                    background: #f4ecd8;
                }

                .font-size-control {
                    display: flex;
                    align-items: center;
                    gap: 0.5rem;
                }

                .font-size-btn {
                    width: 32px;
                    height: 32px;
                    border: 1px solid #ddd;
                    background: white;
                    border-radius: 4px;
                    cursor: pointer;
                }

                .font-size-value {
                    flex: 1;
                    text-align: center;
                }
            </style>
        </head>

        <body class="theme-light">
            <div class="reader-container">
                <!-- Toolbar -->
                <div class="reader-toolbar">
                    <div class="toolbar-section">
                        <a href="${pageContext.request.contextPath}/book/${book.id}" class="back-link"
                            title="Back to book">
                            ←
                        </a>
                        <button type="button" class="btn-toolbar" id="tocBtn" title="Table of Contents">
                            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round">
                                <line x1="3" y1="12" x2="21" y2="12"></line>
                                <line x1="3" y1="6" x2="21" y2="6"></line>
                                <line x1="3" y1="18" x2="21" y2="18"></line>
                            </svg>
                        </button>
                        <span class="toolbar-title">
                            <c:out value="${book.title}" />
                        </span>
                    </div>

                    <div class="toolbar-section">
                        <span id="locationInfo">Loading...</span>
                    </div>

                    <div class="toolbar-section" style="position: relative;">
                        <button type="button" class="btn-toolbar" id="settingsBtn" title="Settings">
                            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round">
                                <circle cx="12" cy="12" r="3"></circle>
                                <path
                                    d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z">
                                </path>
                            </svg>
                        </button>
                        <button type="button" class="btn-toolbar" id="fullscreenBtn" title="Fullscreen">
                            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round">
                                <polyline points="15 3 21 3 21 9"></polyline>
                                <polyline points="9 21 3 21 3 15"></polyline>
                                <line x1="21" y1="3" x2="14" y2="10"></line>
                                <line x1="3" y1="21" x2="10" y2="14"></line>
                            </svg>
                        </button>

                        <!-- Settings Dropdown -->
                        <div class="settings-dropdown" id="settingsDropdown">
                            <div class="settings-group">
                                <span class="settings-label">Theme</span>
                                <div class="theme-buttons">
                                    <button class="theme-btn theme-btn-light active" data-theme="light"
                                        title="Light"></button>
                                    <button class="theme-btn theme-btn-dark" data-theme="dark" title="Dark"></button>
                                    <button class="theme-btn theme-btn-sepia" data-theme="sepia" title="Sepia"></button>
                                </div>
                            </div>
                            <div class="settings-group">
                                <span class="settings-label">Font Size</span>
                                <div class="font-size-control">
                                    <button class="font-size-btn" id="fontSizeDown">A−</button>
                                    <span class="font-size-value" id="fontSizeValue">100%</span>
                                    <button class="font-size-btn" id="fontSizeUp">A+</button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- EPUB Viewer -->
                <div class="epub-viewer">
                    <div id="viewer"></div>
                    <button class="nav-arrow nav-prev" id="prevBtn">‹</button>
                    <button class="nav-arrow nav-next" id="nextBtn">›</button>
                </div>

                <!-- Progress Bar -->
                <div class="progress-bar">
                    <div class="progress-fill" id="progressFill"></div>
                </div>
            </div>

            <!-- TOC Sidebar -->
            <div class="toc-overlay" id="tocOverlay"></div>
            <div class="toc-sidebar" id="tocSidebar">
                <div class="toc-header">
                    <h3>Table of Contents</h3>
                    <button class="btn-toolbar" id="closeToc">×</button>
                </div>
                <ul class="toc-list" id="tocList"></ul>
            </div>

            <!-- Loading Overlay -->
            <div class="loading-overlay" id="loadingOverlay">
                <div class="loading-spinner"></div>
            </div>

            <script>
                const bookId = '${book.id}';
                const epubUrl = '${pageContext.request.contextPath}/read/${book.id}/file';
                const contextPath = '${pageContext.request.contextPath}';

                let book = null;
                let rendition = null;
                let fontSize = 100;

                // Initialize EPUB
                book = ePub(epubUrl);

                rendition = book.renderTo("viewer", {
                    width: "100%",
                    height: "100%",
                    spread: "auto"
                });

                // Display book
                rendition.display().then(function () {
                    document.getElementById('loadingOverlay').style.display = 'none';
                });

                // Navigation
                document.getElementById('prevBtn').addEventListener('click', function () {
                    rendition.prev();
                });

                document.getElementById('nextBtn').addEventListener('click', function () {
                    rendition.next();
                });

                // Keyboard navigation
                document.addEventListener('keydown', function (e) {
                    switch (e.key) {
                        case 'ArrowLeft':
                            rendition.prev();
                            break;
                        case 'ArrowRight':
                            rendition.next();
                            break;
                    }
                });

                // Update location info
                rendition.on('relocated', function (location) {
                    const progress = book.locations.percentageFromCfi(location.start.cfi);
                    document.getElementById('progressFill').style.width = (progress * 100) + '%';
                    document.getElementById('locationInfo').textContent =
                        Math.round(progress * 100) + '% • ' + (location.start.displayed.page || 1) + ' of ' + (location.start.displayed.total || '?');

                    // Save progress
                    saveProgress(location.start.cfi, progress);
                });

                // Generate locations for percentage
                book.ready.then(function () {
                    return book.locations.generate(1600);
                });

                // Table of Contents
                book.loaded.navigation.then(function (toc) {
                    const tocList = document.getElementById('tocList');
                    toc.forEach(function (chapter) {
                        const li = document.createElement('li');
                        li.className = 'toc-item';
                        const a = document.createElement('a');
                        a.className = 'toc-link';
                        a.textContent = chapter.label;
                        a.href = '#';
                        a.onclick = function (e) {
                            e.preventDefault();
                            rendition.display(chapter.href);
                            closeToc();
                        };
                        li.appendChild(a);
                        tocList.appendChild(li);
                    });
                });

                // TOC toggle
                function openToc() {
                    document.getElementById('tocSidebar').classList.add('open');
                    document.getElementById('tocOverlay').classList.add('open');
                }

                function closeToc() {
                    document.getElementById('tocSidebar').classList.remove('open');
                    document.getElementById('tocOverlay').classList.remove('open');
                }

                document.getElementById('tocBtn').addEventListener('click', openToc);
                document.getElementById('closeToc').addEventListener('click', closeToc);
                document.getElementById('tocOverlay').addEventListener('click', closeToc);

                // Settings
                document.getElementById('settingsBtn').addEventListener('click', function () {
                    document.getElementById('settingsDropdown').classList.toggle('open');
                });

                // Theme
                document.querySelectorAll('.theme-btn').forEach(function (btn) {
                    btn.addEventListener('click', function () {
                        const theme = this.dataset.theme;
                        document.body.className = 'theme-' + theme;
                        document.querySelectorAll('.theme-btn').forEach(b => b.classList.remove('active'));
                        this.classList.add('active');

                        // Apply to EPUB content
                        const styles = {
                            light: { body: { background: '#fff', color: '#333' } },
                            dark: { body: { background: '#1a1a2e', color: '#e0e0e0' } },
                            sepia: { body: { background: '#f4ecd8', color: '#5b4636' } }
                        };
                        rendition.themes.override('background', styles[theme].body.background);
                        rendition.themes.override('color', styles[theme].body.color);
                    });
                });

                // Font size
                document.getElementById('fontSizeUp').addEventListener('click', function () {
                    fontSize = Math.min(fontSize + 10, 200);
                    updateFontSize();
                });

                document.getElementById('fontSizeDown').addEventListener('click', function () {
                    fontSize = Math.max(fontSize - 10, 50);
                    updateFontSize();
                });

                function updateFontSize() {
                    document.getElementById('fontSizeValue').textContent = fontSize + '%';
                    rendition.themes.fontSize(fontSize + '%');
                }

                // Fullscreen
                document.getElementById('fullscreenBtn').addEventListener('click', function () {
                    if (!document.fullscreenElement) {
                        document.documentElement.requestFullscreen();
                    } else {
                        document.exitFullscreen();
                    }
                });

                // Save progress
                let saveTimeout = null;
                function saveProgress(cfi, percentage) {
                    clearTimeout(saveTimeout);
                    saveTimeout = setTimeout(function () {
                        const page = Math.round(percentage * ${ book.pageCount != null ? book.pageCount : 100 });
                        fetch(contextPath + '/read/' + bookId + '/progress', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/x-www-form-urlencoded',
                                'X-Requested-With': 'XMLHttpRequest'
                            },
                            body: 'page=' + page
                        });
                    }, 2000);
                }

                // Close settings when clicking outside
                document.addEventListener('click', function (e) {
                    const dropdown = document.getElementById('settingsDropdown');
                    const settingsBtn = document.getElementById('settingsBtn');
                    if (!dropdown.contains(e.target) && e.target !== settingsBtn) {
                        dropdown.classList.remove('open');
                    }
                });
            </script>
        </body>

        </html>