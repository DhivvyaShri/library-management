-- Library Management System Database Schema

CREATE DATABASE IF NOT EXISTS library_management;
USE library_management;

-- Drop existing objects if they exist
DROP TABLE IF EXISTS fines;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS categories;

-- Categories Table
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Books Table
CREATE TABLE books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    book_id VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    isbn VARCHAR(20) UNIQUE,
    publisher VARCHAR(255),
    publication_year YEAR,
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1,
    location VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_book_id (book_id),
    INDEX idx_title (title),
    INDEX idx_author (author),
    INDEX idx_category (category),
    FOREIGN KEY (category) REFERENCES categories(name) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Members Table
CREATE TABLE members (
    id INT AUTO_INCREMENT PRIMARY KEY,
    card_id VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    membership_type ENUM('Basic', 'Premium', 'Student') DEFAULT 'Basic',
    max_books_allowed INT DEFAULT 5,
    registration_date DATE DEFAULT CURRENT_DATE,
    status ENUM('active', 'suspended', 'expired') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_card_id (card_id),
    INDEX idx_email (email),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Transactions Table
CREATE TABLE transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id VARCHAR(30) UNIQUE NOT NULL,
    book_id VARCHAR(20) NOT NULL,
    member_card_id VARCHAR(20) NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    fine_amount DECIMAL(10,2) DEFAULT 0.00,
    fine_paid BOOLEAN DEFAULT FALSE,
    status ENUM('issued', 'returned', 'overdue') DEFAULT 'issued',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_transaction_id (transaction_id),
    INDEX idx_book_id (book_id),
    INDEX idx_member_card_id (member_card_id),
    INDEX idx_status (status),
    INDEX idx_due_date (due_date),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT,
    FOREIGN KEY (member_card_id) REFERENCES members(card_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fines Table
CREATE TABLE fines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id VARCHAR(30) NOT NULL,
    member_card_id VARCHAR(20) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    days_overdue INT,
    paid BOOLEAN DEFAULT FALSE,
    paid_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_transaction_id (transaction_id),
    INDEX idx_member_card_id (member_card_id),
    INDEX idx_paid (paid),
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id) ON DELETE CASCADE,
    FOREIGN KEY (member_card_id) REFERENCES members(card_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- View: Dashboard Statistics
CREATE VIEW dashboard_stats AS
SELECT 
    (SELECT COUNT(*) FROM books) as total_books,
    (SELECT COUNT(*) FROM members WHERE status = 'active') as active_members,
    (SELECT COUNT(*) FROM transactions WHERE status = 'issued') as books_issued,
    (SELECT COUNT(*) FROM transactions WHERE status = 'overdue') as overdue_books,
    (SELECT SUM(amount) FROM fines WHERE paid = FALSE) as pending_fines_amount;

-- Stored Procedure: Calculate Overdue Fines
DELIMITER $$

CREATE PROCEDURE CalculateOverdueFines()
BEGIN
    DECLARE fine_per_day DECIMAL(10,2) DEFAULT 5.00;
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_transaction_id VARCHAR(30);
    DECLARE v_member_card_id VARCHAR(20);
    DECLARE v_days_overdue INT;
    DECLARE v_fine_amount DECIMAL(10,2);
    
    DECLARE cur CURSOR FOR 
        SELECT transaction_id, member_card_id, DATEDIFF(CURDATE(), due_date) as days_overdue
        FROM transactions 
        WHERE status IN ('issued', 'overdue') 
        AND due_date < CURDATE()
        AND return_date IS NULL;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_transaction_id, v_member_card_id, v_days_overdue;
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        SET v_fine_amount = v_days_overdue * fine_per_day;
        
        UPDATE transactions 
        SET status = 'overdue', fine_amount = v_fine_amount
        WHERE transaction_id = v_transaction_id;
        
        DELETE FROM fines WHERE transaction_id = v_transaction_id;
        
        INSERT INTO fines (transaction_id, member_card_id, amount, days_overdue, paid)
        VALUES (v_transaction_id, v_member_card_id, v_fine_amount, v_days_overdue, FALSE);
    END LOOP;
    
    CLOSE cur;
END$$

DELIMITER ;

-- Trigger: Update available copies on issue
DELIMITER $$

CREATE TRIGGER update_available_copies_on_issue
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF NEW.status = 'issued' THEN
        UPDATE books 
        SET available_copies = available_copies - 1
        WHERE book_id = NEW.book_id;
    END IF;
END$$

DELIMITER ;

-- Trigger: Update available copies on return
DELIMITER $$

CREATE TRIGGER update_available_copies_on_return
AFTER UPDATE ON transactions
FOR EACH ROW
BEGIN
    IF NEW.status = 'returned' AND OLD.status != 'returned' THEN
        UPDATE books 
        SET available_copies = available_copies + 1
        WHERE book_id = NEW.book_id;
    END IF;
END$$

DELIMITER ;

-- Create indexes for performance
CREATE INDEX idx_books_book_id ON books(book_id);
CREATE INDEX idx_books_category ON books(category);
CREATE INDEX idx_members_card_id ON members(card_id);
CREATE INDEX idx_members_status ON members(status);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_due_date ON transactions(due_date);
CREATE INDEX idx_fines_paid ON fines(paid);
