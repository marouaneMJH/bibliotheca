package com.bibliotheca.domain.entity;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Category entity with hierarchical structure support.
 * Example: Computer Science → Networking → P2P
 */
@Entity
@Table(name = "categories", indexes = {
    @Index(name = "idx_category_name", columnList = "name"),
    @Index(name = "idx_category_parent", columnList = "parent_id")
})
public class Category extends BaseEntity {

    @Column(name = "name", nullable = false, length = 100)
    private String name;

    @Column(name = "description", length = 500)
    private String description;

    @Column(name = "icon", length = 50)
    private String icon;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private Category parent;

    @OneToMany(mappedBy = "parent", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("name ASC")
    private List<Category> children = new ArrayList<>();

    @ManyToMany(mappedBy = "categories", fetch = FetchType.LAZY)
    private List<Book> books = new ArrayList<>();

    @Column(name = "path", length = 1000)
    private String path; // Materialized path: "parent/child/grandchild"

    @Column(name = "depth")
    private Integer depth = 0;

    public Category() {
    }

    public Category(String name) {
        this.name = name;
        this.path = name;
        this.depth = 0;
    }

    // Business methods

    public boolean isRoot() {
        return parent == null;
    }

    public boolean hasChildren() {
        return !children.isEmpty();
    }

    public String getFullPath() {
        if (parent == null) {
            return name;
        }
        return parent.getFullPath() + " → " + name;
    }

    public void addChild(Category child) {
        children.add(child);
        child.setParent(this);
        child.updatePath();
    }

    public void removeChild(Category child) {
        children.remove(child);
        child.setParent(null);
        child.updatePath();
    }

    private void updatePath() {
        if (parent == null) {
            this.path = this.name;
            this.depth = 0;
        } else {
            this.path = parent.getPath() + "/" + this.name;
            this.depth = parent.getDepth() + 1;
        }
        // Cascade to children
        for (Category child : children) {
            child.updatePath();
        }
    }

    public int getBookCount() {
        return books.size();
    }

    // Getters and Setters

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
        updatePath();
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getIcon() {
        return icon;
    }

    public void setIcon(String icon) {
        this.icon = icon;
    }

    public Category getParent() {
        return parent;
    }

    public void setParent(Category parent) {
        this.parent = parent;
        updatePath();
    }

    public List<Category> getChildren() {
        return children;
    }

    public List<Book> getBooks() {
        return books;
    }

    public String getPath() {
        return path;
    }

    public Integer getDepth() {
        return depth;
    }

    @Override
    public String toString() {
        return "Category{name='" + name + "', path='" + path + "'}";
    }
}
