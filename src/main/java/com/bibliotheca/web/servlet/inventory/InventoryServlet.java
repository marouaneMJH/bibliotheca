package com.bibliotheca.web.servlet.inventory;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.persistence.dao.BookDAO;
import com.bibliotheca.persistence.dao.mock.MockBookDAO;
import com.bibliotheca.web.servlet.BaseServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

/**
 * Servlet for physical inventory management.
 * Handles: /inventory, /inventory/*
 */
@WebServlet(name = "InventoryServlet", urlPatterns = {"/inventory", "/inventory/*"})
public class InventoryServlet extends BaseServlet {
    
    private BookDAO bookDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.bookDAO = new MockBookDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        String pathInfo = req.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            showInventoryDashboard(req, resp);
            return;
        }
        
        List<String> segments = getPathSegments(req);
        
        if (segments.size() == 1) {
            if ("low-stock".equals(segments.get(0))) {
                showLowStock(req, resp);
            } else if ("locations".equals(segments.get(0))) {
                showLocations(req, resp);
            } else {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } else {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        List<String> segments = getPathSegments(req);
        
        if (segments.size() == 2 && "update".equals(segments.get(1))) {
            updateInventory(req, resp, segments.get(0));
        } else {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void showInventoryDashboard(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        // Get all books with physical copies
        List<Book> physicalBooks = bookDAO.findAll().stream()
                .filter(Book::isPhysical)
                .collect(Collectors.toList());
        
        // Calculate statistics
        long totalPhysicalBooks = physicalBooks.size();
        long totalCopies = physicalBooks.stream()
                .mapToInt(b -> b.getPhysicalQuantity() != null ? b.getPhysicalQuantity() : 0)
                .sum();
        
        // Group by location
        var locationCounts = physicalBooks.stream()
                .filter(b -> b.getShelfLocation() != null && !b.getShelfLocation().isEmpty())
                .collect(Collectors.groupingBy(
                        Book::getShelfLocation,
                        Collectors.counting()
                ));
        
        // Get low stock (less than 2 copies)
        List<Book> lowStock = physicalBooks.stream()
                .filter(b -> b.getPhysicalQuantity() != null && b.getPhysicalQuantity() <= 1)
                .limit(10)
                .collect(Collectors.toList());
        
        req.setAttribute("physicalBooks", physicalBooks);
        req.setAttribute("totalPhysicalBooks", totalPhysicalBooks);
        req.setAttribute("totalCopies", totalCopies);
        req.setAttribute("locationCounts", locationCounts);
        req.setAttribute("lowStock", lowStock);
        req.setAttribute("pageTitle", "Inventory");
        
        forward(req, resp, "inventory/dashboard");
    }
    
    private void showLowStock(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        List<Book> lowStock = bookDAO.findLowStock(1);
        
        req.setAttribute("books", lowStock);
        req.setAttribute("pageTitle", "Low Stock");
        
        forward(req, resp, "inventory/low-stock");
    }
    
    private void showLocations(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        List<Book> physicalBooks = bookDAO.findAll().stream()
                .filter(Book::isPhysical)
                .collect(Collectors.toList());
        
        // Group by location
        var booksByLocation = physicalBooks.stream()
                .filter(b -> b.getShelfLocation() != null && !b.getShelfLocation().isEmpty())
                .collect(Collectors.groupingBy(Book::getShelfLocation));
        
        req.setAttribute("booksByLocation", booksByLocation);
        req.setAttribute("pageTitle", "Locations");
        
        forward(req, resp, "inventory/locations");
    }
    
    private void updateInventory(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid book ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Book> bookOpt = bookDAO.findById(id);
        if (bookOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Book not found");
            return;
        }
        
        Book book = bookOpt.get();
        
        String copies = req.getParameter("copies");
        if (copies != null && !copies.isEmpty()) {
            book.setPhysicalQuantity(Integer.parseInt(copies));
        }
        
        String location = req.getParameter("location");
        if (location != null) {
            book.setShelfLocation(location);
        }
        
        bookDAO.update(book);
        
        resp.sendRedirect(req.getContextPath() + "/inventory");
    }
    
    private Optional<UUID> parseUUID(String str) {
        try {
            return Optional.of(UUID.fromString(str));
        } catch (Exception e) {
            return Optional.empty();
        }
    }
}
