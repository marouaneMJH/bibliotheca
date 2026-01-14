package com.bibliotheca.web.servlet.book;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.persistence.dao.BookFilterCriteria;
import com.bibliotheca.service.BookService;
import com.bibliotheca.service.impl.BookServiceImpl;
import com.bibliotheca.web.servlet.BaseServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * Servlet handling book listing and browsing use cases.
 * 
 * URL patterns:
 * - GET /books          - List all books with pagination
 * - GET /books/search   - Search books
 * - GET /books/favorites - List favorite books
 * - GET /books/recent   - Recently added books
 */
@WebServlet(urlPatterns = {"/books", "/books/search", "/books/favorites", "/books/recent"})
public class BookListServlet extends BaseServlet {

    private BookService bookService;

    @Override
    public void init() throws ServletException {
        this.bookService = new BookServiceImpl();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String path = request.getServletPath();
        int page = getPage(request);
        int pageSize = getPageSize(request);

        switch (path) {
            case "/books/search":
                handleSearch(request, response, page, pageSize);
                break;
            case "/books/favorites":
                handleFavorites(request, response, page, pageSize);
                break;
            case "/books/recent":
                handleRecent(request, response);
                break;
            default:
                handleList(request, response, page, pageSize);
        }
    }

    private void handleList(HttpServletRequest request, HttpServletResponse response,
                            int page, int pageSize) throws ServletException, IOException {
        
        // Build filter criteria from request parameters
        BookFilterCriteria.Builder criteriaBuilder = BookFilterCriteria.builder();
        
        String titleQuery = request.getParameter("title");
        if (titleQuery != null && !titleQuery.isBlank()) {
            criteriaBuilder.titleQuery(titleQuery);
        }

        String sortBy = request.getParameter("sortBy");
        if (sortBy != null && !sortBy.isBlank()) {
            criteriaBuilder.sortBy(sortBy);
            criteriaBuilder.ascending(getBooleanParam(request, "asc"));
        }

        String language = request.getParameter("language");
        if (language != null && !language.isBlank()) {
            criteriaBuilder.language(language);
        }

        if (request.getParameter("physical") != null) {
            criteriaBuilder.physical(getBooleanParam(request, "physical"));
        }

        if (request.getParameter("favorite") != null) {
            criteriaBuilder.favorite(getBooleanParam(request, "favorite"));
        }

        BookFilterCriteria criteria = criteriaBuilder.build();

        List<Book> books;
        long totalCount;

        if (criteria.hasFilters()) {
            books = bookService.findWithFilters(criteria, page, pageSize);
            totalCount = bookService.countWithFilters(criteria);
        } else {
            books = bookService.findAll(page, pageSize);
            totalCount = bookService.count();
        }

        request.setAttribute("books", books);
        setPaginationAttributes(request, page, pageSize, totalCount);

        // Preserve filter values for form
        request.setAttribute("filterTitle", titleQuery);
        request.setAttribute("filterLanguage", language);
        request.setAttribute("filterSortBy", sortBy);

        forward(request, response, "books/list");
    }

    private void handleSearch(HttpServletRequest request, HttpServletResponse response,
                              int page, int pageSize) throws ServletException, IOException {
        
        String query = request.getParameter("q");
        
        if (query == null || query.isBlank()) {
            redirect(response, getRedirectUrl(request, "/books"));
            return;
        }

        List<Book> books = bookService.search(query, page, pageSize);
        
        request.setAttribute("books", books);
        request.setAttribute("searchQuery", query);
        request.setAttribute("resultCount", books.size());

        // For simplicity, use book count as approximation (proper impl would have search count)
        setPaginationAttributes(request, page, pageSize, books.size());

        forward(request, response, "books/search-results");
    }

    private void handleFavorites(HttpServletRequest request, HttpServletResponse response,
                                 int page, int pageSize) throws ServletException, IOException {
        
        List<Book> books = bookService.findFavorites(page, pageSize);
        
        request.setAttribute("books", books);
        request.setAttribute("viewTitle", "Favorite Books");
        setPaginationAttributes(request, page, pageSize, books.size());

        forward(request, response, "books/list");
    }

    private void handleRecent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        int limit = getIntParam(request, "limit", 20);
        
        List<Book> recentlyAdded = bookService.findRecentlyAdded(limit);
        List<Book> recentlyRead = bookService.findRecentlyRead(limit);

        request.setAttribute("recentlyAdded", recentlyAdded);
        request.setAttribute("recentlyRead", recentlyRead);

        forward(request, response, "books/recent");
    }
}
