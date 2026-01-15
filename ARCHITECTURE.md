# Bibliotheca - Architecture & Business Logic Documentation

## Table of Contents

1. [Overview](#overview)
2. [Technology Stack](#technology-stack)
3. [Architecture](#architecture)
4. [Project Structure](#project-structure)
5. [Domain Model](#domain-model)
6. [Data Access Layer (DAO)](#data-access-layer-dao)
7. [Service Layer](#service-layer)
8. [Web Layer](#web-layer)
9. [Business Logic](#business-logic)
10. [Database Schema](#database-schema)
11. [Request Lifecycle](#request-lifecycle)
12. [File Storage](#file-storage)

---

## Overview

**Bibliotheca** is a production-grade personal library management web application built with Java EE (Jakarta EE 10). It allows users to organize, read, and track their digital and physical book collections.

### Key Features

-   **Book Management**: Add, edit, delete, and organize books
-   **Digital Reading**: Built-in PDF and EPUB readers
-   **Reading Progress Tracking**: Track current page and reading history
-   **Categorization**: Hierarchical categories for book organization
-   **Labeling**: Flexible tagging system with custom colors
-   **Author Management**: Track authors with biography and metadata
-   **Physical Inventory**: Manage physical book copies and locations
-   **Search & Filter**: Advanced search with multiple filter criteria
-   **Favorites**: Mark and track favorite books

---

## Technology Stack

| Component           | Technology      | Version |
| ------------------- | --------------- | ------- |
| **Language**        | Java            | 21      |
| **Platform**        | Jakarta EE      | 10.0.0  |
| **Web Server**      | Apache Tomcat   | 10.x    |
| **ORM**             | Hibernate       | 6.4.1   |
| **Database**        | PostgreSQL      | 15+     |
| **Connection Pool** | HikariCP        | 5.1.0   |
| **View Technology** | JSP + JSTL      | 3.0     |
| **Logging**         | SLF4J + Logback | 2.0.9   |
| **Build Tool**      | Maven           | 3.9+    |

---

## Architecture

Bibliotheca follows a **classic 3-tier layered architecture** pattern:

```
┌─────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                       │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │    Servlets     │  │     Filters     │  │   JSP Views     │  │
│  │   (Controllers) │  │ (Cross-cutting) │  │   (Templates)   │  │
│  └────────┬────────┘  └─────────────────┘  └─────────────────┘  │
└───────────┼─────────────────────────────────────────────────────┘
            │
            ▼
┌─────────────────────────────────────────────────────────────────┐
│                         SERVICE LAYER                           │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │  BookService    │  │  AuthorService  │  │ FileStorageServ │  │
│  │  (Business      │  │                 │  │                 │  │
│  │   Logic)        │  │                 │  │                 │  │
│  └────────┬────────┘  └─────────────────┘  └─────────────────┘  │
└───────────┼─────────────────────────────────────────────────────┘
            │
            ▼
┌─────────────────────────────────────────────────────────────────┐
│                     DATA ACCESS LAYER (DAO)                     │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │  GenericDAO     │  │   BookDAO       │  │   AuthorDAO     │  │
│  │  (Interface)    │  │                 │  │                 │  │
│  └────────┬────────┘  └─────────────────┘  └─────────────────┘  │
│           │                                                      │
│  ┌────────▼────────┐                                            │
│  │  AbstractDAO    │ ─── JPA Criteria API                       │
│  │ (Implementation)│                                            │
│  └─────────────────┘                                            │
└─────────────────────────────────────────────────────────────────┘
            │
            ▼
┌─────────────────────────────────────────────────────────────────┐
│                        PERSISTENCE LAYER                         │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │              Hibernate ORM + JPA                         │    │
│  │                     ↓                                    │    │
│  │              HikariCP Connection Pool                    │    │
│  │                     ↓                                    │    │
│  │              PostgreSQL Database                         │    │
│  └─────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

### Design Patterns Used

| Pattern             | Usage                                                  |
| ------------------- | ------------------------------------------------------ |
| **MVC**             | Servlets (Controller) + JSP (View) + Entities (Model)  |
| **DAO Pattern**     | Data access abstraction with `GenericDAO` interface    |
| **Service Layer**   | Business logic encapsulation                           |
| **DTO Pattern**     | Data transfer between web and service layers           |
| **Template Method** | `AbstractDAO` provides base implementation             |
| **ThreadLocal**     | `EntityManagerProvider` for request-scoped persistence |
| **Filter Chain**    | Cross-cutting concerns (encoding, transactions)        |

---

## Project Structure

```
bibliotheca/
├── pom.xml                              # Maven configuration
├── src/main/
│   ├── java/com/bibliotheca/
│   │   ├── domain/entity/               # JPA Entities
│   │   │   ├── BaseEntity.java          # Common entity fields
│   │   │   ├── Book.java                # Core domain object
│   │   │   ├── Author.java              # Author entity
│   │   │   ├── Category.java            # Hierarchical categories
│   │   │   ├── Label.java               # Free-form tags
│   │   │   └── BookFormat.java          # PDF/EPUB enum
│   │   │
│   │   ├── persistence/
│   │   │   ├── dao/                     # Data Access Objects
│   │   │   │   ├── GenericDAO.java      # Base interface
│   │   │   │   ├── AbstractDAO.java     # JPA implementation
│   │   │   │   ├── BookDAO.java         # Book-specific queries
│   │   │   │   ├── AuthorDAO.java
│   │   │   │   ├── CategoryDAO.java
│   │   │   │   ├── LabelDAO.java
│   │   │   │   └── BookFilterCriteria.java
│   │   │   └── util/
│   │   │       └── EntityManagerProvider.java
│   │   │
│   │   ├── service/                     # Business Logic
│   │   │   ├── BookService.java         # Interface
│   │   │   ├── GenericService.java
│   │   │   ├── FileStorageService.java
│   │   │   ├── dto/
│   │   │   │   └── BookDTO.java         # Data Transfer Object
│   │   │   ├── exception/
│   │   │   │   ├── ServiceException.java
│   │   │   │   └── ValidationException.java
│   │   │   └── impl/
│   │   │       ├── BookServiceImpl.java
│   │   │       └── FileStorageServiceImpl.java
│   │   │
│   │   └── web/
│   │       ├── filter/
│   │       │   ├── EncodingFilter.java   # UTF-8 encoding
│   │       │   └── TransactionFilter.java # Request logging
│   │       ├── listener/
│   │       │   └── AppContextListener.java
│   │       └── servlet/
│   │           ├── BaseServlet.java      # Common servlet logic
│   │           ├── DashboardServlet.java
│   │           ├── book/
│   │           │   ├── BookListServlet.java
│   │           │   ├── BookCrudServlet.java
│   │           │   └── BookReaderServlet.java
│   │           ├── author/
│   │           ├── category/
│   │           └── label/
│   │
│   ├── resources/
│   │   ├── META-INF/persistence.xml     # JPA configuration
│   │   ├── logback.xml                  # Logging config
│   │   └── db/schema.sql                # Database schema
│   │
│   └── webapp/
│       ├── index.jsp
│       ├── static/
│       │   ├── css/
│       │   │   ├── main.css             # Core styles
│       │   │   └── components.css       # UI components
│       │   └── js/
│       │       └── main.js              # Client-side logic
│       └── WEB-INF/
│           ├── web.xml                  # Servlet configuration
│           └── views/                   # JSP templates
│               ├── books/
│               ├── authors/
│               ├── categories/
│               ├── labels/
│               ├── reader/
│               └── fragments/
```

---

## Domain Model

### Entity Relationship Diagram

```
                    ┌─────────────┐
                    │   Author    │
                    ├─────────────┤
                    │ id (UUID)   │
                    │ name        │
                    │ biography   │
                    │ nationality │
                    │ birthYear   │
                    │ deathYear   │
                    └──────┬──────┘
                           │
                           │ M:N
                           │
┌─────────────┐     ┌──────▼──────┐     ┌─────────────┐
│  Category   │     │    Book     │     │    Label    │
├─────────────┤     ├─────────────┤     ├─────────────┤
│ id (UUID)   │ M:N │ id (UUID)   │ M:N │ id (UUID)   │
│ name        │◄────┤ title       ├────►│ name        │
│ description │     │ subtitle    │     │ color       │
│ icon        │     │ description │     │ description │
│ parent_id   │──┐  │ isbn        │     └─────────────┘
│ path        │  │  │ publicationYear
│ depth       │  │  │ publisher   │
└─────────────┘  │  │ language    │
       ▲         │  │ pageCount   │
       │         │  │ format      │
       └─────────┘  │ filePath    │
     (self-ref)     │ fileSize    │
                    │ coverPath   │
                    │ physical    │
                    │ quantity    │
                    │ shelfLocation│
                    │ currentPage │
                    │ lastReadAt  │
                    │ favorite    │
                    └─────────────┘
```

### BaseEntity

All entities extend `BaseEntity` which provides:

```java
@MappedSuperclass
public abstract class BaseEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;                    // Globally unique identifier

    private LocalDateTime createdAt;    // Auto-set on persist
    private LocalDateTime updatedAt;    // Auto-set on update

    @Version
    private Long version;               // Optimistic locking
}
```

### Key Entity Features

| Entity       | Key Features                                                                 |
| ------------ | ---------------------------------------------------------------------------- |
| **Book**     | Supports digital (PDF/EPUB) and physical copies, reading progress, favorites |
| **Author**   | Many-to-many with Book, biographical data                                    |
| **Category** | Self-referential hierarchy (parent/children), materialized path pattern      |
| **Label**    | Simple tagging with custom colors, unique names                              |

---

## Data Access Layer (DAO)

### GenericDAO Interface

Defines standard CRUD operations for all entities:

```java
public interface GenericDAO<T, ID> {
    T save(T entity);
    T update(T entity);
    Optional<T> findById(ID id);
    List<T> findAll();
    List<T> findAll(int page, int pageSize);
    List<T> findAll(int page, int pageSize, String sortBy, boolean ascending);
    long count();
    void deleteById(ID id);
    void delete(T entity);
    boolean existsById(ID id);
    void flush();
}
```

### AbstractDAO Implementation

Uses JPA Criteria API for type-safe queries:

```java
public abstract class AbstractDAO<T, ID> implements GenericDAO<T, ID> {
    protected final Class<T> entityClass;

    protected abstract EntityManager getEntityManager();

    @Override
    public T save(T entity) {
        getEntityManager().persist(entity);
        return entity;
    }

    @Override
    public List<T> findAll(int page, int pageSize, String sortBy, boolean asc) {
        CriteriaBuilder cb = getEntityManager().getCriteriaBuilder();
        CriteriaQuery<T> cq = cb.createQuery(entityClass);
        Root<T> root = cq.from(entityClass);

        if (sortBy != null) {
            cq.orderBy(asc ? cb.asc(root.get(sortBy)) : cb.desc(root.get(sortBy)));
        }

        return getEntityManager().createQuery(cq)
            .setFirstResult(page * pageSize)
            .setMaxResults(pageSize)
            .getResultList();
    }
}
```

### BookDAO Specialized Queries

```java
public interface BookDAO extends GenericDAO<Book, UUID> {
    List<Book> findByTitleContaining(String title, int page, int pageSize);
    List<Book> findByAuthorId(UUID authorId, int page, int pageSize);
    List<Book> findByCategoryId(UUID categoryId, int page, int pageSize);
    List<Book> findByLabelId(UUID labelId, int page, int pageSize);
    List<Book> findFavorites(int page, int pageSize);
    List<Book> findByFormat(BookFormat format, int page, int pageSize);
    List<Book> findOutOfStock();
    List<Book> findLowStock(int threshold);
    List<Book> findRecentlyAdded(int limit);
    List<Book> findRecentlyRead(int limit);
    List<Book> search(String query, int page, int pageSize);
    List<Book> findWithFilters(BookFilterCriteria criteria, int page, int pageSize);
}
```

---

## Service Layer

### Service Interface Design

Services define business operations and handle:

-   Input validation
-   Business rule enforcement
-   Transaction coordination
-   Cross-cutting concerns (logging, exceptions)

```java
public interface BookService extends GenericService<Book, BookDTO> {
    // File operations
    Book uploadBookFile(UUID bookId, InputStream inputStream, String fileName, long fileSize);
    Book uploadCoverImage(UUID bookId, InputStream inputStream, String fileName);
    Optional<String> getBookFilePath(UUID bookId);

    // Reading progress
    Book updateReadingProgress(UUID bookId, int currentPage);

    // Favorites
    Book toggleFavorite(UUID bookId);

    // Search & filtering
    List<Book> search(String query, int page, int pageSize);
    List<Book> findWithFilters(BookFilterCriteria criteria, int page, int pageSize);

    // Author/Category/Label queries
    List<Book> findByAuthor(UUID authorId, int page, int pageSize);
    List<Book> findByCategory(UUID categoryId, int page, int pageSize);
    List<Book> findByLabel(UUID labelId, int page, int pageSize);

    // Inventory
    List<Book> findOutOfStock();
    List<Book> findLowStock(int threshold);
}
```

### BookServiceImpl Business Logic

```java
public class BookServiceImpl implements BookService {
    private final BookDAO bookDAO;
    private final AuthorDAO authorDAO;
    private final CategoryDAO categoryDAO;
    private final LabelDAO labelDAO;
    private final FileStorageService fileStorageService;

    @Override
    public Book create(BookDTO dto) throws ValidationException, ServiceException {
        // 1. Validate input
        validateBookDTO(dto);

        // 2. Create entity from DTO
        Book book = new Book(dto.getTitle());
        mapDtoToEntity(dto, book);

        // 3. Handle relationships
        if (dto.getAuthorIds() != null) {
            for (UUID authorId : dto.getAuthorIds()) {
                authorDAO.findById(authorId).ifPresent(book::addAuthor);
            }
        }

        if (dto.getCategoryIds() != null) {
            for (UUID categoryId : dto.getCategoryIds()) {
                categoryDAO.findById(categoryId).ifPresent(book::addCategory);
            }
        }

        // Labels can be created on-the-fly
        if (dto.getLabelNames() != null) {
            for (String labelName : dto.getLabelNames()) {
                Label label = labelDAO.getOrCreate(labelName);
                book.addLabel(label);
            }
        }

        // 4. Persist and return
        return bookDAO.save(book);
    }

    @Override
    public Book uploadBookFile(UUID bookId, InputStream inputStream,
                                String fileName, long fileSize) throws ServiceException {
        Book book = bookDAO.findById(bookId)
            .orElseThrow(() -> new ServiceException("Book not found", ErrorCode.NOT_FOUND));

        // Validate format
        BookFormat format = BookFormat.fromExtension(getFileExtension(fileName));

        // Delete existing file if present
        if (book.getFilePath() != null) {
            fileStorageService.deleteFile(book.getFilePath());
        }

        // Store new file
        String storedPath = fileStorageService.storeBookFile(inputStream, bookId.toString(), format);

        book.setFilePath(storedPath);
        book.setFileSize(fileSize);
        book.setFormat(format);

        return bookDAO.update(book);
    }
}
```

### DTO Pattern

DTOs decouple the web layer from domain entities:

```java
public class BookDTO {
    private String title;
    private String subtitle;
    private String description;
    private String isbn;
    private Integer publicationYear;
    private String publisher;
    private String language;
    private Integer pageCount;
    private BookFormat format;
    private boolean physical;
    private Integer physicalQuantity;
    private String shelfLocation;
    private boolean favorite;

    // Relationships by ID (not full objects)
    private Set<UUID> authorIds;
    private Set<UUID> categoryIds;
    private Set<String> labelNames;  // Labels created on-the-fly
}
```

---

## Web Layer

### Servlet Architecture

All servlets extend `BaseServlet` which provides common utilities:

```java
public abstract class BaseServlet extends HttpServlet {
    protected static final int DEFAULT_PAGE_SIZE = 20;
    protected static final String JSP_BASE_PATH = "/WEB-INF/views/";

    // Forward to JSP view
    protected void forward(HttpServletRequest req, HttpServletResponse resp, String viewName);

    // Parameter parsing utilities
    protected Optional<UUID> getUUIDParam(HttpServletRequest request, String param);
    protected int getIntParam(HttpServletRequest request, String param, int defaultValue);
    protected boolean getBooleanParam(HttpServletRequest request, String param);

    // Pagination helpers
    protected int getPage(HttpServletRequest request);
    protected int getPageSize(HttpServletRequest request);
    protected void setPaginationAttributes(HttpServletRequest req, int page, int pageSize, long total);

    // Error handling
    protected void handleServiceException(HttpServletRequest req, HttpServletResponse resp,
                                          ServiceException e);
}
```

### URL Routing

Configured in `web.xml`:

| URL Pattern        | Servlet             | Purpose              |
| ------------------ | ------------------- | -------------------- |
| `/books`           | BookListServlet     | List all books       |
| `/books/search`    | BookListServlet     | Search books         |
| `/books/favorites` | BookListServlet     | Favorite books       |
| `/book/*`          | BookCrudServlet     | Book CRUD operations |
| `/read/*`          | BookReaderServlet   | PDF/EPUB reader      |
| `/authors`         | AuthorListServlet   | List authors         |
| `/author/*`        | AuthorCrudServlet   | Author CRUD          |
| `/categories`      | CategoryListServlet | List categories      |
| `/category/*`      | CategoryCrudServlet | Category CRUD        |
| `/labels`          | LabelListServlet    | List labels          |
| `/label/*`         | LabelCrudServlet    | Label CRUD           |
| `/`                | DashboardServlet    | Dashboard            |

### BookCrudServlet Example

```java
@MultipartConfig(maxFileSize = 100 * 1024 * 1024)  // 100MB
public class BookCrudServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) {
        List<String> segments = getPathSegments(request);

        if ("new".equals(segments.get(0))) {
            showCreateForm(request, response);
            return;
        }

        UUID bookId = parseUUID(segments.get(0));
        String action = segments.size() > 1 ? segments.get(1) : "view";

        switch (action) {
            case "edit" -> showEditForm(request, response, bookId);
            default -> showBookDetails(request, response, bookId);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) {
        // Handle: create, update, delete, favorite, upload
    }
}
```

### Filters

**EncodingFilter**: Sets UTF-8 encoding for all requests

**TransactionFilter**:

-   Sets up MDC logging context
-   Logs request timing
-   (Can manage JPA transactions in production mode)

---

## Business Logic

### Book Management

1. **Create Book**

    - Validate required fields (title)
    - Map DTO to entity
    - Resolve author/category/label relationships
    - Persist to database

2. **Upload Book File**

    - Validate file format (PDF/EPUB only)
    - Delete existing file if present
    - Store file to filesystem
    - Update book metadata (path, size, format)

3. **Upload Cover Image**
    - Validate image format
    - Delete existing cover if present
    - Store and resize image
    - Update book cover path

### Reading Progress

```java
public Book updateReadingProgress(UUID bookId, int currentPage) {
    Book book = findById(bookId);
    book.setCurrentPage(currentPage);
    book.setLastReadAt(LocalDate.now());
    return bookDAO.update(book);
}
```

### Advanced Filtering

```java
public class BookFilterCriteria {
    private String titleQuery;
    private UUID authorId;
    private UUID categoryId;
    private Set<UUID> labelIds;
    private BookFormat format;
    private String language;
    private Boolean favorite;
    private Boolean physical;
    private Integer minYear;
    private Integer maxYear;
    private String sortBy;
    private boolean ascending;
}
```

### Category Hierarchy

Categories use the **Materialized Path** pattern:

```java
public class Category extends BaseEntity {
    private Category parent;
    private List<Category> children;
    private String path;    // "Fiction/Sci-Fi/Space Opera"
    private Integer depth;  // 2

    public void updatePath() {
        if (parent == null) {
            this.path = name;
            this.depth = 0;
        } else {
            this.path = parent.getPath() + "/" + name;
            this.depth = parent.getDepth() + 1;
        }
    }
}
```

### Label Get-or-Create

Labels are created on-the-fly if they don't exist:

```java
public Label getOrCreate(String name) {
    String normalizedName = name.toLowerCase().trim();
    return findByName(normalizedName)
        .orElseGet(() -> save(new Label(normalizedName)));
}
```

---

## Database Schema

### Tables Overview

| Table             | Purpose                 |
| ----------------- | ----------------------- |
| `books`           | Core book data          |
| `authors`         | Author information      |
| `categories`      | Hierarchical categories |
| `labels`          | Free-form tags          |
| `book_authors`    | M:N junction table      |
| `book_categories` | M:N junction table      |
| `book_labels`     | M:N junction table      |

### Key Indexes

```sql
-- Books
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_books_format ON books(format);
CREATE INDEX idx_books_favorite ON books(is_favorite);
CREATE INDEX idx_books_title_fts ON books USING gin(to_tsvector('english', title));

-- Categories (hierarchy queries)
CREATE INDEX idx_categories_parent ON categories(parent_id);
CREATE INDEX idx_categories_path ON categories(path);
CREATE INDEX idx_categories_depth ON categories(depth);

-- Junction tables
CREATE INDEX idx_book_authors_author ON book_authors(author_id);
CREATE INDEX idx_book_categories_category ON book_categories(category_id);
CREATE INDEX idx_book_labels_label ON book_labels(label_id);
```

---

## Request Lifecycle

```
┌─────────────────────────────────────────────────────────────────┐
│                        HTTP Request                              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      EncodingFilter                              │
│              Set request/response encoding to UTF-8              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    TransactionFilter                             │
│         Set up MDC context, log request, manage transactions     │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                         Servlet                                  │
│  1. Parse request parameters                                     │
│  2. Call service layer                                           │
│  3. Set request attributes                                       │
│  4. Forward to JSP                                               │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Service Layer                               │
│  1. Validate input                                               │
│  2. Execute business logic                                       │
│  3. Call DAO for persistence                                     │
│  4. Return result                                                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        DAO Layer                                 │
│  1. Get EntityManager                                            │
│  2. Execute JPA query                                            │
│  3. Return entities                                              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                       JSP Rendering                              │
│  1. Evaluate JSTL/EL expressions                                 │
│  2. Generate HTML                                                │
│  3. Return response                                              │
└─────────────────────────────────────────────────────────────────┘
```

---

## File Storage

### Storage Structure

```
/var/lib/bibliotheca/storage/
├── books/
│   ├── {book-uuid}.pdf
│   └── {book-uuid}.epub
└── covers/
    └── {book-uuid}.jpg
```

### FileStorageService

```java
public interface FileStorageService {
    String storeBookFile(InputStream input, String bookId, BookFormat format);
    String storeCoverImage(InputStream input, String bookId, String extension);
    Optional<InputStream> getFile(String filePath);
    boolean deleteFile(String filePath);
    Path getStorageBasePath();
}
```

### Supported Formats

| Type         | Formats             | Max Size |
| ------------ | ------------------- | -------- |
| Book Files   | PDF, EPUB           | 100 MB   |
| Cover Images | JPG, PNG, GIF, WebP | 5 MB     |

---

## Configuration

### persistence.xml

Key Hibernate settings:

```xml
<properties>
    <!-- Database -->
    <property name="jakarta.persistence.jdbc.url"
              value="jdbc:postgresql://localhost:5432/bibliotheca"/>

    <!-- Connection Pool -->
    <property name="hibernate.hikari.minimumIdle" value="5"/>
    <property name="hibernate.hikari.maximumPoolSize" value="20"/>

    <!-- Performance -->
    <property name="hibernate.jdbc.batch_size" value="25"/>
    <property name="hibernate.default_batch_fetch_size" value="16"/>

    <!-- Schema -->
    <property name="hibernate.hbm2ddl.auto" value="update"/>
</properties>
```

### web.xml Context Parameters

```xml
<context-param>
    <param-name>storage.basePath</param-name>
    <param-value>/var/lib/bibliotheca/storage</param-value>
</context-param>
```

---

## Summary

Bibliotheca is a well-structured Jakarta EE application following enterprise patterns:

-   **Separation of Concerns**: Clear boundaries between presentation, business, and data layers
-   **Dependency Inversion**: Services depend on DAO interfaces, not implementations
-   **DRY Principle**: Base classes (`BaseEntity`, `AbstractDAO`, `BaseServlet`) reduce code duplication
-   **Type Safety**: JPA Criteria API and generics provide compile-time checking
-   **Scalability**: Connection pooling, batch processing, and efficient queries
-   **Maintainability**: Clean package structure and consistent coding patterns
