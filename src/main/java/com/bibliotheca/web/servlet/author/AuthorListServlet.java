package com.bibliotheca.web.servlet.author;

import com.bibliotheca.domain.entity.Author;
import com.bibliotheca.persistence.dao.AuthorDAO;
import com.bibliotheca.persistence.dao.mock.MockAuthorDAO;
import com.bibliotheca.web.servlet.BaseServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * Servlet for listing authors.
 * Handles: /authors
 */
@WebServlet(name = "AuthorListServlet", urlPatterns = {"/authors"})
public class AuthorListServlet extends BaseServlet {
    
    private AuthorDAO authorDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.authorDAO = new MockAuthorDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        // Pagination
        int page = getPage(req);
        int pageSize = getPageSize(req);
        
        // Search
        String search = req.getParameter("search");
        
        List<Author> authors;
        long totalCount;
        
        if (search != null && !search.trim().isEmpty()) {
            authors = authorDAO.findByNameContaining(search.trim(), page, pageSize);
            totalCount = authors.size();
            req.setAttribute("search", search);
        } else {
            authors = authorDAO.findAll(page, pageSize, "name", true);
            totalCount = authorDAO.count();
        }
        
        int totalPages = (int) Math.ceil((double) totalCount / pageSize);
        
        req.setAttribute("authors", authors);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalCount", totalCount);
        req.setAttribute("pageTitle", "Authors");
        
        forward(req, resp, "authors/list");
    }
}
