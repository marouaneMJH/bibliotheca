package com.bibliotheca.web.servlet;

import com.bibliotheca.service.exception.ServiceException;
import com.bibliotheca.service.exception.ValidationException;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.util.*;

/**
 * Base servlet providing common functionality for all application servlets.
 * Includes request parameter parsing, error handling, and JSP forwarding.
 */
public abstract class BaseServlet extends HttpServlet {

    protected final Logger logger = LoggerFactory.getLogger(getClass());

    protected static final int DEFAULT_PAGE_SIZE = 20;
    protected static final String JSP_BASE_PATH = "/WEB-INF/views/";

    /**
     * Forwards to a JSP view.
     *
     * @param request  HTTP request
     * @param response HTTP response
     * @param viewName View name (without .jsp extension)
     */
    protected void forward(HttpServletRequest request, HttpServletResponse response, String viewName)
            throws ServletException, IOException {
        String path = JSP_BASE_PATH + viewName + ".jsp";
        request.getRequestDispatcher(path).forward(request, response);
    }

    /**
     * Redirects to a URL.
     *
     * @param response HTTP response
     * @param url      Redirect URL
     */
    protected void redirect(HttpServletResponse response, String url) throws IOException {
        response.sendRedirect(url);
    }

    /**
     * Gets the context-relative URL for redirects.
     *
     * @param request HTTP request
     * @param path    Path within the application
     * @return Full redirect URL
     */
    protected String getRedirectUrl(HttpServletRequest request, String path) {
        return request.getContextPath() + path;
    }

    /**
     * Parses a UUID from a request parameter.
     *
     * @param request HTTP request
     * @param param   Parameter name
     * @return Optional UUID
     */
    protected Optional<UUID> getUUIDParam(HttpServletRequest request, String param) {
        String value = request.getParameter(param);
        if (value == null || value.isBlank()) {
            return Optional.empty();
        }
        try {
            return Optional.of(UUID.fromString(value));
        } catch (IllegalArgumentException e) {
            logger.warn("Invalid UUID parameter {}: {}", param, value);
            return Optional.empty();
        }
    }

    /**
     * Parses an integer from a request parameter with default value.
     *
     * @param request      HTTP request
     * @param param        Parameter name
     * @param defaultValue Default value
     * @return Parsed value or default
     */
    protected int getIntParam(HttpServletRequest request, String param, int defaultValue) {
        String value = request.getParameter(param);
        if (value == null || value.isBlank()) {
            return defaultValue;
        }
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    /**
     * Parses a boolean from a request parameter.
     *
     * @param request HTTP request
     * @param param   Parameter name
     * @return Parsed boolean (false if not present)
     */
    protected boolean getBooleanParam(HttpServletRequest request, String param) {
        String value = request.getParameter(param);
        return "true".equalsIgnoreCase(value) || "1".equals(value) || "on".equalsIgnoreCase(value);
    }

    /**
     * Gets page number from request.
     *
     * @param request HTTP request
     * @return Page number (0-based)
     */
    protected int getPage(HttpServletRequest request) {
        return Math.max(0, getIntParam(request, "page", 0));
    }

    /**
     * Gets page size from request.
     *
     * @param request HTTP request
     * @return Page size (bounded 1-100)
     */
    protected int getPageSize(HttpServletRequest request) {
        int size = getIntParam(request, "pageSize", DEFAULT_PAGE_SIZE);
        return Math.max(1, Math.min(100, size));
    }

    /**
     * Sets pagination attributes for JSP.
     *
     * @param request    HTTP request
     * @param page       Current page
     * @param pageSize   Page size
     * @param totalCount Total item count
     */
    protected void setPaginationAttributes(HttpServletRequest request, int page, int pageSize, long totalCount) {
        int totalPages = (int) Math.ceil((double) totalCount / pageSize);
        
        request.setAttribute("currentPage", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("hasPrevious", page > 0);
        request.setAttribute("hasNext", page < totalPages - 1);
    }

    /**
     * Sets a success flash message.
     *
     * @param request HTTP request
     * @param message Success message
     */
    protected void setSuccessMessage(HttpServletRequest request, String message) {
        request.getSession().setAttribute("successMessage", message);
    }

    /**
     * Sets an error flash message.
     *
     * @param request HTTP request
     * @param message Error message
     */
    protected void setErrorMessage(HttpServletRequest request, String message) {
        request.getSession().setAttribute("errorMessage", message);
    }

    /**
     * Sets validation errors for display.
     *
     * @param request HTTP request
     * @param errors  Field errors map
     */
    protected void setValidationErrors(HttpServletRequest request, Map<String, List<String>> errors) {
        request.setAttribute("validationErrors", errors);
    }

    /**
     * Handles service exceptions consistently.
     *
     * @param request  HTTP request
     * @param response HTTP response
     * @param e        Service exception
     * @param viewName View to return to on error
     */
    protected void handleServiceException(HttpServletRequest request, HttpServletResponse response,
                                          ServiceException e, String viewName)
            throws ServletException, IOException {
        logger.error("Service error: {}", e.getMessage(), e);
        setErrorMessage(request, e.getMessage());
        
        switch (e.getErrorCode()) {
            case NOT_FOUND:
                response.sendError(HttpServletResponse.SC_NOT_FOUND, e.getMessage());
                break;
            case UNSUPPORTED_FORMAT:
                setErrorMessage(request, e.getMessage());
                forward(request, response, viewName);
                break;
            default:
                setErrorMessage(request, "An error occurred. Please try again.");
                forward(request, response, viewName);
        }
    }

    /**
     * Handles validation exceptions.
     *
     * @param request  HTTP request
     * @param response HTTP response
     * @param e        Validation exception
     * @param viewName View to return to
     */
    protected void handleValidationException(HttpServletRequest request, HttpServletResponse response,
                                             ValidationException e, String viewName)
            throws ServletException, IOException {
        logger.warn("Validation error: {}", e.getMessage());
        setValidationErrors(request, e.getFieldErrors());
        forward(request, response, viewName);
    }

    /**
     * Extracts path info segments.
     * For URL /books/123/edit, returns ["123", "edit"]
     *
     * @param request HTTP request
     * @return List of path segments after servlet path
     */
    protected List<String> getPathSegments(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            return Collections.emptyList();
        }
        
        String[] segments = pathInfo.substring(1).split("/");
        return Arrays.asList(segments);
    }

    /**
     * Gets the action from path info.
     * For URL /books/123/edit, returns "edit" if index=1
     *
     * @param request HTTP request
     * @param index   Segment index
     * @return Action string or empty
     */
    protected Optional<String> getPathSegment(HttpServletRequest request, int index) {
        List<String> segments = getPathSegments(request);
        if (index >= 0 && index < segments.size()) {
            return Optional.of(segments.get(index));
        }
        return Optional.empty();
    }

    /**
     * Sends a JSON response.
     *
     * @param response HTTP response
     * @param json     JSON string
     */
    protected void sendJson(HttpServletResponse response, String json) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(json);
    }

    /**
     * Checks if request is AJAX.
     *
     * @param request HTTP request
     * @return true if AJAX request
     */
    protected boolean isAjaxRequest(HttpServletRequest request) {
        return "XMLHttpRequest".equals(request.getHeader("X-Requested-With"));
    }
}
