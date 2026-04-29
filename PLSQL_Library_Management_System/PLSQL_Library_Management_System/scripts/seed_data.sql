-- Seed Authors
INSERT INTO authors (author_id, name, biography) VALUES (1, 'George Orwell', 'English novelist and essayist.');
INSERT INTO authors (author_id, name, biography) VALUES (2, 'J.R.R. Tolkien', 'Author of The Lord of the Rings.');

-- Seed Books
INSERT INTO books (title, isbn, category, total_copies, available_copies) 
VALUES ('1984', '978-0451524935', 'Dystopian', 5, 5);
INSERT INTO books (title, isbn, category, total_copies, available_copies) 
VALUES ('The Hobbit', '978-0547928227', 'Fantasy', 3, 3);

-- Map Authors to Books
INSERT INTO book_authors (book_id, author_id) VALUES (1000, 1);
INSERT INTO book_authors (book_id, author_id) VALUES (1001, 2);

-- Seed Members
EXEC pkg_library_mgmt.register_member('Alice', 'Smith', 'alice@example.com', '555-0101');
EXEC pkg_library_mgmt.register_member('Bob', 'Jones', 'bob@example.com', '555-0102');

COMMIT;

-- TEST SCENARIO: Borrowing
-- Alice (ID 5000) borrows 1984 (ID 1000)
-- EXEC pkg_library_mgmt.borrow_book(5000, 1000);
