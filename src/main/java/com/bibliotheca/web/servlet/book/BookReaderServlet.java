package com.bibliotheca.web.servlet.book;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.BookFormat;
import com.bibliotheca.service.BookService;
import com.bibliotheca.service.FileStorageService;
import com.bibliotheca.service.impl.BookServiceImpl;
import com.bibliotheca.service.impl.FileStorageServiceImpl;
import com.bibliotheca.web.servlet.BaseServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Optional;
import java.util.UUID;

/**
 * Servlet for reading books in the browser.
 * 
 * URL patterns:
 * - GET /read/{id}         - Book reader view (PDF.js or EPUB.js)
 * - GET /read/{id}/file    - Stream book file content
 * - GET /read/{id}/cover   - Stream cover image
 * - POST /read/{id}/progress - Update reading progress
 */
@WebServlet(urlPatterns = "/read/*")
public class BookReaderServlet extends BaseServlet {

    private static final int BUFFER_SIZE = 8192;

    private BookService bookService;
    private FileStorageService fileStorageService;

    @Override
    public void init() throws ServletException {
        this.bookService = new BookServiceImpl();
        this.fileStorageService = new FileStorageServiceImpl();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        var segments = getPathSegments(request);
        
        if (segments.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Book ID required");
            return;
        }

        Optional<UUID> bookIdOpt = getUUIDParam(segments.get(0));
        if (bookIdOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid book ID");
            return;
        }

        UUID bookId = bookIdOpt.get();
        String action = segments.size() > 1 ? segments.get(1) : "view";

        switch (action) {
            case "file":
                streamBookFile(request, response, bookId);
                break;
            case "cover":
                streamCoverImage(request, response, bookId);
                break;
            default:
                showReader(request, response, bookId);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        var segments = getPathSegments(request);
        
        if (segments.size() < 2) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<UUID> bookIdOpt = getUUIDParam(segments.get(0));
        if (bookIdOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid book ID");
            return;
        }

        UUID bookId = bookIdOpt.get();
        String action = segments.get(1);

        if ("progress".equals(action)) {
            updateProgress(request, response, bookId);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown action");
        }
    }

    private void showReader(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws ServletException, IOException {
        
        Optional<Book> bookOpt = bookService.findById(bookId);
        if (bookOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Book not found");
            return;
        }

        Book book = bookOpt.get();
        
        if (!book.hasDigitalCopy()) {
            setErrorMessage(request, "This book has no digital copy available");
            redirect(response, getRedirectUrl(request, "/book/" + bookId));
            return;
        }

        request.setAttribute("book", book);

        // Choose reader based on format
        if (book.getFormat() == BookFormat.PDF) {
            forward(request, response, "reader/pdf-reader");
        } else if (book.getFormat() == BookFormat.EPUB) {
            forward(request, response, "reader/epub-reader");
        } else {
            setErrorMessage(request, "Unsupported book format");
            redirect(response, getRedirectUrl(request, "/book/" + bookId));
        }
    }

    private void streamBookFile(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws IOException {
        
        Optional<Book> bookOpt = bookService.findById(bookId);
        if (bookOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Book book = bookOpt.get();
        
        if (book.getFilePath() == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "No file available");
            return;
        }

        Path filePath = fileStorageService.getAbsolutePath(book.getFilePath());
        
        if (!Files.exists(filePath)) {
            logger.error("Book file not found: {}", filePath);
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Set content type based on format
        response.setContentType(book.getFormat().getMimeType());
        response.setHeader("Content-Disposition", "inline; filename=\"" + book.getTitle() + book.getFormat().getExtension() + "\"");
        
        if (book.getFileSize() != null) {
            response.setContentLengthLong(book.getFileSize());
        }

        // Support range requests for PDF
        String rangeHeader = request.getHeader("Range");
        if (rangeHeader != null && book.getFormat() == BookFormat.PDF) {
            handleRangeRequest(request, response, filePath, rangeHeader);
        } else {
            // Simple streaming
            try (InputStream is = Files.newInputStream(filePath);
                 OutputStream os = response.getOutputStream()) {
                byte[] buffer = new byte[BUFFER_SIZE];
                int bytesRead;
                while ((bytesRead = is.read(buffer)) != -1) {
                    os.write(buffer, 0, bytesRead);
                }
            }
        }
    }

    private void handleRangeRequest(HttpServletRequest request, HttpServletResponse response,
                                    Path filePath, String rangeHeader) throws IOException {
        
        long fileLength = Files.size(filePath);
        
        // Parse range header: bytes=start-end
        String range = rangeHeader.substring("bytes=".length());
        String[] parts = range.split("-");
        
        long start = Long.parseLong(parts[0]);
        long end = parts.length > 1 && !parts[1].isEmpty() 
                ? Long.parseLong(parts[1]) 
                : fileLength - 1;
        
        if (start > end || start >= fileLength) {
            response.setStatus(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
            response.setHeader("Content-Range", "bytes */" + fileLength);
            return;
        }
        
        end = Math.min(end, fileLength - 1);
        long contentLength = end - start + 1;
        
        response.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
        response.setHeader("Content-Range", "bytes " + start + "-" + end + "/" + fileLength);
        response.setContentLengthLong(contentLength);
        response.setHeader("Accept-Ranges", "bytes");
        
        try (RandomAccessFile raf = new RandomAccessFile(filePath.toFile(), "r");
             OutputStream os = response.getOutputStream()) {
            
            raf.seek(start);
            byte[] buffer = new byte[BUFFER_SIZE];
            long remaining = contentLength;
            
            while (remaining > 0) {
                int toRead = (int) Math.min(buffer.length, remaining);
                int bytesRead = raf.read(buffer, 0, toRead);
                if (bytesRead == -1) break;
                os.write(buffer, 0, bytesRead);
                remaining -= bytesRead;
            }
        }
    }

    private void streamCoverImage(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws IOException {
        
        Optional<Book> bookOpt = bookService.findById(bookId);
        if (bookOpt.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Book book = bookOpt.get();
        
        if (book.getCoverImagePath() == null) {
            // Serve default cover
            response.sendRedirect(request.getContextPath() + "/static/images/default-cover.png");
            return;
        }

        Path coverPath = fileStorageService.getAbsolutePath(book.getCoverImagePath());
        
        if (!Files.exists(coverPath)) {
            response.sendRedirect(request.getContextPath() + "/static/images/default-cover.png");
            return;
        }

        // Detect content type
        String contentType = Files.probeContentType(coverPath);
        if (contentType == null) {
            contentType = "image/jpeg";
        }
        
        response.setContentType(contentType);
        response.setContentLengthLong(Files.size(coverPath));
        
        // Cache for 1 hour
        response.setHeader("Cache-Control", "public, max-age=3600");
        
        try (InputStream is = Files.newInputStream(coverPath);
             OutputStream os = response.getOutputStream()) {
            byte[] buffer = new byte[BUFFER_SIZE];
            int bytesRead;
            while ((bytesRead = is.read(buffer)) != -1) {
                os.write(buffer, 0, bytesRead);
            }
        }
    }

    private void updateProgress(HttpServletRequest request, HttpServletResponse response, UUID bookId)
            throws IOException {
        
        int currentPage = getIntParam(request, "page", 0);
        
        try {
            Book updated = bookService.updateReadingProgress(bookId, currentPage);
            sendJson(response, "{\"success\": true, \"progress\": " + updated.getReadingProgress() + "}");
        } catch (Exception e) {
            logger.error("Failed to update reading progress", e);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            sendJson(response, "{\"success\": false, \"error\": \"" + e.getMessage() + "\"}");
        }
    }

    private Optional<UUID> getUUIDParam(String value) {
        try {
            return Optional.of(UUID.fromString(value));
        } catch (IllegalArgumentException e) {
            return Optional.empty();
        }
    }
}
