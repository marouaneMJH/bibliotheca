package com.bibliotheca.persistence.dao.mock;

import com.bibliotheca.domain.entity.Author;
import com.bibliotheca.persistence.dao.AuthorDAO;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Mock implementation of AuthorDAO using in-memory storage.
 * Used for development/testing without a database.
 */
public class MockAuthorDAO implements AuthorDAO {

    private static final Map<UUID, Author> authors = new ConcurrentHashMap<>();

    static {
        initMockData();
    }

    private static void initMockData() {
        Author author1 = createAuthor("Robert C. Martin", "American software engineer and instructor", "American", 1952);
        Author author2 = createAuthor("Gang of Four", "Erich Gamma, Richard Helm, Ralph Johnson, John Vlissides", "International", null);
        Author author3 = createAuthor("David Thomas", "Programmer and author", "American", null);
        Author author4 = createAuthor("Andrew Hunt", "Programmer and author", "American", null);
        Author author5 = createAuthor("Joshua Bloch", "Software engineer at Google", "American", 1961);
        Author author6 = createAuthor("Brian Goetz", "Java Language Architect at Oracle", "American", null);
        Author author7 = createAuthor("Craig Walls", "Spring developer and author", "American", null);
        Author author8 = createAuthor("Chris Richardson", "Microservices expert", "American", null);
        Author author9 = createAuthor("Eric Freeman", "Computer scientist and author", "American", null);

        authors.put(author1.getId(), author1);
        authors.put(author2.getId(), author2);
        authors.put(author3.getId(), author3);
        authors.put(author4.getId(), author4);
        authors.put(author5.getId(), author5);
        authors.put(author6.getId(), author6);
        authors.put(author7.getId(), author7);
        authors.put(author8.getId(), author8);
        authors.put(author9.getId(), author9);
    }

    private static Author createAuthor(String name, String biography, String nationality, Integer birthYear) {
        Author author = new Author(name);
        author.setBiography(biography);
        author.setNationality(nationality);
        author.setBirthYear(birthYear);
        try {
            var idField = author.getClass().getSuperclass().getDeclaredField("id");
            idField.setAccessible(true);
            idField.set(author, UUID.randomUUID());

            var createdAtField = author.getClass().getSuperclass().getDeclaredField("createdAt");
            createdAtField.setAccessible(true);
            createdAtField.set(author, LocalDateTime.now().minusDays((int) (Math.random() * 30)));
        } catch (Exception e) {
            e.printStackTrace();
        }
        return author;
    }

    @Override
    public Author save(Author entity) {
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
        authors.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Author update(Author entity) {
        authors.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Optional<Author> findById(UUID id) {
        return Optional.ofNullable(authors.get(id));
    }

    @Override
    public List<Author> findAll() {
        return new ArrayList<>(authors.values());
    }

    @Override
    public List<Author> findAll(int page, int pageSize) {
        return authors.values().stream()
                .sorted(Comparator.comparing(Author::getName))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Author> findAll(int page, int pageSize, String sortBy, boolean ascending) {
        List<Author> sorted = new ArrayList<>(authors.values());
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
        return authors.size();
    }

    @Override
    public void deleteById(UUID id) {
        authors.remove(id);
    }

    @Override
    public void delete(Author entity) {
        authors.remove(entity.getId());
    }

    @Override
    public boolean existsById(UUID id) {
        return authors.containsKey(id);
    }

    @Override
    public void flush() {
        // No-op for mock
    }

    @Override
    public List<Author> findByNameContaining(String name, int page, int pageSize) {
        String lowerName = name.toLowerCase();
        return authors.values().stream()
                .filter(a -> a.getName().toLowerCase().contains(lowerName))
                .sorted(Comparator.comparing(Author::getName))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public Optional<Author> findByName(String name) {
        return authors.values().stream()
                .filter(a -> a.getName().equalsIgnoreCase(name))
                .findFirst();
    }

    @Override
    public List<Author> findByNationality(String nationality, int page, int pageSize) {
        return authors.values().stream()
                .filter(a -> nationality.equalsIgnoreCase(a.getNationality()))
                .sorted(Comparator.comparing(Author::getName))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Author> findWithBooks(int page, int pageSize) {
        return authors.values().stream()
                .filter(a -> !a.getBooks().isEmpty())
                .sorted(Comparator.comparing(Author::getName))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Author> findMostProlific(int limit) {
        return authors.values().stream()
                .sorted((a, b) -> Integer.compare(b.getBookCount(), a.getBookCount()))
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public List<String> findAllNationalities() {
        return authors.values().stream()
                .map(Author::getNationality)
                .filter(Objects::nonNull)
                .distinct()
                .sorted()
                .collect(Collectors.toList());
    }

    // For testing
    public static Map<UUID, Author> getAuthorsMap() {
        return authors;
    }
}
