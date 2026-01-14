package com.bibliotheca.persistence.dao.mock;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.BookFormat;
import com.bibliotheca.persistence.dao.BookDAO;
import com.bibliotheca.persistence.dao.BookFilterCriteria;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Mock implementation of BookDAO using in-memory storage.
 * Used for development/testing without a database.
 */
public class MockBookDAO implements BookDAO {

    private static final Map<UUID, Book> books = new ConcurrentHashMap<>();

    static {
        initMockData();
    }

    private static void initMockData() {
        // Create mock books
        Book book1 = createBook("Clean Code", "A Handbook of Agile Software Craftsmanship",
                "978-0132350884", 2008, "Prentice Hall", 464, BookFormat.PDF);
        book1.setDescription("Even bad code can function. But if code isn't clean, it can bring a development organization to its knees.");
        book1.setFavorite(true);

        Book book2 = createBook("Design Patterns", "Elements of Reusable Object-Oriented Software",
                "978-0201633610", 1994, "Addison-Wesley", 395, BookFormat.PDF);
        book2.setDescription("Capturing a wealth of experience about the design of object-oriented software.");

        Book book3 = createBook("The Pragmatic Programmer", "Your Journey to Mastery",
                "978-0135957059", 2019, "Addison-Wesley", 352, BookFormat.EPUB);
        book3.setDescription("The Pragmatic Programmer is one of those rare tech books you'll read, re-read, and read again.");
        book3.setFavorite(true);

        Book book4 = createBook("Head First Design Patterns", "Building Extensible and Maintainable Object-Oriented Software",
                "978-1492078005", 2020, "O'Reilly Media", 672, BookFormat.PDF);
        book4.setDescription("You'll learn how patterns fit in with the big picture of object-oriented design.");

        Book book5 = createBook("Effective Java", "Best Practices for the Java Platform",
                "978-0134685991", 2018, "Addison-Wesley", 416, BookFormat.EPUB);
        book5.setDescription("The definitive guide to Java platform best practices.");

        Book book6 = createBook("Java Concurrency in Practice", "Threading Best Practices",
                "978-0321349606", 2006, "Addison-Wesley", 403, BookFormat.PDF);
        book6.setDescription("Threads are a fundamental part of the Java platform.");
        book6.setPhysical(true);
        book6.setPhysicalQuantity(5);
        book6.setShelfLocation("A-12");

        Book book7 = createBook("Spring in Action", "Covers Spring 5.0",
                "978-1617294945", 2018, "Manning", 520, BookFormat.PDF);
        book7.setDescription("Spring in Action, 5th Edition guides you through Spring's core features.");
        book7.setPhysical(true);
        book7.setPhysicalQuantity(0);
        book7.setShelfLocation("B-05");

        Book book8 = createBook("Microservices Patterns", "With examples in Java",
                "978-1617294549", 2018, "Manning", 520, BookFormat.EPUB);
        book8.setDescription("Microservices Patterns teaches you how to develop and deploy production-quality microservices-based applications.");
        book8.setLastReadAt(LocalDate.now().minusDays(2));
        book8.setCurrentPage(150);

        books.put(book1.getId(), book1);
        books.put(book2.getId(), book2);
        books.put(book3.getId(), book3);
        books.put(book4.getId(), book4);
        books.put(book5.getId(), book5);
        books.put(book6.getId(), book6);
        books.put(book7.getId(), book7);
        books.put(book8.getId(), book8);
    }

    private static Book createBook(String title, String subtitle, String isbn, int year,
                                    String publisher, int pages, BookFormat format) {
        Book book = new Book(title);
        book.setSubtitle(subtitle);
        book.setIsbn(isbn);
        book.setPublicationYear(year);
        book.setPublisher(publisher);
        book.setPageCount(pages);
        book.setFormat(format);
        book.setLanguage("en");
        // Use reflection to set id since it's protected
        try {
            var idField = book.getClass().getSuperclass().getDeclaredField("id");
            idField.setAccessible(true);
            idField.set(book, UUID.randomUUID());
            
            var createdAtField = book.getClass().getSuperclass().getDeclaredField("createdAt");
            createdAtField.setAccessible(true);
            createdAtField.set(book, LocalDateTime.now().minusDays((int)(Math.random() * 30)));
        } catch (Exception e) {
            e.printStackTrace();
        }
        return book;
    }

    @Override
    public Book save(Book entity) {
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
        books.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Book update(Book entity) {
        books.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Optional<Book> findById(UUID id) {
        return Optional.ofNullable(books.get(id));
    }

    @Override
    public List<Book> findAll() {
        return new ArrayList<>(books.values());
    }

    @Override
    public List<Book> findAll(int page, int pageSize) {
        return books.values().stream()
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findAll(int page, int pageSize, String sortBy, boolean ascending) {
        List<Book> sorted = new ArrayList<>(books.values());
        sorted.sort((a, b) -> {
            int cmp = compareBooks(a, b, sortBy);
            return ascending ? cmp : -cmp;
        });
        return sorted.stream()
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    private int compareBooks(Book a, Book b, String sortBy) {
        if (sortBy == null) return 0;
        return switch (sortBy) {
            case "title" -> a.getTitle().compareToIgnoreCase(b.getTitle());
            case "createdAt" -> {
                if (a.getCreatedAt() == null && b.getCreatedAt() == null) yield 0;
                if (a.getCreatedAt() == null) yield 1;
                if (b.getCreatedAt() == null) yield -1;
                yield a.getCreatedAt().compareTo(b.getCreatedAt());
            }
            case "publicationYear" -> {
                if (a.getPublicationYear() == null && b.getPublicationYear() == null) yield 0;
                if (a.getPublicationYear() == null) yield 1;
                if (b.getPublicationYear() == null) yield -1;
                yield a.getPublicationYear().compareTo(b.getPublicationYear());
            }
            default -> 0;
        };
    }

    @Override
    public long count() {
        return books.size();
    }

    @Override
    public void deleteById(UUID id) {
        books.remove(id);
    }

    @Override
    public void delete(Book entity) {
        books.remove(entity.getId());
    }

    @Override
    public boolean existsById(UUID id) {
        return books.containsKey(id);
    }

    @Override
    public void flush() {
        // No-op for mock
    }

    @Override
    public List<Book> findByTitleContaining(String title, int page, int pageSize) {
        String lowerTitle = title.toLowerCase();
        return books.values().stream()
                .filter(b -> b.getTitle().toLowerCase().contains(lowerTitle))
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findByAuthorId(UUID authorId, int page, int pageSize) {
        return books.values().stream()
                .filter(b -> b.getAuthors().stream().anyMatch(a -> a.getId().equals(authorId)))
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findByCategoryId(UUID categoryId, int page, int pageSize) {
        return books.values().stream()
                .filter(b -> b.getCategories().stream().anyMatch(c -> c.getId().equals(categoryId)))
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findByLabelId(UUID labelId, int page, int pageSize) {
        return books.values().stream()
                .filter(b -> b.getLabels().stream().anyMatch(l -> l.getId().equals(labelId)))
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findByLabelIds(List<UUID> labelIds, int page, int pageSize) {
        if (labelIds == null || labelIds.isEmpty()) return List.of();
        return books.values().stream()
                .filter(b -> b.getLabels().stream()
                        .map(l -> l.getId())
                        .collect(Collectors.toSet())
                        .containsAll(labelIds))
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findFavorites(int page, int pageSize) {
        return books.values().stream()
                .filter(Book::isFavorite)
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findByFormat(BookFormat format, int page, int pageSize) {
        return books.values().stream()
                .filter(b -> b.getFormat() == format)
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findOutOfStock() {
        return books.values().stream()
                .filter(b -> b.isPhysical() && (b.getPhysicalQuantity() == null || b.getPhysicalQuantity() == 0))
                .sorted(Comparator.comparing(Book::getTitle))
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findLowStock(int threshold) {
        return books.values().stream()
                .filter(b -> b.isPhysical() && b.getPhysicalQuantity() != null && b.getPhysicalQuantity() <= threshold)
                .sorted(Comparator.comparing(Book::getPhysicalQuantity))
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findRecentlyAdded(int limit) {
        return books.values().stream()
                .sorted((a, b) -> {
                    if (a.getCreatedAt() == null && b.getCreatedAt() == null) return 0;
                    if (a.getCreatedAt() == null) return 1;
                    if (b.getCreatedAt() == null) return -1;
                    return b.getCreatedAt().compareTo(a.getCreatedAt());
                })
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findRecentlyRead(int limit) {
        return books.values().stream()
                .filter(b -> b.getLastReadAt() != null)
                .sorted((a, b) -> b.getLastReadAt().compareTo(a.getLastReadAt()))
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> search(String query, int page, int pageSize) {
        String lowerQuery = query.toLowerCase();
        return books.values().stream()
                .filter(b -> 
                    b.getTitle().toLowerCase().contains(lowerQuery) ||
                    (b.getDescription() != null && b.getDescription().toLowerCase().contains(lowerQuery)) ||
                    (b.getIsbn() != null && b.getIsbn().toLowerCase().contains(lowerQuery)) ||
                    b.getAuthors().stream().anyMatch(a -> a.getName().toLowerCase().contains(lowerQuery)))
                .sorted(Comparator.comparing(Book::getTitle))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Book> findWithFilters(BookFilterCriteria criteria, int page, int pageSize) {
        return filterBooks(criteria).stream()
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public long countWithFilters(BookFilterCriteria criteria) {
        return filterBooks(criteria).size();
    }

    private List<Book> filterBooks(BookFilterCriteria criteria) {
        return books.values().stream()
                .filter(b -> {
                    if (criteria.getTitleQuery() != null) {
                        String q = criteria.getTitleQuery().toLowerCase();
                        if (!b.getTitle().toLowerCase().contains(q) &&
                            (b.getDescription() == null || !b.getDescription().toLowerCase().contains(q))) {
                            return false;
                        }
                    }
                    if (criteria.getFormat() != null && b.getFormat() != criteria.getFormat()) {
                        return false;
                    }
                    if (criteria.getFavorite() != null && criteria.getFavorite() && !b.isFavorite()) {
                        return false;
                    }
                    if (criteria.getPhysical() != null && criteria.getPhysical() && !b.isPhysical()) {
                        return false;
                    }
                    if (criteria.getHasDigitalCopy() != null && criteria.getHasDigitalCopy() && !b.hasDigitalCopy()) {
                        return false;
                    }
                    return true;
                })
                .sorted((a, b) -> {
                    int cmp = compareBooks(a, b, criteria.getSortBy());
                    return criteria.isAscending() ? cmp : -cmp;
                })
                .collect(Collectors.toList());
    }

    @Override
    public long countByAuthorId(UUID authorId) {
        return books.values().stream()
                .filter(b -> b.getAuthors().stream().anyMatch(a -> a.getId().equals(authorId)))
                .count();
    }

    @Override
    public long countByCategoryId(UUID categoryId) {
        return books.values().stream()
                .filter(b -> b.getCategories().stream().anyMatch(c -> c.getId().equals(categoryId)))
                .count();
    }

    // For testing: get all books map
    public static Map<UUID, Book> getBooksMap() {
        return books;
    }
}
