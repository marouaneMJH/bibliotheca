package com.bibliotheca.persistence.dao.mock;

import com.bibliotheca.domain.entity.Category;
import com.bibliotheca.persistence.dao.CategoryDAO;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Mock implementation of CategoryDAO using in-memory storage.
 * Used for development/testing without a database.
 */
public class MockCategoryDAO implements CategoryDAO {

    private static final Map<UUID, Category> categories = new ConcurrentHashMap<>();

    static {
        initMockData();
    }

    private static void initMockData() {
        // Root categories
        Category programming = createCategory("Programming", null, "Code and software development", "code");
        Category computerScience = createCategory("Computer Science", null, "Theoretical CS concepts", "cpu");
        Category softwareEng = createCategory("Software Engineering", null, "Building quality software", "cog");
        Category architecture = createCategory("Architecture", null, "System and software architecture", "sitemap");

        // Programming subcategories
        Category java = createCategory("Java", programming.getId(), "Java programming", "coffee");
        Category python = createCategory("Python", programming.getId(), "Python programming", "snake");
        Category javascript = createCategory("JavaScript", programming.getId(), "JavaScript & TypeScript", "js");

        // Software Engineering subcategories
        Category patterns = createCategory("Design Patterns", softwareEng.getId(), "Software design patterns", "puzzle-piece");
        Category agile = createCategory("Agile", softwareEng.getId(), "Agile methodologies", "sync");
        Category testing = createCategory("Testing", softwareEng.getId(), "Software testing", "check-circle");

        // Architecture subcategories
        Category microservices = createCategory("Microservices", architecture.getId(), "Microservices architecture", "cubes");
        Category distributed = createCategory("Distributed Systems", architecture.getId(), "Distributed computing", "network-wired");

        categories.put(programming.getId(), programming);
        categories.put(computerScience.getId(), computerScience);
        categories.put(softwareEng.getId(), softwareEng);
        categories.put(architecture.getId(), architecture);
        categories.put(java.getId(), java);
        categories.put(python.getId(), python);
        categories.put(javascript.getId(), javascript);
        categories.put(patterns.getId(), patterns);
        categories.put(agile.getId(), agile);
        categories.put(testing.getId(), testing);
        categories.put(microservices.getId(), microservices);
        categories.put(distributed.getId(), distributed);
    }

    private static Category createCategory(String name, UUID parentId, String description, String icon) {
        Category category = new Category(name);
        category.setDescription(description);
        category.setIcon(icon);
        try {
            var idField = category.getClass().getSuperclass().getDeclaredField("id");
            idField.setAccessible(true);
            idField.set(category, UUID.randomUUID());

            var createdAtField = category.getClass().getSuperclass().getDeclaredField("createdAt");
            createdAtField.setAccessible(true);
            createdAtField.set(category, LocalDateTime.now().minusDays((int) (Math.random() * 30)));

            // Set parent reference if provided
            if (parentId != null) {
                Category parent = categories.get(parentId);
                if (parent != null) {
                    var parentField = category.getClass().getDeclaredField("parent");
                    parentField.setAccessible(true);
                    parentField.set(category, parent);

                    var depthField = category.getClass().getDeclaredField("depth");
                    depthField.setAccessible(true);
                    depthField.set(category, parent.getDepth() + 1);

                    var pathField = category.getClass().getDeclaredField("path");
                    pathField.setAccessible(true);
                    pathField.set(category, parent.getPath() + "/" + name);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return category;
    }

    @Override
    public Category save(Category entity) {
        try {
            var idField = entity.getClass().getSuperclass().getDeclaredField("id");
            idField.setAccessible(true);
            if (idField.get(entity) == null) {
                idField.set(entity, UUID.randomUUID());
            }
            var createdAtField = entity.getClass().getSuperclass().getDeclaredField("createdAt");
            createdAtField.setAccessible(true);
            if (createdAtField.get(entity) == null) {
                createdAtField.set(entity, LocalDateTime.now());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        categories.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Category update(Category entity) {
        categories.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Optional<Category> findById(UUID id) {
        return Optional.ofNullable(categories.get(id));
    }

    @Override
    public List<Category> findAll() {
        return new ArrayList<>(categories.values());
    }

    @Override
    public List<Category> findAll(int page, int pageSize) {
        return categories.values().stream()
                .sorted(Comparator.comparing(Category::getName))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Category> findAll(int page, int pageSize, String sortBy, boolean ascending) {
        List<Category> sorted = new ArrayList<>(categories.values());
        sorted.sort((a, b) -> {
            int cmp = a.getName().compareToIgnoreCase(b.getName());
            return ascending ? cmp : -cmp;
        });
        return sorted.stream()
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public long count() {
        return categories.size();
    }

    @Override
    public void deleteById(UUID id) {
        categories.remove(id);
    }

    @Override
    public void delete(Category entity) {
        categories.remove(entity.getId());
    }

    @Override
    public boolean existsById(UUID id) {
        return categories.containsKey(id);
    }

    @Override
    public void flush() {
        // No-op for mock
    }

    @Override
    public List<Category> findRootCategories() {
        return categories.values().stream()
                .filter(Category::isRoot)
                .sorted(Comparator.comparing(Category::getName))
                .collect(Collectors.toList());
    }

    @Override
    public List<Category> findChildren(UUID parentId) {
        return categories.values().stream()
                .filter(c -> c.getParent() != null && c.getParent().getId().equals(parentId))
                .sorted(Comparator.comparing(Category::getName))
                .collect(Collectors.toList());
    }

    @Override
    public Optional<Category> findByNameAndParent(String name, UUID parentId) {
        return categories.values().stream()
                .filter(c -> c.getName().equalsIgnoreCase(name))
                .filter(c -> {
                    if (parentId == null) return c.getParent() == null;
                    return c.getParent() != null && c.getParent().getId().equals(parentId);
                })
                .findFirst();
    }

    @Override
    public Optional<Category> findByPath(String path) {
        return categories.values().stream()
                .filter(c -> path.equals(c.getPath()))
                .findFirst();
    }

    @Override
    public List<Category> findByNameContaining(String name) {
        String lowerName = name.toLowerCase();
        return categories.values().stream()
                .filter(c -> c.getName().toLowerCase().contains(lowerName))
                .sorted(Comparator.comparing(Category::getPath))
                .collect(Collectors.toList());
    }

    @Override
    public List<Category> findAllWithHierarchy() {
        return categories.values().stream()
                .sorted(Comparator.comparing(Category::getDepth).thenComparing(Category::getName))
                .collect(Collectors.toList());
    }

    @Override
    public List<Category> findDescendants(UUID categoryId) {
        Category parent = categories.get(categoryId);
        if (parent == null) return List.of();

        String parentPath = parent.getPath();
        return categories.values().stream()
                .filter(c -> c.getPath() != null && c.getPath().startsWith(parentPath + "/"))
                .sorted(Comparator.comparing(Category::getPath))
                .collect(Collectors.toList());
    }

    // For testing
    public static Map<UUID, Category> getCategoriesMap() {
        return categories;
    }
}
