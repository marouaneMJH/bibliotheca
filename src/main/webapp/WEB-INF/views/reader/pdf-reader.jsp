<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <!DOCTYPE html>
        <html lang="en" data-theme="light">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Reading:
                <c:out value="${book.title}" /> - Bibliotheca
            </title>

            <!-- PDF.js -->
            <script src="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js"></script>
            <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/reader.css">

            <style>
                :root {
                    --reader-bg: #525659;
                    --toolbar-bg: #1a1a2e;
                    --toolbar-text: #ffffff;
                }

                * {
                    margin: 0;
                    padding: 0;
                    box-sizing: border-box;
                }

                body {
                    background: var(--reader-bg);
                    overflow: hidden;
                    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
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
                    gap: 1rem;
                    z-index: 100;
                }

                .toolbar-left,
                .toolbar-center,
                .toolbar-right {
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

                .btn-toolbar:disabled {
                    opacity: 0.5;
                    cursor: not-allowed;
                }

                .page-nav {
                    display: flex;
                    align-items: center;
                    gap: 0.5rem;
                }

                .page-input {
                    width: 60px;
                    padding: 0.375rem 0.5rem;
                    border: 1px solid rgba(255, 255, 255, 0.3);
                    border-radius: 4px;
                    background: rgba(255, 255, 255, 0.1);
                    color: white;
                    text-align: center;
                    font-size: 0.875rem;
                }

                .page-total {
                    font-size: 0.875rem;
                    opacity: 0.8;
                }

                .zoom-controls {
                    display: flex;
                    align-items: center;
                    gap: 0.25rem;
                }

                .zoom-value {
                    min-width: 60px;
                    text-align: center;
                    font-size: 0.875rem;
                }

                .pdf-viewer {
                    flex: 1;
                    overflow: auto;
                    display: flex;
                    justify-content: center;
                    padding: 1rem;
                }

                #pdfCanvas {
                    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
                    max-width: 100%;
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

                .progress-bar {
                    position: fixed;
                    bottom: 0;
                    left: 0;
                    right: 0;
                    height: 4px;
                    background: rgba(255, 255, 255, 0.2);
                }

                .progress-fill {
                    height: 100%;
                    background: #3b82f6;
                    transition: width 0.3s;
                }

                .back-link {
                    color: white;
                    text-decoration: none;
                    font-size: 1.25rem;
                }
            </style>
        </head>

        <body>
            <div class="reader-container">
                <!-- Toolbar -->
                <div class="reader-toolbar">
                    <div class="toolbar-left">
                        <a href="${pageContext.request.contextPath}/book/${book.id}" class="back-link"
                            title="Back to book">
                            ←
                        </a>
                        <span class="toolbar-title">
                            <c:out value="${book.title}" />
                        </span>
                    </div>

                    <div class="toolbar-center">
                        <div class="page-nav">
                            <button type="button" class="btn-toolbar" id="prevPage" title="Previous page">
                                ◀
                            </button>
                            <input type="number" class="page-input" id="pageInput" min="1"
                                value="${book.currentPage > 0 ? book.currentPage : 1}">
                            <span class="page-total">/ <span id="pageCount">--</span></span>
                            <button type="button" class="btn-toolbar" id="nextPage" title="Next page">
                                ▶
                            </button>
                        </div>
                    </div>

                    <div class="toolbar-right">
                        <div class="zoom-controls">
                            <button type="button" class="btn-toolbar" id="zoomOut" title="Zoom out">
                                −
                            </button>
                            <span class="zoom-value" id="zoomValue">100%</span>
                            <button type="button" class="btn-toolbar" id="zoomIn" title="Zoom in">
                                +
                            </button>
                            <button type="button" class="btn-toolbar" id="fitPage" title="Fit to page">
                                ⊡
                            </button>
                        </div>

                        <button type="button" class="btn-toolbar" id="fullscreen" title="Fullscreen">
                            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24"
                                fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                stroke-linejoin="round">
                                <polyline points="15 3 21 3 21 9"></polyline>
                                <polyline points="9 21 3 21 3 15"></polyline>
                                <line x1="21" y1="3" x2="14" y2="10"></line>
                                <line x1="3" y1="21" x2="10" y2="14"></line>
                            </svg>
                        </button>
                    </div>
                </div>

                <!-- PDF Viewer -->
                <div class="pdf-viewer" id="pdfViewer">
                    <canvas id="pdfCanvas"></canvas>
                </div>

                <!-- Reading Progress -->
                <div class="progress-bar">
                    <div class="progress-fill" id="progressFill"></div>
                </div>
            </div>

            <!-- Loading Overlay -->
            <div class="loading-overlay" id="loadingOverlay">
                <div class="loading-spinner"></div>
            </div>

            <script>
                // PDF.js configuration
                pdfjsLib.GlobalWorkerOptions.workerSrc = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js';

                const bookId = '${book.id}';
                const pdfUrl = '${pageContext.request.contextPath}/read/${book.id}/file';
                const contextPath = '${pageContext.request.contextPath}';

                let pdfDoc = null;
                let pageNum = ${ book.currentPage > 0 ? book.currentPage : 1};
                let pageRendering = false;
                let pageNumPending = null;
                let scale = 1.0;

                const canvas = document.getElementById('pdfCanvas');
                const ctx = canvas.getContext('2d');
                const pageInput = document.getElementById('pageInput');
                const pageCountSpan = document.getElementById('pageCount');
                const zoomValue = document.getElementById('zoomValue');
                const progressFill = document.getElementById('progressFill');
                const loadingOverlay = document.getElementById('loadingOverlay');

                /**
                 * Renders the specified page.
                 */
                function renderPage(num) {
                    pageRendering = true;

                    pdfDoc.getPage(num).then(function (page) {
                        const viewport = page.getViewport({ scale: scale });
                        canvas.height = viewport.height;
                        canvas.width = viewport.width;

                        const renderContext = {
                            canvasContext: ctx,
                            viewport: viewport
                        };

                        const renderTask = page.render(renderContext);

                        renderTask.promise.then(function () {
                            pageRendering = false;
                            if (pageNumPending !== null) {
                                renderPage(pageNumPending);
                                pageNumPending = null;
                            }

                            // Update UI
                            pageInput.value = num;
                            updateProgress();
                            saveProgress(num);
                        });
                    });
                }

                /**
                 * Queues page rendering if busy.
                 */
                function queueRenderPage(num) {
                    if (pageRendering) {
                        pageNumPending = num;
                    } else {
                        renderPage(num);
                    }
                }

                /**
                 * Go to previous page.
                 */
                function onPrevPage() {
                    if (pageNum <= 1) return;
                    pageNum--;
                    queueRenderPage(pageNum);
                }

                /**
                 * Go to next page.
                 */
                function onNextPage() {
                    if (pageNum >= pdfDoc.numPages) return;
                    pageNum++;
                    queueRenderPage(pageNum);
                }

                /**
                 * Go to specific page.
                 */
                function goToPage(num) {
                    num = parseInt(num);
                    if (num >= 1 && num <= pdfDoc.numPages) {
                        pageNum = num;
                        queueRenderPage(pageNum);
                    } else {
                        pageInput.value = pageNum;
                    }
                }

                /**
                 * Zoom functions.
                 */
                function zoomIn() {
                    scale = Math.min(scale + 0.25, 3.0);
                    updateZoom();
                }

                function zoomOut() {
                    scale = Math.max(scale - 0.25, 0.5);
                    updateZoom();
                }

                function fitToPage() {
                    const viewer = document.getElementById('pdfViewer');
                    pdfDoc.getPage(pageNum).then(function (page) {
                        const viewport = page.getViewport({ scale: 1.0 });
                        const scaleX = (viewer.clientWidth - 40) / viewport.width;
                        const scaleY = (viewer.clientHeight - 40) / viewport.height;
                        scale = Math.min(scaleX, scaleY, 2.0);
                        updateZoom();
                    });
                }

                function updateZoom() {
                    zoomValue.textContent = Math.round(scale * 100) + '%';
                    queueRenderPage(pageNum);
                }

                /**
                 * Update progress bar.
                 */
                function updateProgress() {
                    const progress = (pageNum / pdfDoc.numPages) * 100;
                    progressFill.style.width = progress + '%';
                }

                /**
                 * Save reading progress to server.
                 */
                let saveTimeout = null;
                function saveProgress(page) {
                    clearTimeout(saveTimeout);
                    saveTimeout = setTimeout(function () {
                        fetch(contextPath + '/read/' + bookId + '/progress', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/x-www-form-urlencoded',
                                'X-Requested-With': 'XMLHttpRequest'
                            },
                            body: 'page=' + page
                        });
                    }, 1000);
                }

                /**
                 * Toggle fullscreen.
                 */
                function toggleFullscreen() {
                    if (!document.fullscreenElement) {
                        document.documentElement.requestFullscreen();
                    } else {
                        document.exitFullscreen();
                    }
                }

                // Event listeners
                document.getElementById('prevPage').addEventListener('click', onPrevPage);
                document.getElementById('nextPage').addEventListener('click', onNextPage);
                document.getElementById('zoomIn').addEventListener('click', zoomIn);
                document.getElementById('zoomOut').addEventListener('click', zoomOut);
                document.getElementById('fitPage').addEventListener('click', fitToPage);
                document.getElementById('fullscreen').addEventListener('click', toggleFullscreen);

                pageInput.addEventListener('change', function () {
                    goToPage(this.value);
                });

                // Keyboard navigation
                document.addEventListener('keydown', function (e) {
                    switch (e.key) {
                        case 'ArrowLeft':
                        case 'PageUp':
                            onPrevPage();
                            break;
                        case 'ArrowRight':
                        case 'PageDown':
                        case ' ':
                            onNextPage();
                            e.preventDefault();
                            break;
                        case '+':
                        case '=':
                            zoomIn();
                            break;
                        case '-':
                            zoomOut();
                            break;
                        case 'f':
                            toggleFullscreen();
                            break;
                    }
                });

                // Load PDF
                pdfjsLib.getDocument(pdfUrl).promise.then(function (pdfDoc_) {
                    pdfDoc = pdfDoc_;
                    pageCountSpan.textContent = pdfDoc.numPages;

                    // Validate initial page
                    if (pageNum > pdfDoc.numPages) pageNum = 1;

                    loadingOverlay.style.display = 'none';
                    fitToPage();
                }).catch(function (error) {
                    console.error('Error loading PDF:', error);
                    loadingOverlay.innerHTML = '<div style="color: white; text-align: center;"><h2>Error loading PDF</h2><p>' + error.message + '</p><a href="' + contextPath + '/book/' + bookId + '" style="color: #3b82f6;">Back to book</a></div>';
                });
            </script>
        </body>

        </html>