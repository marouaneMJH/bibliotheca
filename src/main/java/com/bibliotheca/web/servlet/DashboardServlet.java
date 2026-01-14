package com.bibliotheca.web.servlet;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.persistence.dao.*;
import com.bibliotheca.persistence.dao.mock.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;

/**
 * Dashboard servlet showing library statistics and recent activity.
 * Handles: /dashboard
 */
@WebServlet(name = "DashboardServlet", urlPatterns = {"/dashboard"})
public class DashboardServlet extends BaseServlet {
    
    private BookDAO bookDAO;
    private AuthorDAO authorDAO;
    private CategoryDAO categoryDAO;
    private LabelDAO labelDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.bookDAO = new MockBookDAO();
        this.authorDAO = new MockAuthorDAO();
        this.categoryDAO = new MockCategoryDAO();
        this.labelDAO = new MockLabelDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        // Counts
        long totalBooks = bookDAO.count();
        long totalAuthors = authorDAO.count();
        long totalCategories = categoryDAO.count();
        long totalLabels = labelDAO.count();
        
        // Recent books
        List<Book> recentBooks = bookDAO.findRecentlyAdded(5);
        
        // All books for filtering
        List<Book> allBooks = bookDAO.findAll();
        
        // Currently reading (books with progress)
        List<Book> currentlyReading = allBooks.stream()
                .filter(b -> b.getCurrentPage() != null && b.getCurrentPage() > 0)
                .filter(b -> b.getPageCount() == null || b.getCurrentPage() < b.getPageCount())
                .limit(5)
                .collect(Collectors.toList());
        
        // Favorites
        List<Book> favorites = bookDAO.findFavorites(0, 5);
        
        // Physical books count
        long physicalBooks = allBooks.stream()
                .filter(Book::isPhysical)
                .count();
        
        // Reading stats
        long completedBooks = allBooks.stream()
                .filter(b -> b.getCurrentPage() != null && b.getPageCount() != null)
                .filter(b -> b.getCurrentPage() >= b.getPageCount())
                .count();
        
        long inProgressBooks = currentlyReading.size();
        
        req.setAttribute("totalBooks", totalBooks);
        req.setAttribute("totalAuthors", totalAuthors);
        req.setAttribute("totalCategories", totalCategories);
        req.setAttribute("totalLabels", totalLabels);
        req.setAttribute("recentBooks", recentBooks);
        req.setAttribute("currentlyReading", currentlyReading);
        req.setAttribute("favorites", favorites);
        req.setAttribute("physicalBooks", physicalBooks);
        req.setAttribute("completedBooks", completedBooks);
        req.setAttribute("inProgressBooks", inProgressBooks);
        req.setAttribute("pageTitle", "Dashboard");
        
        forward(req, resp, "dashboard");
    }
}
