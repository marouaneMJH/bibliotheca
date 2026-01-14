package com.bibliotheca.web.servlet.category;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.Category;
import com.bibliotheca.persistence.dao.BookDAO;
import com.bibliotheca.persistence.dao.CategoryDAO;
import com.bibliotheca.persistence.dao.mock.MockBookDAO;
import com.bibliotheca.persistence.dao.mock.MockCategoryDAO;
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
 * Servlet for category management.
 * Handles: /categories, /category/*
 */
@WebServlet(name = "CategoryServlet", urlPatterns = {"/categories", "/category/*"})
public class CategoryServlet extends BaseServlet {
    
    private CategoryDAO categoryDAO;
    private BookDAO bookDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.categoryDAO = new MockCategoryDAO();
        this.bookDAO = new MockBookDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        String servletPath = req.getServletPath();
        String pathInfo = req.getPathInfo();
        
        if ("/categories".equals(servletPath)) {
            listCategories(req, resp);
            return;
        }
        
        if (pathInfo == null || pathInfo.equals("/")) {
            resp.sendRedirect(req.getContextPath() + "/categories");
            return;
        }
        
        List<String> segments = getPathSegments(req);
        
        if (segments.size() == 1) {
            if ("new".equals(segments.get(0))) {
                showNewForm(req, resp);
            } else {
                showCategoryDetail(req, resp, segments.get(0));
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
            createCategory(req, resp);
        } else if (segments.size() == 2) {
            if ("edit".equals(segments.get(1))) {
                updateCategory(req, resp, segments.get(0));
            } else if ("delete".equals(segments.get(1))) {
                deleteCategory(req, resp, segments.get(0));
            }
        } else {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void listCategories(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        List<Category> rootCategories = categoryDAO.findRootCategories();
        List<Category> allCategories = categoryDAO.findAllWithHierarchy();
        
        req.setAttribute("rootCategories", rootCategories);
        req.setAttribute("allCategories", allCategories);
        req.setAttribute("pageTitle", "Categories");
        
        forward(req, resp, "categories/list");
    }
    
    private void showCategoryDetail(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid category ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Category> categoryOpt = categoryDAO.findById(id);
        if (categoryOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Category not found");
            return;
        }
        
        Category category = categoryOpt.get();
        
        // Get books in this category
        int page = getPage(req);
        int pageSize = getPageSize(req);
        List<Book> books = bookDAO.findByCategoryId(id, page, pageSize);
        
        // Get subcategories
        List<Category> subcategories = categoryDAO.findChildren(id);
        
        req.setAttribute("category", category);
        req.setAttribute("books", books);
        req.setAttribute("subcategories", subcategories);
        req.setAttribute("pageTitle", category.getName());
        
        forward(req, resp, "categories/detail");
    }
    
    private void showNewForm(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        List<Category> allCategories = categoryDAO.findAllWithHierarchy();
        
        req.setAttribute("category", new Category());
        req.setAttribute("allCategories", allCategories);
        req.setAttribute("pageTitle", "Add Category");
        req.setAttribute("isNew", true);
        
        forward(req, resp, "categories/form");
    }
    
    private void showEditForm(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid category ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Category> categoryOpt = categoryDAO.findById(id);
        if (categoryOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Category not found");
            return;
        }
        
        List<Category> allCategories = categoryDAO.findAllWithHierarchy();
        
        req.setAttribute("category", categoryOpt.get());
        req.setAttribute("allCategories", allCategories);
        req.setAttribute("pageTitle", "Edit Category");
        req.setAttribute("isNew", false);
        
        forward(req, resp, "categories/form");
    }
    
    private void createCategory(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        Category category = new Category();
        populateCategory(category, req);
        
        categoryDAO.save(category);
        
        setSuccessMessage(req, "Category created successfully");
        resp.sendRedirect(req.getContextPath() + "/categories");
    }
    
    private void updateCategory(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid category ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Category> categoryOpt = categoryDAO.findById(id);
        if (categoryOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Category not found");
            return;
        }
        
        Category category = categoryOpt.get();
        populateCategory(category, req);
        
        categoryDAO.update(category);
        
        setSuccessMessage(req, "Category updated successfully");
        resp.sendRedirect(req.getContextPath() + "/category/" + id);
    }
    
    private void deleteCategory(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid category ID");
            return;
        }
        
        categoryDAO.deleteById(idOpt.get());
        
        setSuccessMessage(req, "Category deleted successfully");
        resp.sendRedirect(req.getContextPath() + "/categories");
    }
    
    private void populateCategory(Category category, HttpServletRequest req) {
        category.setName(req.getParameter("name"));
        category.setDescription(req.getParameter("description"));
        category.setIcon(req.getParameter("icon"));
        
        String parentId = req.getParameter("parentId");
        if (parentId != null && !parentId.isEmpty()) {
            try {
                categoryDAO.findById(UUID.fromString(parentId))
                        .ifPresent(c -> category.addChild(category));
            } catch (IllegalArgumentException e) {
                // Invalid UUID, ignore
            }
        }
    }
    
    private Optional<UUID> parseUUID(String str) {
        try {
            return Optional.of(UUID.fromString(str));
        } catch (Exception e) {
            return Optional.empty();
        }
    }
}
