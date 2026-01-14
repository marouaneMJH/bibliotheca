package com.bibliotheca.web.servlet.book;

import com.bibliotheca.domain.entity.Author;
import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.Category;
import com.bibliotheca.domain.entity.Label;
import com.bibliotheca.persistence.dao.AuthorDAO;
import com.bibliotheca.persistence.dao.CategoryDAO;
import com.bibliotheca.persistence.dao.LabelDAO;
import com.bibliotheca.persistence.dao.mock.MockAuthorDAO;
import com.bibliotheca.persistence.dao.mock.MockCategoryDAO;
import com.bibliotheca.persistence.dao.mock.MockLabelDAO;
import com.bibliotheca.service.BookService;
import com.bibliotheca.service.dto.BookDTO;
import com.bibliotheca.service.exception.ServiceException;
import com.bibliotheca.service.exception.ValidationException;
import com.bibliotheca.service.impl.BookServiceImpl;
import com.bibliotheca.web.servlet.BaseServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Servlet handling book CRUD operations.
 * 
 * URL patterns:
 * - GET  /book/new           - Show create form
 * - POST /book/new           - Create book
 * - GET  /book/{id}          - View book details
 * - GET  /book/{id}/edit     - Show edit form
 * - POST /book/{id}/edit     - Update book
 * - POST /book/{id}/delete   - Delete book
 * - POST /book/{id}/favorite - Toggle favorite
 * - POST /book/{id}/upload   - Upload book file
 * - POST /book/{id}/cover    - Upload cover image
 */
@WebServlet(urlPatterns = "/book/*")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB
    maxFileSize = 100 * 1024 * 1024,      // 100 MB
    maxRequestSize = 110 * 1024 * 1024    // 110 MB
)
public class BookCrudServlet extends BaseServlet {

    private BookService bookService;
    private AuthorDAO authorDAO;
    private CategoryDAO categoryDAO;
    private LabelDAO labelDAO;

    @Override
    public void init() throws ServletException {
        this.bookService = new BookServiceImpl();
        this.authorDAO = new MockAuthorDAO();
        this.categoryDAO = new MockCategoryDAO();
        this.labelDAO = new MockLabelDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        List<String> segments = getPathSegments(request);

        if (segments.isEmpty()) {
            redirect(response, getRedirectUrl(request, "/books"));
            return;
        }

        String firstSegment = segments.get(0);

        if ("new".equals(firstSegment)) {
            showCreateForm(request, response);
            return;
        }

        // Parse book ID
        Optional<UUID> bookIdOpt = parseUUID(firstSegment);
        if (bookIdOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid book ID");
            return;
        }

        UUID bookId = bookIdOpt.get();
        String action = segments.size() > 1 ? segments.get(1) : "view";

        switch (action) {
            case "edit":
                showEditForm(request, response, bookId);
                break;
            default:
                showBookDetails(request, response, bookId);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        List<String> segments = getPathSegments(request);

        if (segments.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String firstSegment = segments.get(0);

        if ("new".equals(firstSegment)) {
            handleCreate(request, response);
            return;
        }

        // Parse book ID
        Optional<UUID> bookIdOpt = parseUUID(firstSegment);
        if (bookIdOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid book ID");
            return;
        }

        UUID bookId = bookIdOpt.get();
        String action = segments.size() > 1 ? segments.get(1) : "";

        switch (action) {
            case "edit":
                handleUpdate(request, response, bookId);
                break;
            case "delete":
                handleDelete(request, response, bookId);
                break;
            case "favorite":
                handleToggleFavorite(request, response, bookId);
                break;
            case "upload":
                handleFileUpload(request, response, bookId);
                break;
            case "cover":
                handleCoverUpload(request, response, bookId);
                break;
            default:
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown action");
        }
    }

    private void showCreateForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        loadFormData(request);
        request.setAttribute("book", new Book());
        request.setAttribute("isEdit", false);
        
        forward(request, response, "books/form");
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        Optional<Book> bookOpt = bookService.findById(bookId);
        if (bookOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Book not found");
            return;
        }

        loadFormData(request);
        request.setAttribute("book", bookOpt.get());
        request.setAttribute("isEdit", true);
        
        forward(request, response, "books/form");
    }

    private void showBookDetails(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        Optional<Book> bookOpt = bookService.findById(bookId);
        if (bookOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Book not found");
            return;
        }

        request.setAttribute("book", bookOpt.get());
        
        forward(request, response, "books/detail");
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        try {
            BookDTO dto = extractBookDTO(request);
            Book created = bookService.create(dto);
            
            setSuccessMessage(request, "Book created successfully");
            redirect(response, getRedirectUrl(request, "/book/" + created.getId()));
            
        } catch (ValidationException e) {
            handleValidationException(request, response, e, "books/form");
        } catch (ServiceException e) {
            handleServiceException(request, response, e, "books/form");
        }
    }

    private void handleUpdate(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        try {
            BookDTO dto = extractBookDTO(request);
            Book updated = bookService.update(bookId, dto);
            
            setSuccessMessage(request, "Book updated successfully");
            redirect(response, getRedirectUrl(request, "/book/" + updated.getId()));
            
        } catch (ValidationException e) {
            loadFormData(request);
            request.setAttribute("book", bookService.findById(bookId).orElse(new Book()));
            request.setAttribute("isEdit", true);
            handleValidationException(request, response, e, "books/form");
        } catch (ServiceException e) {
            handleServiceException(request, response, e, "books/form");
        }
    }

    private void handleDelete(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        try {
            bookService.delete(bookId);
            setSuccessMessage(request, "Book deleted successfully");
            redirect(response, getRedirectUrl(request, "/books"));
            
        } catch (ServiceException e) {
            setErrorMessage(request, "Failed to delete book: " + e.getMessage());
            redirect(response, getRedirectUrl(request, "/book/" + bookId));
        }
    }

    private void handleToggleFavorite(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        try {
            Book book = bookService.toggleFavorite(bookId);
            
            if (isAjaxRequest(request)) {
                sendJson(response, "{\"favorite\": " + book.isFavorite() + "}");
            } else {
                String referer = request.getHeader("Referer");
                redirect(response, referer != null ? referer : getRedirectUrl(request, "/book/" + bookId));
            }
            
        } catch (ServiceException e) {
            if (isAjaxRequest(request)) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                sendJson(response, "{\"error\": \"" + e.getMessage() + "\"}");
            } else {
                setErrorMessage(request, e.getMessage());
                redirect(response, getRedirectUrl(request, "/books"));
            }
        }
    }

    private void handleFileUpload(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        try {
            Part filePart = request.getPart("bookFile");
            if (filePart == null || filePart.getSize() == 0) {
                setErrorMessage(request, "Please select a file to upload");
                redirect(response, getRedirectUrl(request, "/book/" + bookId + "/edit"));
                return;
            }

            String fileName = getFileName(filePart);
            bookService.uploadBookFile(bookId, filePart.getInputStream(), fileName, filePart.getSize());
            
            setSuccessMessage(request, "Book file uploaded successfully");
            redirect(response, getRedirectUrl(request, "/book/" + bookId));
            
        } catch (ServiceException e) {
            setErrorMessage(request, "Upload failed: " + e.getMessage());
            redirect(response, getRedirectUrl(request, "/book/" + bookId + "/edit"));
        }
    }

    private void handleCoverUpload(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        try {
            Part filePart = request.getPart("coverImage");
            if (filePart == null || filePart.getSize() == 0) {
                setErrorMessage(request, "Please select an image to upload");
                redirect(response, getRedirectUrl(request, "/book/" + bookId + "/edit"));
                return;
            }

            String fileName = getFileName(filePart);
            bookService.uploadCoverImage(bookId, filePart.getInputStream(), fileName);
            
            setSuccessMessage(request, "Cover image uploaded successfully");
            redirect(response, getRedirectUrl(request, "/book/" + bookId));
            
        } catch (ServiceException e) {
            setErrorMessage(request, "Upload failed: " + e.getMessage());
            redirect(response, getRedirectUrl(request, "/book/" + bookId + "/edit"));
        }
    }

    private void loadFormData(HttpServletRequest request) {
        // Load authors, categories, and labels for form dropdowns
        List<Author> authors = authorDAO.findAll(0, 1000, "name", true);
        List<Category> categories = categoryDAO.findRootCategories();
        List<Label> labels = labelDAO.findAll(0, 1000, "name", true);

        request.setAttribute("authors", authors);
        request.setAttribute("categories", categories);
        request.setAttribute("labels", labels);
    }

    private BookDTO extractBookDTO(HttpServletRequest request) {
        BookDTO dto = new BookDTO();
        
        dto.setTitle(request.getParameter("title"));
        dto.setSubtitle(request.getParameter("subtitle"));
        dto.setDescription(request.getParameter("description"));
        dto.setIsbn(request.getParameter("isbn"));
        dto.setPublisher(request.getParameter("publisher"));
        dto.setLanguage(request.getParameter("language"));
        dto.setShelfLocation(request.getParameter("shelfLocation"));
        dto.setPhysical(getBooleanParam(request, "physical"));
        dto.setFavorite(getBooleanParam(request, "favorite"));

        String yearStr = request.getParameter("publicationYear");
        if (yearStr != null && !yearStr.isBlank()) {
            try {
                dto.setPublicationYear(Integer.parseInt(yearStr));
            } catch (NumberFormatException ignored) {
            }
        }

        String pageCountStr = request.getParameter("pageCount");
        if (pageCountStr != null && !pageCountStr.isBlank()) {
            try {
                dto.setPageCount(Integer.parseInt(pageCountStr));
            } catch (NumberFormatException ignored) {
            }
        }

        String quantityStr = request.getParameter("physicalQuantity");
        if (quantityStr != null && !quantityStr.isBlank()) {
            try {
                dto.setPhysicalQuantity(Integer.parseInt(quantityStr));
            } catch (NumberFormatException ignored) {
            }
        }

        // Author IDs
        String[] authorIds = request.getParameterValues("authorIds");
        if (authorIds != null) {
            dto.setAuthorIds(Arrays.stream(authorIds)
                    .map(this::parseUUID)
                    .filter(Optional::isPresent)
                    .map(Optional::get)
                    .collect(Collectors.toSet()));
        }

        // Category IDs
        String[] categoryIds = request.getParameterValues("categoryIds");
        if (categoryIds != null) {
            dto.setCategoryIds(Arrays.stream(categoryIds)
                    .map(this::parseUUID)
                    .filter(Optional::isPresent)
                    .map(Optional::get)
                    .collect(Collectors.toSet()));
        }

        // Label names (comma-separated or multiple values)
        String labelsStr = request.getParameter("labels");
        if (labelsStr != null && !labelsStr.isBlank()) {
            dto.setLabelNames(Arrays.stream(labelsStr.split(","))
                    .map(String::trim)
                    .filter(s -> !s.isEmpty())
                    .collect(Collectors.toSet()));
        }

        return dto;
    }

    private Optional<UUID> parseUUID(String value) {
        if (value == null || value.isBlank()) {
            return Optional.empty();
        }
        try {
            return Optional.of(UUID.fromString(value));
        } catch (IllegalArgumentException e) {
            return Optional.empty();
        }
    }

    private String getFileName(Part part) {
        String contentDisposition = part.getHeader("content-disposition");
        for (String token : contentDisposition.split(";")) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
            }
        }
        return "unknown";
    }
}
