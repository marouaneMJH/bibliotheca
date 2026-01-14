package com.bibliotheca.service.impl;

import com.bibliotheca.domain.entity.*;
import com.bibliotheca.persistence.dao.*;
import com.bibliotheca.persistence.dao.mock.*;
import com.bibliotheca.service.BookService;
import com.bibliotheca.service.FileStorageService;
import com.bibliotheca.service.dto.BookDTO;
import com.bibliotheca.service.exception.ServiceException;
import com.bibliotheca.service.exception.ServiceException.ErrorCode;
import com.bibliotheca.service.exception.ValidationException;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.InputStream;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Implementation of BookService.
 * Contains all business logic for book operations.
 */
public class BookServiceImpl implements BookService {

    private static final Logger logger = LoggerFactory.getLogger(BookServiceImpl.class);

    private final BookDAO bookDAO;
    private final AuthorDAO authorDAO;
    private final CategoryDAO categoryDAO;
    private final LabelDAO labelDAO;
    private final FileStorageService fileStorageService;

    public BookServiceImpl() {
        this.bookDAO = new MockBookDAO();
        this.authorDAO = new MockAuthorDAO();
        this.categoryDAO = new MockCategoryDAO();
        this.labelDAO = new MockLabelDAO();
        this.fileStorageService = new FileStorageServiceImpl();
    }

    // Constructor for dependency injection (testing)
    public BookServiceImpl(BookDAO bookDAO, AuthorDAO authorDAO, 
                           CategoryDAO categoryDAO, LabelDAO labelDAO,
                           FileStorageService fileStorageService) {
        this.bookDAO = bookDAO;
        this.authorDAO = authorDAO;
        this.categoryDAO = categoryDAO;
        this.labelDAO = labelDAO;
        this.fileStorageService = fileStorageService;
    }

    @Override
    public Book create(BookDTO dto) throws ValidationException, ServiceException {
        validateBookDTO(dto);

        logger.info("Creating new book: {}", dto.getTitle());

        Book book = new Book(dto.getTitle());
        mapDtoToEntity(dto, book);

        // Handle relationships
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

        if (dto.getLabelNames() != null) {
            for (String labelName : dto.getLabelNames()) {
                Label label = labelDAO.getOrCreate(labelName);
                book.addLabel(label);
            }
        }

        Book saved = bookDAO.save(book);
        logger.info("Book created with ID: {}", saved.getId());
        return saved;
    }

    @Override
    public Book update(UUID id, BookDTO dto) throws ValidationException, ServiceException {
        validateBookDTO(dto);

        Book book = bookDAO.findById(id)
                .orElseThrow(() -> new ServiceException("Book not found: " + id, ErrorCode.NOT_FOUND));

        logger.info("Updating book: {}", id);

        mapDtoToEntity(dto, book);

        // Update relationships if provided
        if (dto.getAuthorIds() != null) {
            book.getAuthors().clear();
            for (UUID authorId : dto.getAuthorIds()) {
                authorDAO.findById(authorId).ifPresent(book::addAuthor);
            }
        }

        if (dto.getCategoryIds() != null) {
            book.getCategories().clear();
            for (UUID categoryId : dto.getCategoryIds()) {
                categoryDAO.findById(categoryId).ifPresent(book::addCategory);
            }
        }

        if (dto.getLabelNames() != null) {
            book.getLabels().clear();
            for (String labelName : dto.getLabelNames()) {
                Label label = labelDAO.getOrCreate(labelName);
                book.addLabel(label);
            }
        }

        return bookDAO.update(book);
    }

    @Override
    public Optional<Book> findById(UUID id) {
        return bookDAO.findById(id);
    }

    @Override
    public List<Book> findAll(int page, int pageSize) {
        return bookDAO.findAll(page, pageSize, "createdAt", false);
    }

    @Override
    public long count() {
        return bookDAO.count();
    }

    @Override
    public void delete(UUID id) throws ServiceException {
        Book book = bookDAO.findById(id)
                .orElseThrow(() -> new ServiceException("Book not found: " + id, ErrorCode.NOT_FOUND));

        logger.info("Deleting book: {}", id);

        // Delete associated files
        if (book.getFilePath() != null) {
            fileStorageService.deleteFile(book.getFilePath());
        }
        if (book.getCoverImagePath() != null) {
            fileStorageService.deleteFile(book.getCoverImagePath());
        }

        bookDAO.delete(book);
    }

    @Override
    public Book uploadBookFile(UUID bookId, InputStream inputStream, String fileName, long fileSize)
            throws ServiceException {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));

        // Validate file format
        BookFormat format;
        try {
            String extension = getFileExtension(fileName);
            format = BookFormat.fromExtension(extension);
        } catch (IllegalArgumentException e) {
            throw new ServiceException("Unsupported file format. Only PDF and EPUB are supported.",
                    ErrorCode.UNSUPPORTED_FORMAT);
        }

        logger.info("Uploading {} file for book: {}", format, bookId);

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

    @Override
    public Book uploadCoverImage(UUID bookId, InputStream inputStream, String fileName)
            throws ServiceException {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));

        logger.info("Uploading cover image for book: {}", bookId);

        // Delete existing cover if present
        if (book.getCoverImagePath() != null) {
            fileStorageService.deleteFile(book.getCoverImagePath());
        }

        // Store new cover
        String extension = getFileExtension(fileName);
        String storedPath = fileStorageService.storeCoverImage(inputStream, bookId.toString(), extension);

        book.setCoverImagePath(storedPath);

        return bookDAO.update(book);
    }

    @Override
    public Optional<String> getBookFilePath(UUID bookId) {
        return bookDAO.findById(bookId)
                .map(Book::getFilePath);
    }

    @Override
    public Book updateReadingProgress(UUID bookId, int currentPage) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));

        book.setCurrentPage(currentPage);
        book.setLastReadAt(LocalDate.now());

        return bookDAO.update(book);
    }

    @Override
    public Book toggleFavorite(UUID bookId) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));

        book.setFavorite(!book.isFavorite());

        return bookDAO.update(book);
    }

    @Override
    public List<Book> search(String query, int page, int pageSize) {
        return bookDAO.search(query, page, pageSize);
    }

    @Override
    public List<Book> findWithFilters(BookFilterCriteria criteria, int page, int pageSize) {
        return bookDAO.findWithFilters(criteria, page, pageSize);
    }

    @Override
    public long countWithFilters(BookFilterCriteria criteria) {
        return bookDAO.countWithFilters(criteria);
    }

    @Override
    public List<Book> findByAuthor(UUID authorId, int page, int pageSize) {
        return bookDAO.findByAuthorId(authorId, page, pageSize);
    }

    @Override
    public List<Book> findByCategory(UUID categoryId, int page, int pageSize) {
        return bookDAO.findByCategoryId(categoryId, page, pageSize);
    }

    @Override
    public List<Book> findByLabel(UUID labelId, int page, int pageSize) {
        return bookDAO.findByLabelId(labelId, page, pageSize);
    }

    @Override
    public List<Book> findRecentlyAdded(int limit) {
        return bookDAO.findRecentlyAdded(limit);
    }

    @Override
    public List<Book> findRecentlyRead(int limit) {
        return bookDAO.findRecentlyRead(limit);
    }

    @Override
    public List<Book> findFavorites(int page, int pageSize) {
        return bookDAO.findFavorites(page, pageSize);
    }

    @Override
    public Book addAuthor(UUID bookId, UUID authorId) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));
        Author author = authorDAO.findById(authorId)
                .orElseThrow(() -> new ServiceException("Author not found: " + authorId, ErrorCode.NOT_FOUND));

        book.addAuthor(author);
        return bookDAO.update(book);
    }

    @Override
    public Book removeAuthor(UUID bookId, UUID authorId) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));
        Author author = authorDAO.findById(authorId)
                .orElseThrow(() -> new ServiceException("Author not found: " + authorId, ErrorCode.NOT_FOUND));

        book.removeAuthor(author);
        return bookDAO.update(book);
    }

    @Override
    public Book addCategory(UUID bookId, UUID categoryId) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));
        Category category = categoryDAO.findById(categoryId)
                .orElseThrow(() -> new ServiceException("Category not found: " + categoryId, ErrorCode.NOT_FOUND));

        book.addCategory(category);
        return bookDAO.update(book);
    }

    @Override
    public Book removeCategory(UUID bookId, UUID categoryId) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));
        Category category = categoryDAO.findById(categoryId)
                .orElseThrow(() -> new ServiceException("Category not found: " + categoryId, ErrorCode.NOT_FOUND));

        book.removeCategory(category);
        return bookDAO.update(book);
    }

    @Override
    public Book addLabel(UUID bookId, String labelName) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));

        Label label = labelDAO.getOrCreate(labelName);
        book.addLabel(label);

        return bookDAO.update(book);
    }

    @Override
    public Book removeLabel(UUID bookId, UUID labelId) {
        Book book = bookDAO.findById(bookId)
                .orElseThrow(() -> new ServiceException("Book not found: " + bookId, ErrorCode.NOT_FOUND));
        Label label = labelDAO.findById(labelId)
                .orElseThrow(() -> new ServiceException("Label not found: " + labelId, ErrorCode.NOT_FOUND));

        book.removeLabel(label);
        return bookDAO.update(book);
    }

    // Private helper methods

    private void validateBookDTO(BookDTO dto) throws ValidationException {
        ValidationException.Builder errors = new ValidationException.Builder();

        if (dto.getTitle() == null || dto.getTitle().isBlank()) {
            errors.addError("title", "Title is required");
        } else if (dto.getTitle().length() > 500) {
            errors.addError("title", "Title must be 500 characters or less");
        }

        if (dto.getPublicationYear() != null) {
            int currentYear = java.time.Year.now().getValue();
            if (dto.getPublicationYear() < 0 || dto.getPublicationYear() > currentYear + 1) {
                errors.addError("publicationYear", "Invalid publication year");
            }
        }

        if (dto.getIsbn() != null && !dto.getIsbn().isBlank()) {
            if (!isValidIsbn(dto.getIsbn())) {
                errors.addError("isbn", "Invalid ISBN format");
            }
        }

        if (dto.isPhysical() && dto.getPhysicalQuantity() != null && dto.getPhysicalQuantity() < 0) {
            errors.addError("physicalQuantity", "Physical quantity cannot be negative");
        }

        errors.throwIfHasErrors();
    }

    private void mapDtoToEntity(BookDTO dto, Book book) {
        book.setTitle(dto.getTitle());
        book.setSubtitle(dto.getSubtitle());
        book.setDescription(dto.getDescription());
        book.setIsbn(dto.getIsbn());
        book.setPublicationYear(dto.getPublicationYear());
        book.setPublisher(dto.getPublisher());
        book.setLanguage(dto.getLanguage() != null ? dto.getLanguage() : "en");
        book.setPageCount(dto.getPageCount());
        book.setPhysical(dto.isPhysical());
        book.setPhysicalQuantity(dto.isPhysical() ? dto.getPhysicalQuantity() : 0);
        book.setShelfLocation(dto.getShelfLocation());
        book.setFavorite(dto.isFavorite());
    }

    private boolean isValidIsbn(String isbn) {
        String cleaned = isbn.replaceAll("[\\s-]", "");
        return cleaned.length() == 10 || cleaned.length() == 13;
    }

    private String getFileExtension(String fileName) {
        int lastDot = fileName.lastIndexOf('.');
        if (lastDot > 0) {
            return fileName.substring(lastDot);
        }
        return "";
    }
}
