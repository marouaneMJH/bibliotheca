package com.bibliotheca.web.servlet.label;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.Label;
import com.bibliotheca.persistence.dao.BookDAO;
import com.bibliotheca.persistence.dao.LabelDAO;
import com.bibliotheca.persistence.dao.mock.MockBookDAO;
import com.bibliotheca.persistence.dao.mock.MockLabelDAO;
import com.bibliotheca.web.servlet.BaseServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Servlet for label management.
 * Handles: /labels, /label/*
 */
@WebServlet(name = "LabelServlet", urlPatterns = {"/labels", "/label/*"})
public class LabelServlet extends BaseServlet {
    
    private LabelDAO labelDAO;
    private BookDAO bookDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.labelDAO = new MockLabelDAO();
        this.bookDAO = new MockBookDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        String servletPath = req.getServletPath();
        String pathInfo = req.getPathInfo();
        
        if ("/labels".equals(servletPath)) {
            listLabels(req, resp);
            return;
        }
        
        if (pathInfo == null || pathInfo.equals("/")) {
            resp.sendRedirect(req.getContextPath() + "/labels");
            return;
        }
        
        List<String> segments = getPathSegments(req);
        
        if (segments.size() == 1) {
            if ("new".equals(segments.get(0))) {
                showNewForm(req, resp);
            } else {
                showLabelDetail(req, resp, segments.get(0));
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
            createLabel(req, resp);
        } else if (segments.size() == 2) {
            if ("edit".equals(segments.get(1))) {
                updateLabel(req, resp, segments.get(0));
            } else if ("delete".equals(segments.get(1))) {
                deleteLabel(req, resp, segments.get(0));
            }
        } else {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void listLabels(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        List<Label> labels = labelDAO.findAll(0, 100, "name", true);
        
        req.setAttribute("labels", labels);
        req.setAttribute("pageTitle", "Labels");
        
        forward(req, resp, "labels/list");
    }
    
    private void showLabelDetail(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid label ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Label> labelOpt = labelDAO.findById(id);
        if (labelOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Label not found");
            return;
        }
        
        Label label = labelOpt.get();
        
        // Get books with this label
        int page = getPage(req);
        int pageSize = getPageSize(req);
        List<UUID> labelIds = new ArrayList<>();
        labelIds.add(id);
        List<Book> books = bookDAO.findByLabelIds(labelIds, page, pageSize);
        
        req.setAttribute("label", label);
        req.setAttribute("books", books);
        req.setAttribute("pageTitle", label.getName());
        
        forward(req, resp, "labels/detail");
    }
    
    private void showNewForm(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        req.setAttribute("label", new Label());
        req.setAttribute("pageTitle", "Add Label");
        req.setAttribute("isNew", true);
        
        forward(req, resp, "labels/form");
    }
    
    private void showEditForm(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid label ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Label> labelOpt = labelDAO.findById(id);
        if (labelOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Label not found");
            return;
        }
        
        req.setAttribute("label", labelOpt.get());
        req.setAttribute("pageTitle", "Edit Label");
        req.setAttribute("isNew", false);
        
        forward(req, resp, "labels/form");
    }
    
    private void createLabel(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        Label label = new Label(req.getParameter("name"));
        label.setColor(req.getParameter("color"));
        label.setDescription(req.getParameter("description"));
        
        labelDAO.save(label);
        
        setSuccessMessage(req, "Label created successfully");
        resp.sendRedirect(req.getContextPath() + "/labels");
    }
    
    private void updateLabel(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid label ID");
            return;
        }
        
        UUID id = idOpt.get();
        Optional<Label> labelOpt = labelDAO.findById(id);
        if (labelOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Label not found");
            return;
        }
        
        Label label = labelOpt.get();
        label.setName(req.getParameter("name"));
        label.setColor(req.getParameter("color"));
        label.setDescription(req.getParameter("description"));
        
        labelDAO.update(label);
        
        setSuccessMessage(req, "Label updated successfully");
        resp.sendRedirect(req.getContextPath() + "/label/" + id);
    }
    
    private void deleteLabel(HttpServletRequest req, HttpServletResponse resp, String idStr) 
            throws ServletException, IOException {
        
        Optional<UUID> idOpt = parseUUID(idStr);
        if (idOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid label ID");
            return;
        }
        
        labelDAO.deleteById(idOpt.get());
        
        setSuccessMessage(req, "Label deleted successfully");
        resp.sendRedirect(req.getContextPath() + "/labels");
    }
    
    private Optional<UUID> parseUUID(String str) {
        try {
            return Optional.of(UUID.fromString(str));
        } catch (Exception e) {
            return Optional.empty();
        }
    }
}
