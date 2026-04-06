-- Library Management System Sample Data

USE library_management;

-- Insert Categories
INSERT INTO categories (name, description) VALUES
('Fiction', 'Fictional novels and stories'),
('Technology', 'Programming and tech books'),
('History', 'Historical books and biographies'),
('Science', 'Science and research books'),
('Self-Help', 'Personal development and self-help books');

-- Insert Books
INSERT INTO books (book_id, title, author, category, isbn, publisher, publication_year, total_copies, available_copies, location) VALUES
('B001', 'The Great Gatsby', 'F. Scott Fitzgerald', 'Fiction', '978-0743273565', 'Scribner', 1925, 3, 3, 'Shelf A1'),
('B002', '1984', 'George Orwell', 'Fiction', '978-0451524935', 'Signet', 1949, 5, 5, 'Shelf A2'),
('B003', 'Python Crash Course', 'Eric Matthes', 'Technology', '978-1593279288', 'No Starch Press', 2015, 2, 2, 'Shelf B1'),
('B004', 'Sapiens', 'Yuval Noah Harari', 'History', '978-0062316097', 'HarperCollins', 2014, 4, 4, 'Shelf C1'),
('B005', 'Clean Code', 'Robert C. Martin', 'Technology', '978-0132350884', 'Prentice Hall', 2008, 3, 3, 'Shelf B2'),
('B006', 'A Brief History of Time', 'Stephen Hawking', 'Science', '978-0553380163', 'Bantam', 1988, 2, 2, 'Shelf D1'),
('B007', 'The Selfish Gene', 'Richard Dawkins', 'Science', '978-0199291151', 'Oxford University Press', 1976, 3, 3, 'Shelf D2');

-- Insert Members
INSERT INTO members (card_id, name, email, phone, address, membership_type, max_books_allowed, status) VALUES
('CARD001', 'John Smith', 'john.smith@email.com', '9876543210', '123 Main Street, City', 'Premium', 10, 'active'),
('CARD002', 'Jane Doe', 'jane.doe@email.com', '9876543211', '456 Oak Avenue, City', 'Basic', 5, 'active'),
('CARD003', 'Bob Wilson', 'bob.wilson@email.com', '9876543212', '789 Pine Road, City', 'Student', 3, 'active'),
('CARD004', 'Alice Brown', 'alice.brown@email.com', '9876543213', '321 Elm Street, City', 'Premium', 10, 'active'),
('CARD005', 'Charlie Davis', 'charlie.davis@email.com', '9876543214', '654 Maple Lane, City', 'Basic', 5, 'active');

-- Insert Transactions
INSERT INTO transactions (transaction_id, book_id, member_card_id, issue_date, due_date, return_date, fine_amount, fine_paid, status) VALUES
('TXN001', 'B001', 'CARD001', '2024-04-01', '2024-04-15', '2024-04-16', 5.00, FALSE, 'returned'),
('TXN002', 'B002', 'CARD002', '2024-04-02', '2024-04-09', NULL, 0.00, FALSE, 'overdue'),
('TXN003', 'B003', 'CARD003', '2024-04-03', '2024-04-10', '2024-04-10', 0.00, FALSE, 'returned'),
('TXN004', 'B004', 'CARD001', '2024-04-04', '2024-04-18', NULL, 0.00, FALSE, 'issued'),
('TXN005', 'B005', 'CARD004', '2024-04-05', '2024-04-12', '2024-04-12', 0.00, FALSE, 'returned'),
('TXN006', 'B001', 'CARD005', '2024-04-06', '2024-04-20', NULL, 0.00, FALSE, 'issued'),
('TXN007', 'B006', 'CARD002', '2024-03-25', '2024-04-08', NULL, 85.00, FALSE, 'overdue');

-- Insert Fines (for overdue books)
INSERT INTO fines (transaction_id, member_card_id, amount, days_overdue, paid) VALUES
('TXN002', 'CARD002', 85.00, 17, FALSE),
('TXN007', 'CARD002', 85.00, 17, FALSE);

-- Update available copies based on issued books
UPDATE books SET available_copies = 2 WHERE book_id = 'B001';
UPDATE books SET available_copies = 4 WHERE book_id = 'B002';
UPDATE books SET available_copies = 2 WHERE book_id = 'B006';
