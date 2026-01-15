# 📚 Bibliotheca

A production-grade personal library management web application built with Jakarta EE 10.

![Java](https://img.shields.io/badge/Java-21-orange)
![Jakarta EE](https://img.shields.io/badge/Jakarta%20EE-10-blue)
![Hibernate](https://img.shields.io/badge/Hibernate-6.4-green)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-blue)
![License](https://img.shields.io/badge/License-MIT-yellow)

## Overview

Bibliotheca is a full-featured library management system that helps you organize, read, and track your book collection. It supports both digital (PDF/EPUB) and physical books with a modern, responsive UI.

## Features

-   **Book Management** - Add, edit, delete, and organize books with rich metadata
-   **Digital Reading** - Built-in PDF and EPUB readers with progress tracking
-   **Author Management** - Track authors with biographies and bibliographies
-   **Hierarchical Categories** - Organize books with nested category trees
-   **Custom Labels** - Tag books with color-coded labels for flexible organization
-   **Physical Inventory** - Track physical copies, locations, and stock levels
-   **Advanced Search** - Filter by title, author, category, format, and more
-   **Favorites** - Mark and quickly access your favorite books
-   **Reading Progress** - Track current page and reading history
-   **Responsive Design** - Dark-themed UI that works on desktop and mobile

## Screenshots

_Coming soon_

## Technology Stack

| Component       | Technology         |
| --------------- | ------------------ |
| Language        | Java 21            |
| Platform        | Jakarta EE 10      |
| Web Server      | Apache Tomcat 10.x |
| ORM             | Hibernate 6.4      |
| Database        | PostgreSQL 15+     |
| Connection Pool | HikariCP 5.1       |
| View Layer      | JSP + JSTL 3.0     |
| Build Tool      | Maven 3.9+         |

## Prerequisites

-   Java 21 or higher
-   Apache Tomcat 10.x
-   PostgreSQL 15+
-   Maven 3.9+

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/marouaneMJH/bibliotheca.git
cd bibliotheca
```

### 2. Set up the database

```bash
# Create database and user
sudo -u postgres psql
CREATE DATABASE bibliotheca;
CREATE USER bibliotheca WITH PASSWORD 'bibliotheca_secret';
GRANT ALL PRIVILEGES ON DATABASE bibliotheca TO bibliotheca;
\q

# Initialize schema (optional - Hibernate can auto-create)
psql -U bibliotheca -d bibliotheca -f src/main/resources/db/schema.sql
```

### 3. Configure the application

Edit `src/main/resources/META-INF/persistence.xml` if needed:

```xml
<property name="jakarta.persistence.jdbc.url"
          value="jdbc:postgresql://localhost:5432/bibliotheca"/>
<property name="jakarta.persistence.jdbc.user" value="bibliotheca"/>
<property name="jakarta.persistence.jdbc.password" value="bibliotheca_secret"/>
```

### 4. Create storage directory

```bash
sudo mkdir -p /var/lib/bibliotheca/storage/{books,covers}
sudo chown -R tomcat:tomcat /var/lib/bibliotheca
```

### 5. Build the application

```bash
mvn clean package
```

### 6. Deploy to Tomcat

```bash
# Copy WAR to Tomcat webapps
cp target/bibliotheca.war $CATALINA_HOME/webapps/

# Or use the Makefile
make deploy
```

### 7. Access the application

Open your browser and navigate to:

```
http://localhost:8080/bibliotheca
```

## Project Structure

```
bibliotheca/
├── src/main/
│   ├── java/com/bibliotheca/
│   │   ├── domain/entity/      # JPA Entities
│   │   ├── persistence/dao/    # Data Access Objects
│   │   ├── service/            # Business Logic
│   │   └── web/                # Servlets & Filters
│   ├── resources/
│   │   ├── META-INF/           # JPA configuration
│   │   └── db/                 # SQL scripts
│   └── webapp/
│       ├── static/             # CSS, JS, images
│       └── WEB-INF/views/      # JSP templates
├── pom.xml
├── Makefile
└── ARCHITECTURE.md             # Detailed architecture docs
```

## Usage

### Adding a Book

1. Click **"Add Book"** from the books list
2. Fill in the book details (title, author, etc.)
3. Upload a PDF or EPUB file (optional)
4. Upload a cover image (optional)
5. Assign categories and labels
6. Click **"Create Book"**

### Reading a Book

1. Navigate to a book's detail page
2. Click **"Read Now"** to open the built-in reader
3. Use the toolbar to navigate, adjust settings, or toggle fullscreen
4. Your progress is automatically saved

### Managing Categories

Categories support hierarchical organization:

-   Create root categories (e.g., "Fiction", "Non-Fiction")
-   Add subcategories (e.g., "Fiction" → "Science Fiction" → "Space Opera")
-   Assign books to any level

### Using Labels

Labels provide flexible tagging:

-   Create labels with custom colors
-   Apply multiple labels to books
-   Filter books by label combinations

## API Endpoints

| Method | URL                   | Description       |
| ------ | --------------------- | ----------------- |
| GET    | `/books`              | List all books    |
| GET    | `/book/{id}`          | View book details |
| GET    | `/book/new`           | Show create form  |
| POST   | `/book/new`           | Create book       |
| GET    | `/book/{id}/edit`     | Show edit form    |
| POST   | `/book/{id}/edit`     | Update book       |
| POST   | `/book/{id}/delete`   | Delete book       |
| POST   | `/book/{id}/favorite` | Toggle favorite   |
| GET    | `/read/{id}`          | Open book reader  |
| GET    | `/authors`            | List authors      |
| GET    | `/categories`         | List categories   |
| GET    | `/labels`             | List labels       |

## Configuration

### Environment Variables

| Variable       | Description             | Default                                        |
| -------------- | ----------------------- | ---------------------------------------------- |
| `STORAGE_PATH` | File storage location   | `/var/lib/bibliotheca/storage`                 |
| `DB_URL`       | Database connection URL | `jdbc:postgresql://localhost:5432/bibliotheca` |
| `DB_USER`      | Database username       | `bibliotheca`                                  |
| `DB_PASSWORD`  | Database password       | `bibliotheca_secret`                           |

### Hibernate Settings

Key settings in `persistence.xml`:

```xml
<!-- Schema auto-update (use 'validate' in production) -->
<property name="hibernate.hbm2ddl.auto" value="update"/>

<!-- Connection pool size -->
<property name="hibernate.hikari.maximumPoolSize" value="20"/>

<!-- Batch processing -->
<property name="hibernate.jdbc.batch_size" value="25"/>
```

## Development

### Build Commands

```bash
# Clean and build
mvn clean package

# Skip tests
mvn clean package -DskipTests

# Run with embedded Tomcat (if configured)
mvn tomcat7:run
```

### Using the Makefile

```bash
make          # Build and deploy
make build    # Build only
make deploy   # Deploy to Tomcat
make clean    # Clean build artifacts
```

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for detailed documentation on:

-   Layered architecture design
-   Domain model and entity relationships
-   DAO and Service patterns
-   Request lifecycle
-   Database schema

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

-   Built as part of the JEE course at ILISI
-   UI design inspired by ShadCN and modern dark themes
-   Icons from Lucide (SVG icons)

---

**Made with ☕ and Java**
