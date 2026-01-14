-- ============================================
-- BIBLIOTHECA - Database Schema
-- PostgreSQL
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- Authors Table
-- ============================================
CREATE TABLE authors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    biography TEXT,
    nationality VARCHAR(100),
    birth_year INTEGER,
    death_year INTEGER,
    image_url VARCHAR(500),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    version INTEGER DEFAULT 0 NOT NULL
);

CREATE INDEX idx_authors_name ON authors(name);
CREATE INDEX idx_authors_nationality ON authors(nationality);

-- ============================================
-- Categories Table (Hierarchical)
-- ============================================
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    parent_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    path VARCHAR(1000) NOT NULL DEFAULT '',
    depth INTEGER DEFAULT 0 NOT NULL,
    icon VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    version INTEGER DEFAULT 0 NOT NULL,
    CONSTRAINT uk_categories_name_parent UNIQUE (name, parent_id)
);

CREATE INDEX idx_categories_parent ON categories(parent_id);
CREATE INDEX idx_categories_path ON categories(path);
CREATE INDEX idx_categories_depth ON categories(depth);

-- ============================================
-- Labels Table
-- ============================================
CREATE TABLE labels (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) NOT NULL UNIQUE,
    color VARCHAR(7) NOT NULL DEFAULT '#6366f1',
    description VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    version INTEGER DEFAULT 0 NOT NULL
);

CREATE INDEX idx_labels_name ON labels(name);

-- ============================================
-- Books Table
-- ============================================
CREATE TABLE books (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(500) NOT NULL,
    subtitle VARCHAR(500),
    description TEXT,
    isbn VARCHAR(20),
    publisher VARCHAR(255),
    publication_year INTEGER,
    language VARCHAR(10) DEFAULT 'en',
    page_count INTEGER,
    
    -- Format and Files
    format VARCHAR(10) NOT NULL CHECK (format IN ('PDF', 'EPUB')),
    file_path VARCHAR(1000),
    cover_path VARCHAR(1000),
    file_size BIGINT,
    
    -- Reading Progress
    current_page INTEGER DEFAULT 0,
    last_read_at TIMESTAMP WITH TIME ZONE,
    
    -- Favorites
    is_favorite BOOLEAN DEFAULT FALSE NOT NULL,
    
    -- Physical Book Inventory
    has_physical_copy BOOLEAN DEFAULT FALSE NOT NULL,
    physical_location VARCHAR(255),
    physical_condition VARCHAR(50),
    physical_copies INTEGER DEFAULT 0,
    
    -- Metadata
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    version INTEGER DEFAULT 0 NOT NULL
);

CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_books_format ON books(format);
CREATE INDEX idx_books_favorite ON books(is_favorite);
CREATE INDEX idx_books_publication_year ON books(publication_year);
CREATE INDEX idx_books_last_read ON books(last_read_at);
CREATE INDEX idx_books_has_physical ON books(has_physical_copy);

-- Full text search index
CREATE INDEX idx_books_title_fts ON books USING gin(to_tsvector('english', title));
CREATE INDEX idx_books_description_fts ON books USING gin(to_tsvector('english', COALESCE(description, '')));

-- ============================================
-- Book-Author Junction Table (Many-to-Many)
-- ============================================
CREATE TABLE book_authors (
    book_id UUID NOT NULL REFERENCES books(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES authors(id) ON DELETE CASCADE,
    author_order INTEGER DEFAULT 0,
    PRIMARY KEY (book_id, author_id)
);

CREATE INDEX idx_book_authors_author ON book_authors(author_id);

-- ============================================
-- Book-Category Junction Table (Many-to-Many)
-- ============================================
CREATE TABLE book_categories (
    book_id UUID NOT NULL REFERENCES books(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, category_id)
);

CREATE INDEX idx_book_categories_category ON book_categories(category_id);

-- ============================================
-- Book-Label Junction Table (Many-to-Many)
-- ============================================
CREATE TABLE book_labels (
    book_id UUID NOT NULL REFERENCES books(id) ON DELETE CASCADE,
    label_id UUID NOT NULL REFERENCES labels(id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, label_id)
);

CREATE INDEX idx_book_labels_label ON book_labels(label_id);

-- ============================================
-- Trigger for updated_at
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_books_updated_at
    BEFORE UPDATE ON books
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_authors_updated_at
    BEFORE UPDATE ON authors
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_categories_updated_at
    BEFORE UPDATE ON categories
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_labels_updated_at
    BEFORE UPDATE ON labels
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- Trigger for Category Path
-- ============================================
CREATE OR REPLACE FUNCTION update_category_path()
RETURNS TRIGGER AS $$
DECLARE
    parent_path VARCHAR(1000);
    parent_depth INTEGER;
BEGIN
    IF NEW.parent_id IS NULL THEN
        NEW.path = NEW.id::text;
        NEW.depth = 0;
    ELSE
        SELECT path, depth INTO parent_path, parent_depth
        FROM categories WHERE id = NEW.parent_id;
        
        NEW.path = parent_path || '/' || NEW.id::text;
        NEW.depth = parent_depth + 1;
    END IF;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_category_path_trigger
    BEFORE INSERT OR UPDATE ON categories
    FOR EACH ROW
    EXECUTE FUNCTION update_category_path();

-- ============================================
-- Sample Data
-- ============================================

-- Insert sample categories
INSERT INTO categories (id, name, description, icon) VALUES
    ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'Fiction', 'Fictional works and novels', '📖'),
    ('b2c3d4e5-f6a7-8901-bcde-f12345678901', 'Non-Fiction', 'Educational and factual books', '📚'),
    ('c3d4e5f6-a7b8-9012-cdef-123456789012', 'Technology', 'Programming and tech books', '💻'),
    ('d4e5f6a7-b8c9-0123-def0-234567890123', 'Science', 'Scientific literature', '🔬');

-- Insert sample subcategories
INSERT INTO categories (name, description, parent_id, icon) VALUES
    ('Science Fiction', 'Sci-fi novels and stories', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890', '🚀'),
    ('Fantasy', 'Fantasy novels and series', 'a1b2c3d4-e5f6-7890-abcd-ef1234567890', '🧙'),
    ('Programming', 'Programming languages and practices', 'c3d4e5f6-a7b8-9012-cdef-123456789012', '👨‍💻'),
    ('Web Development', 'Web technologies and frameworks', 'c3d4e5f6-a7b8-9012-cdef-123456789012', '🌐');

-- Insert sample labels
INSERT INTO labels (name, color, description) VALUES
    ('Must Read', '#ef4444', 'Essential reading'),
    ('Currently Reading', '#3b82f6', 'Books in progress'),
    ('To Read', '#22c55e', 'Reading list'),
    ('Reference', '#f59e0b', 'Reference materials'),
    ('Classic', '#8b5cf6', 'Classic literature');

-- Insert sample authors
INSERT INTO authors (id, name, biography, nationality, birth_year) VALUES
    ('11111111-1111-1111-1111-111111111111', 'Robert C. Martin', 'Software engineer and author known for promoting Agile and Clean Code practices.', 'American', 1952),
    ('22222222-2222-2222-2222-222222222222', 'Martin Fowler', 'Software developer, author and international speaker on software development.', 'British', 1963),
    ('33333333-3333-3333-3333-333333333333', 'Joshua Bloch', 'Software engineer and author. Former chief Java architect at Google.', 'American', 1961);

-- ============================================
-- Useful Views
-- ============================================

-- View: Books with author names
CREATE OR REPLACE VIEW v_books_with_authors AS
SELECT 
    b.*,
    STRING_AGG(a.name, ', ' ORDER BY ba.author_order) as author_names
FROM books b
LEFT JOIN book_authors ba ON b.id = ba.book_id
LEFT JOIN authors a ON ba.author_id = a.id
GROUP BY b.id;

-- View: Category tree
CREATE OR REPLACE VIEW v_category_tree AS
SELECT 
    c.*,
    p.name as parent_name,
    (SELECT COUNT(*) FROM book_categories bc WHERE bc.category_id = c.id) as book_count
FROM categories c
LEFT JOIN categories p ON c.parent_id = p.id
ORDER BY c.path;

-- View: Reading statistics
CREATE OR REPLACE VIEW v_reading_stats AS
SELECT 
    COUNT(*) as total_books,
    COUNT(*) FILTER (WHERE current_page > 0 AND current_page < page_count) as in_progress,
    COUNT(*) FILTER (WHERE current_page >= page_count AND page_count > 0) as completed,
    COUNT(*) FILTER (WHERE is_favorite) as favorites,
    COUNT(*) FILTER (WHERE has_physical_copy) as physical_books,
    SUM(page_count) as total_pages,
    SUM(current_page) as pages_read
FROM books;

-- ============================================
-- Grant Permissions (adjust as needed)
-- ============================================
-- GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO bibliotheca;
-- GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO bibliotheca;
