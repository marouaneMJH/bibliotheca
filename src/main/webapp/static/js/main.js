/**
 * BIBLIOTHECA - Main JavaScript
 * Personal Library Management Application
 */

(function () {
    "use strict";

    // ============================================
    // Configuration
    // ============================================

    const CONFIG = {
        debounceDelay: 300,
        toastDuration: 4000,
        animationDuration: 200,
    };

    // ============================================
    // Utilities
    // ============================================

    /**
     * Debounce function to limit execution rate
     */
    function debounce(func, wait) {
        let timeout;
        return function executedFunction(...args) {
            const later = () => {
                clearTimeout(timeout);
                func(...args);
            };
            clearTimeout(timeout);
            timeout = setTimeout(later, wait);
        };
    }

    /**
     * Throttle function to limit execution rate
     */
    function throttle(func, limit) {
        let inThrottle;
        return function (...args) {
            if (!inThrottle) {
                func.apply(this, args);
                inThrottle = true;
                setTimeout(() => (inThrottle = false), limit);
            }
        };
    }

    /**
     * Format file size
     */
    function formatFileSize(bytes) {
        if (bytes === 0) return "0 Bytes";
        const k = 1024;
        const sizes = ["Bytes", "KB", "MB", "GB"];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + " " + sizes[i];
    }

    /**
     * Get cookie value
     */
    function getCookie(name) {
        const value = `; ${document.cookie}`;
        const parts = value.split(`; ${name}=`);
        if (parts.length === 2) return parts.pop().split(";").shift();
        return null;
    }

    /**
     * Set cookie
     */
    function setCookie(name, value, days = 365) {
        const expires = new Date(Date.now() + days * 864e5).toUTCString();
        document.cookie = `${name}=${value}; expires=${expires}; path=/; SameSite=Lax`;
    }

    // ============================================
    // Theme Management
    // ============================================

    const Theme = {
        STORAGE_KEY: "bibliotheca-theme",

        init() {
            const savedTheme =
                localStorage.getItem(this.STORAGE_KEY) || "light";
            this.apply(savedTheme);
            this.bindToggle();
        },

        apply(theme) {
            document.documentElement.setAttribute("data-theme", theme);
            localStorage.setItem(this.STORAGE_KEY, theme);

            // Update toggle button icon
            const toggle = document.querySelector(".theme-toggle");
            if (toggle) {
                toggle.innerHTML = theme === "dark" ? "Light" : "Dark";
                toggle.setAttribute(
                    "aria-label",
                    `Switch to ${theme === "dark" ? "light" : "dark"} mode`
                );
            }
        },

        toggle() {
            const current =
                document.documentElement.getAttribute("data-theme") || "light";
            const next = current === "dark" ? "light" : "dark";
            this.apply(next);
        },

        bindToggle() {
            const toggle = document.querySelector(".theme-toggle");
            if (toggle) {
                toggle.addEventListener("click", () => this.toggle());
            }
        },
    };

    // ============================================
    // Toast Notifications
    // ============================================

    const Toast = {
        container: null,

        init() {
            this.container = document.createElement("div");
            this.container.className = "toast-container";
            this.container.style.cssText = `
                position: fixed;
                bottom: 20px;
                right: 20px;
                z-index: 9999;
                display: flex;
                flex-direction: column;
                gap: 10px;
            `;
            document.body.appendChild(this.container);
        },

        show(message, type = "info") {
            if (!this.container) this.init();

            const toast = document.createElement("div");
            toast.className = `toast toast-${type}`;
            toast.style.cssText = `
                padding: 12px 20px;
                border-radius: 8px;
                background: ${
                    type === "success"
                        ? "#16a34a"
                        : type === "danger"
                        ? "#dc2626"
                        : type === "warning"
                        ? "#ca8a04"
                        : "#0891b2"
                };
                color: white;
                font-size: 14px;
                box-shadow: 0 4px 12px rgba(0,0,0,0.15);
                display: flex;
                align-items: center;
                gap: 10px;
                animation: slideIn 0.2s ease;
                cursor: pointer;
            `;

            toast.innerHTML = `
                <span>${message}</span>
                <button style="background: none; border: none; color: white; cursor: pointer; opacity: 0.7; font-size: 18px;">&times;</button>
            `;

            toast
                .querySelector("button")
                .addEventListener("click", () => this.dismiss(toast));
            toast.addEventListener("click", () => this.dismiss(toast));

            this.container.appendChild(toast);

            setTimeout(() => this.dismiss(toast), CONFIG.toastDuration);
        },

        dismiss(toast) {
            if (!toast.parentNode) return;
            toast.style.animation = "slideOut 0.2s ease";
            setTimeout(() => toast.remove(), 200);
        },

        success(message) {
            this.show(message, "success");
        },
        error(message) {
            this.show(message, "danger");
        },
        warning(message) {
            this.show(message, "warning");
        },
        info(message) {
            this.show(message, "info");
        },
    };

    // Add toast animations
    const style = document.createElement("style");
    style.textContent = `
        @keyframes slideIn {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
        @keyframes slideOut {
            from { transform: translateX(0); opacity: 1; }
            to { transform: translateX(100%); opacity: 0; }
        }
    `;
    document.head.appendChild(style);

    // ============================================
    // Alert Dismissal
    // ============================================

    function initAlertDismissal() {
        document.querySelectorAll(".alert-close").forEach((btn) => {
            btn.addEventListener("click", function () {
                const alert = this.closest(".alert");
                if (alert) {
                    alert.style.animation = "fadeOut 0.2s ease";
                    setTimeout(() => alert.remove(), 200);
                }
            });
        });
    }

    // ============================================
    // Dropdowns
    // ============================================

    function initDropdowns() {
        document.querySelectorAll(".dropdown").forEach((dropdown) => {
            const trigger = dropdown.querySelector("[data-dropdown-trigger]");

            if (trigger) {
                trigger.addEventListener("click", (e) => {
                    e.stopPropagation();

                    // Close other dropdowns
                    document.querySelectorAll(".dropdown.open").forEach((d) => {
                        if (d !== dropdown) d.classList.remove("open");
                    });

                    dropdown.classList.toggle("open");
                });
            }
        });

        // Close dropdowns when clicking outside
        document.addEventListener("click", () => {
            document.querySelectorAll(".dropdown.open").forEach((d) => {
                d.classList.remove("open");
            });
        });
    }

    // ============================================
    // Modals
    // ============================================

    const Modal = {
        open(modalId) {
            const modal = document.getElementById(modalId);
            if (modal) {
                modal.classList.add("open");
                document.body.style.overflow = "hidden";

                // Focus first focusable element
                const focusable = modal.querySelector(
                    "input, button, textarea, select"
                );
                if (focusable) focusable.focus();
            }
        },

        close(modal) {
            if (typeof modal === "string") {
                modal = document.getElementById(modal);
            }
            if (modal) {
                modal.classList.remove("open");
                document.body.style.overflow = "";
            }
        },

        init() {
            // Open modal triggers
            document
                .querySelectorAll("[data-modal-open]")
                .forEach((trigger) => {
                    trigger.addEventListener("click", () => {
                        this.open(trigger.dataset.modalOpen);
                    });
                });

            // Close modal triggers
            document
                .querySelectorAll("[data-modal-close]")
                .forEach((trigger) => {
                    trigger.addEventListener("click", () => {
                        const modal = trigger.closest(".modal-overlay");
                        if (modal) this.close(modal);
                    });
                });

            // Close on overlay click
            document.querySelectorAll(".modal-overlay").forEach((overlay) => {
                overlay.addEventListener("click", (e) => {
                    if (e.target === overlay) this.close(overlay);
                });
            });

            // Close on escape
            document.addEventListener("keydown", (e) => {
                if (e.key === "Escape") {
                    const openModal = document.querySelector(
                        ".modal-overlay.open"
                    );
                    if (openModal) this.close(openModal);
                }
            });
        },
    };

    // ============================================
    // File Upload
    // ============================================

    function initFileUpload() {
        document.querySelectorAll(".file-upload").forEach((upload) => {
            const input = upload.querySelector(".file-upload-input");
            const label = upload.querySelector(".file-upload-label");
            const preview = upload.querySelector(".file-preview");

            if (!input || !label) return;

            // Drag and drop
            ["dragenter", "dragover", "dragleave", "drop"].forEach(
                (eventName) => {
                    label.addEventListener(eventName, (e) => {
                        e.preventDefault();
                        e.stopPropagation();
                    });
                }
            );

            ["dragenter", "dragover"].forEach((eventName) => {
                label.addEventListener(eventName, () => {
                    label.classList.add("dragover");
                });
            });

            ["dragleave", "drop"].forEach((eventName) => {
                label.addEventListener(eventName, () => {
                    label.classList.remove("dragover");
                });
            });

            label.addEventListener("drop", (e) => {
                const files = e.dataTransfer.files;
                if (files.length) {
                    input.files = files;
                    updateFilePreview(upload, files[0]);
                }
            });

            // File selection
            input.addEventListener("change", () => {
                if (input.files.length) {
                    updateFilePreview(upload, input.files[0]);
                }
            });
        });
    }

    function updateFilePreview(upload, file) {
        let preview = upload.querySelector(".file-preview");

        if (!preview) {
            preview = document.createElement("div");
            preview.className = "file-preview";
            upload.appendChild(preview);
        }

        const icon = file.type.includes("pdf")
            ? "PDF"
            : file.type.includes("epub")
            ? "EPUB"
            : file.type.includes("image")
            ? "IMG"
            : "FILE";

        preview.innerHTML = `
            <span class="file-preview-icon">${icon}</span>
            <div class="file-preview-info">
                <div class="file-preview-name">${file.name}</div>
                <div class="file-preview-size">${formatFileSize(
                    file.size
                )}</div>
            </div>
            <button type="button" class="file-preview-remove" title="Remove">&times;</button>
        `;

        preview
            .querySelector(".file-preview-remove")
            .addEventListener("click", () => {
                const input = upload.querySelector(".file-upload-input");
                if (input) input.value = "";
                preview.remove();
            });
    }

    // ============================================
    // Favorite Toggle
    // ============================================

    function initFavoriteToggle() {
        document.querySelectorAll("[data-favorite-toggle]").forEach((btn) => {
            btn.addEventListener("click", async function (e) {
                e.preventDefault();
                e.stopPropagation();

                const bookId = this.dataset.favoriteToggle;
                const isFavorite = this.classList.contains("active");

                try {
                    const response = await fetch(
                        `${window.contextPath || ""}/book/${bookId}/favorite`,
                        {
                            method: "POST",
                            headers: {
                                "X-Requested-With": "XMLHttpRequest",
                            },
                        }
                    );

                    if (response.ok) {
                        this.classList.toggle("active");
                        this.innerHTML = `<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="${
                            this.classList.contains("active")
                                ? "currentColor"
                                : "none"
                        }" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path></svg>`;
                        Toast.success(
                            this.classList.contains("active")
                                ? "Added to favorites"
                                : "Removed from favorites"
                        );
                    }
                } catch (error) {
                    Toast.error("Failed to update favorite status");
                }
            });
        });
    }

    // ============================================
    // Search
    // ============================================

    function initSearch() {
        const searchInput = document.querySelector(".search-input");
        if (!searchInput) return;

        // Live search suggestions (if implemented)
        const debouncedSearch = debounce((query) => {
            if (query.length < 2) return;
            // Could implement autocomplete here
        }, CONFIG.debounceDelay);

        searchInput.addEventListener("input", (e) => {
            debouncedSearch(e.target.value);
        });

        // Search on enter
        searchInput.addEventListener("keydown", (e) => {
            if (e.key === "Enter") {
                const form = searchInput.closest("form");
                if (form) form.submit();
            }
        });
    }

    // ============================================
    // View Toggle (Grid/List)
    // ============================================

    function initViewToggle() {
        const toggleBtns = document.querySelectorAll(".view-toggle-btn");
        const bookGrid = document.querySelector(".book-grid");
        const bookList = document.querySelector(".book-list");

        toggleBtns.forEach((btn) => {
            btn.addEventListener("click", function () {
                const view = this.dataset.view;

                toggleBtns.forEach((b) => b.classList.remove("active"));
                this.classList.add("active");

                if (view === "grid") {
                    if (bookGrid) bookGrid.style.display = "";
                    if (bookList) bookList.style.display = "none";
                } else {
                    if (bookGrid) bookGrid.style.display = "none";
                    if (bookList) bookList.style.display = "";
                }

                setCookie("view-preference", view);
            });
        });
    }

    // ============================================
    // Category Tree Toggle
    // ============================================

    function initCategoryTree() {
        document.querySelectorAll(".category-toggle").forEach((toggle) => {
            toggle.addEventListener("click", function (e) {
                e.preventDefault();
                e.stopPropagation();

                const item = this.closest(".category-tree-item");
                const children = item.querySelector(".category-tree-children");

                if (children) {
                    this.classList.toggle("expanded");
                    children.style.display =
                        children.style.display === "none" ? "" : "none";
                }
            });
        });
    }

    // ============================================
    // Multi-Select Component
    // ============================================

    function initMultiSelect() {
        document.querySelectorAll(".multi-select").forEach((select) => {
            const trigger = select.querySelector(".multi-select-trigger");
            const input = select.querySelector(".multi-select-input");
            const dropdown = select.querySelector(".multi-select-dropdown");
            const hiddenInput = select.querySelector('input[type="hidden"]');
            const selectedValues = new Set();

            if (!trigger || !dropdown) return;

            // Toggle dropdown
            trigger.addEventListener("click", (e) => {
                if (e.target.closest(".multi-select-tag-remove")) return;
                select.classList.toggle("open");
                if (input) input.focus();
            });

            // Option selection
            dropdown
                .querySelectorAll(".multi-select-option")
                .forEach((option) => {
                    option.addEventListener("click", () => {
                        const value = option.dataset.value;
                        const label = option.textContent.trim();

                        if (selectedValues.has(value)) {
                            selectedValues.delete(value);
                            option.classList.remove("selected");
                            trigger
                                .querySelector(`[data-value="${value}"]`)
                                ?.remove();
                        } else {
                            selectedValues.add(value);
                            option.classList.add("selected");
                            addTag(trigger, value, label, selectedValues);
                        }

                        updateHiddenInput(hiddenInput, selectedValues);
                    });
                });

            // Filter options
            if (input) {
                input.addEventListener("input", () => {
                    const query = input.value.toLowerCase();
                    dropdown
                        .querySelectorAll(".multi-select-option")
                        .forEach((option) => {
                            const text = option.textContent.toLowerCase();
                            option.style.display = text.includes(query)
                                ? ""
                                : "none";
                        });
                });
            }

            // Close on outside click
            document.addEventListener("click", (e) => {
                if (!select.contains(e.target)) {
                    select.classList.remove("open");
                }
            });
        });
    }

    function addTag(trigger, value, label, selectedValues) {
        const tag = document.createElement("span");
        tag.className = "multi-select-tag";
        tag.dataset.value = value;
        tag.innerHTML = `
            ${label}
            <button type="button" class="multi-select-tag-remove">&times;</button>
        `;

        tag.querySelector(".multi-select-tag-remove").addEventListener(
            "click",
            (e) => {
                e.stopPropagation();
                selectedValues.delete(value);
                tag.remove();

                // Update option state
                const option = trigger
                    .closest(".multi-select")
                    .querySelector(`[data-value="${value}"]`);
                if (option) option.classList.remove("selected");
            }
        );

        const input = trigger.querySelector(".multi-select-input");
        if (input) {
            trigger.insertBefore(tag, input);
        } else {
            trigger.appendChild(tag);
        }
    }

    function updateHiddenInput(input, values) {
        if (input) {
            input.value = Array.from(values).join(",");
        }
    }

    // ============================================
    // Form Validation
    // ============================================

    function initFormValidation() {
        document.querySelectorAll("form[data-validate]").forEach((form) => {
            form.addEventListener("submit", function (e) {
                let isValid = true;

                // Required fields
                form.querySelectorAll("[required]").forEach((field) => {
                    const error = field.nextElementSibling;

                    if (!field.value.trim()) {
                        isValid = false;
                        field.classList.add("is-invalid");
                        if (error && error.classList.contains("form-error")) {
                            error.textContent = "This field is required";
                        }
                    } else {
                        field.classList.remove("is-invalid");
                        if (error && error.classList.contains("form-error")) {
                            error.textContent = "";
                        }
                    }
                });

                // Email validation
                form.querySelectorAll('input[type="email"]').forEach(
                    (field) => {
                        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                        if (field.value && !emailRegex.test(field.value)) {
                            isValid = false;
                            field.classList.add("is-invalid");
                        }
                    }
                );

                if (!isValid) {
                    e.preventDefault();
                    Toast.error("Please fill in all required fields");
                }
            });

            // Clear validation on input
            form.querySelectorAll("input, textarea, select").forEach(
                (field) => {
                    field.addEventListener("input", () => {
                        field.classList.remove("is-invalid");
                    });
                }
            );
        });
    }

    // ============================================
    // Confirm Delete
    // ============================================

    function initConfirmDelete() {
        document.querySelectorAll("[data-confirm]").forEach((element) => {
            element.addEventListener("click", function (e) {
                const message =
                    this.dataset.confirm ||
                    "Are you sure you want to delete this item?";

                if (!confirm(message)) {
                    e.preventDefault();
                }
            });
        });
    }

    // ============================================
    // Tabs
    // ============================================

    function initTabs() {
        document.querySelectorAll(".tabs").forEach((tabs) => {
            tabs.querySelectorAll(".tab-link").forEach((link) => {
                link.addEventListener("click", function (e) {
                    e.preventDefault();

                    const target = this.dataset.tab;

                    // Update active tab
                    tabs.querySelectorAll(".tab-link").forEach((l) =>
                        l.classList.remove("active")
                    );
                    this.classList.add("active");

                    // Show tab content
                    const container = tabs.parentElement;
                    container
                        .querySelectorAll(".tab-content")
                        .forEach((content) => {
                            content.classList.remove("active");
                        });

                    const targetContent = container.querySelector(`#${target}`);
                    if (targetContent) targetContent.classList.add("active");
                });
            });
        });
    }

    // ============================================
    // Lazy Loading Images
    // ============================================

    function initLazyLoading() {
        if ("IntersectionObserver" in window) {
            const observer = new IntersectionObserver((entries) => {
                entries.forEach((entry) => {
                    if (entry.isIntersecting) {
                        const img = entry.target;
                        if (img.dataset.src) {
                            img.src = img.dataset.src;
                            img.removeAttribute("data-src");
                        }
                        observer.unobserve(img);
                    }
                });
            });

            document.querySelectorAll("img[data-src]").forEach((img) => {
                observer.observe(img);
            });
        }
    }

    // ============================================
    // Keyboard Shortcuts
    // ============================================

    function initKeyboardShortcuts() {
        document.addEventListener("keydown", (e) => {
            // Focus search: Ctrl/Cmd + K
            if ((e.ctrlKey || e.metaKey) && e.key === "k") {
                e.preventDefault();
                const searchInput = document.querySelector(".search-input");
                if (searchInput) searchInput.focus();
            }

            // Add new book: Ctrl/Cmd + N
            if (
                (e.ctrlKey || e.metaKey) &&
                e.key === "n" &&
                !e.target.matches("input, textarea")
            ) {
                e.preventDefault();
                window.location.href = (window.contextPath || "") + "/book/new";
            }
        });
    }

    // ============================================
    // Scroll to Top
    // ============================================

    function initScrollToTop() {
        const btn = document.createElement("button");
        btn.className = "scroll-to-top";
        btn.innerHTML = "↑";
        btn.style.cssText = `
            position: fixed;
            bottom: 20px;
            right: 20px;
            width: 44px;
            height: 44px;
            border: none;
            border-radius: 50%;
            background: var(--color-primary);
            color: white;
            font-size: 18px;
            cursor: pointer;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s;
            z-index: 100;
            box-shadow: 0 2px 10px rgba(0,0,0,0.2);
        `;

        document.body.appendChild(btn);

        const scrollHandler = throttle(() => {
            if (window.scrollY > 300) {
                btn.style.opacity = "1";
                btn.style.visibility = "visible";
            } else {
                btn.style.opacity = "0";
                btn.style.visibility = "hidden";
            }
        }, 100);

        window.addEventListener("scroll", scrollHandler);

        btn.addEventListener("click", () => {
            window.scrollTo({ top: 0, behavior: "smooth" });
        });
    }

    // ============================================
    // Initialize Everything
    // ============================================

    function init() {
        Theme.init();
        initAlertDismissal();
        initDropdowns();
        Modal.init();
        initFileUpload();
        initFavoriteToggle();
        initSearch();
        initViewToggle();
        initCategoryTree();
        initMultiSelect();
        initFormValidation();
        initConfirmDelete();
        initTabs();
        initLazyLoading();
        initKeyboardShortcuts();
        initScrollToTop();

        // Initialize Toast (create container)
        Toast.init();
    }

    // Run on DOM ready
    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init);
    } else {
        init();
    }

    // Expose utilities globally
    window.Bibliotheca = {
        Toast,
        Modal,
        Theme,
    };
})();
