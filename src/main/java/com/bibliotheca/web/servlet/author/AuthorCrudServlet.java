package com.bibliotheca.web.servlet.author;

import com.bibliotheca.domain.entity.Author;
import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.persistence.dao.AuthorDAO;
import com.bibliotheca.persistence.dao.BookDAO;
import com.bibliotheca.persistence.dao.mock.MockAuthorDAO;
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

/**
 * Servlet for author CRUD operations.
 * Handles: /author/*
 */
@WebServlet(name = "AuthorCrudServlet", urlPatterns = {"/author/*"})
public class AuthorCrudServlet extends BaseServlet {
    
    private AuthorDAO authorDAO;
    private BookDAO bookDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.authorDAO = new MockAuthorDAO();
        this.bookDAO = new MockBookDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        String pathInfo = req.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            resp.sendRedirect(req.getContextPath() + "/authors");
            return;
        }
        
        List<String> segments = getPathSegments(req);
        
        if (segments.size() == 1) {
            if ("new".equals(segments.get(0))) {
                showNewForm(req, resp);
            } else {
                showAuthorDetail(req, resp, segments.get(0));
            }
        } else if (segments.size() == 2 && "edit".equals(segments.get(1))) {
            showEditForm(req, resp, segments.get(0));
        } else {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        List<String> segments = getPathSegments(req);
        
        if (segments.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        
        if ("new".equals(segments.get(0))) {
            createAuthor(req, resp);
        } else if (segments.size() == 2) {
            if ("edit".equals(segments.get(1))) {
                updateAuthor(req, resp, segments.get(0));
            } else if ("delete".equals(segments.get(1))) {
                deleteAuthor(req, resp, segments.get(0));
            }
        } else {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void showAuthorDetail(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid author ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Author> authorOpt = authorDAO.findById(id);
        if (authorOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Author not found");
            return;
        }
        
        Author author = authorOpt.get();
        
        // Get books by this author
        List<Book> books = bookDAO.findByAuthorId(id, 0, 100);
        
        req.setAttribute("author", author);
        req.setAttribute("books", books);
        req.setAttribute("pageTitle", author.getName());
        
        forward(req, resp, "authors/detail");
    }
    
    private void showNewForm(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        req.setAttribute("author", new Author());
        req.setAttribute("pageTitle", "Add Author");
        req.setAttribute("isNew", true);
        
        forward(req, resp, "authors/form");
    }
    
    private void showEditForm(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid author ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Author> authorOpt = authorDAO.findById(id);
        if (authorOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Author not found");
            return;
        }
        
        req.setAttribute("author", authorOpt.get());
        req.setAttribute("pageTitle", "Edit Author");
        req.setAttribute("isNew", false);
        
        forward(req, resp, "authors/form");
    }
    
    private void createAuthor(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        Author author = new Author();
        populateAuthor(author, req);
        
        authorDAO.save(author);
        
        setSuccessMessage(req, "Author created successfully");
        resp.sendRedirect(req.getContextPath() + "/authors");
    }
    
    private void updateAuthor(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid author ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Author> authorOpt = authorDAO.findById(id);
        if (authorOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Author not found");
            return;
        }
        
        Author author = authorOpt.get();
        populateAuthor(author, req);
        
        authorDAO.update(author);
        
        setSuccessMessage(req, "Author updated successfully");
        resp.sendRedirect(req.getContextPath() + "/author/" + id);
    }
    
    private void deleteAuthor(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid author ID");
            return;
        }
        
        authorDAO.deleteById(idOpt.get());
        
        setSuccessMessage(req, "Author deleted successfully");
        resp.sendRedirect(req.getContextPath() + "/authors");
    }
    
    private void populateAuthor(Author author, HttpServletRequest req) {
        author.setName(req.getParameter("name"));
        author.setBiography(req.getParameter("biography"));
        author.setNationality(req.getParameter("nationality"));
        
        String birthYear = req.getParameter("birthYear");
        if (birthYear != null && !birthYear.isEmpty()) {
            try {
                author.setBirthYear(Integer.parseInt(birthYear));
            } catch (NumberFormatException e) {
                // Ignore invalid input
            }
        }
        
        String deathYear = req.getParameter("deathYear");
        if (deathYear != null && !deathYear.isEmpty()) {
            try {
                author.setDeathYear(Integer.parseInt(deathYear));
            } catch (NumberFormatException e) {
                // Ignore invalid input
            }
        }
        
        author.setPhotoPath(req.getParameter("photoPath"));
    }
    
    private Optional<UUID> parseUUID(String str) {
        try {
            return Optional.of(UUID.fromString(str));
        } catch (Exception e) {
            return Optional.empty();
        }
    }
}
