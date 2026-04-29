-- =============================================
-- Project: Library Management System
-- Component: Database Schema
-- Description: Creates tables, sequences, and constraints
-- =============================================

-- Cleanup (Optional: uncomment for fresh start)
-- DROP TABLE fines CASCADE CONSTRAINTS;
-- DROP TABLE loans CASCADE CONSTRAINTS;
-- DROP TABLE book_authors CASCADE CONSTRAINTS;
-- DROP TABLE authors CASCADE CONSTRAINTS;
-- DROP TABLE books CASCADE CONSTRAINTS;
-- DROP TABLE members CASCADE CONSTRAINTS;

-- Sequences
CREATE SEQUENCE seq_book_id START WITH 1000 INCREMENT BY 1;
CREATE SEQUENCE seq_member_id START WITH 5000 INCREMENT BY 1;
CREATE SEQUENCE seq_loan_id START WITH 1 INCREMENT BY 1;

-- Authors Table
CREATE TABLE authors (
    author_id NUMBER PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    biography CLOB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Books Table
CREATE TABLE books (
    book_id NUMBER DEFAULT seq_book_id.NEXTVAL PRIMARY KEY,
    title VARCHAR2(200) NOT NULL,
    isbn VARCHAR2(20) UNIQUE,
    category VARCHAR2(50),
    total_copies NUMBER DEFAULT 1 CHECK (total_copies >= 0),
    available_copies NUMBER DEFAULT 1 CHECK (available_copies >= 0),
    price NUMBER(8,2)
);

-- Mapping Table: Books to Authors
CREATE TABLE book_authors (
    book_id NUMBER REFERENCES books(book_id) ON DELETE CASCADE,
    author_id NUMBER REFERENCES authors(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);

-- Members Table
CREATE TABLE members (
    member_id NUMBER DEFAULT seq_member_id.NEXTVAL PRIMARY KEY,
    first_name VARCHAR2(50) NOT NULL,
    last_name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) UNIQUE NOT NULL,
    phone VARCHAR2(20),
    join_date DATE DEFAULT SYSDATE,
    status VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'SUSPENDED', 'EXPIRED')),
    max_books NUMBER DEFAULT 5
);

-- Loans Table
CREATE TABLE loans (
    loan_id NUMBER DEFAULT seq_loan_id.NEXTVAL PRIMARY KEY,
    book_id NUMBER REFERENCES books(book_id),
    member_id NUMBER REFERENCES members(member_id),
    borrow_date DATE DEFAULT SYSDATE,
    due_date DATE NOT NULL,
    return_date DATE,
    renewal_count NUMBER DEFAULT 0,
    status VARCHAR2(20) DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'CLOSED', 'OVERDUE'))
);

-- Fines Table
CREATE TABLE fines (
    fine_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    loan_id NUMBER REFERENCES loans(loan_id),
    amount NUMBER(10, 2) NOT NULL,
    fine_date DATE DEFAULT SYSDATE,
    paid_status VARCHAR2(1) DEFAULT 'N' CHECK (paid_status IN ('Y', 'N')),
    payment_date DATE
);

-- Indexes for performance
CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_loans_status ON loans(status);
