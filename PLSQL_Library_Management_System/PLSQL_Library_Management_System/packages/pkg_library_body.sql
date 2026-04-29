CREATE OR REPLACE PACKAGE BODY pkg_library_mgmt AS

    PROCEDURE register_member(
        p_first_name IN VARCHAR2,
        p_last_name  IN VARCHAR2,
        p_email      IN VARCHAR2,
        p_phone      IN VARCHAR2 DEFAULT NULL
    ) IS
    BEGIN
        INSERT INTO members (first_name, last_name, email, phone)
        VALUES (p_first_name, p_last_name, p_email, p_phone);
        COMMIT;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20001, 'Email address already registered.');
    END register_member;

    PROCEDURE borrow_book(
        p_member_id IN NUMBER,
        p_book_id   IN NUMBER
    ) IS
        v_member_status members.status%TYPE;
        v_current_loans NUMBER;
        v_max_books     NUMBER;
        v_available     NUMBER;
    BEGIN
        -- Validate Member
        SELECT status, max_books INTO v_member_status, v_max_books
        FROM members WHERE member_id = p_member_id FOR UPDATE;

        IF v_member_status != 'ACTIVE' THEN
            RAISE_APPLICATION_ERROR(-20002, 'Account is ' || v_member_status || '. Borrowing denied.');
        END IF;

        -- Check Loan Count
        SELECT COUNT(*) INTO v_current_loans FROM loans 
        WHERE member_id = p_member_id AND status = 'OPEN';

        IF v_current_loans >= v_max_books THEN
            RAISE_APPLICATION_ERROR(-20003, 'Maximum borrowing limit reached.');
        END IF;

        -- Validate Book Availability
        SELECT available_copies INTO v_available FROM books 
        WHERE book_id = p_book_id FOR UPDATE;

        IF v_available <= 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'Book is currently out of stock.');
        END IF;

        -- Process Loan
        INSERT INTO loans (book_id, member_id, due_date)
        VALUES (p_book_id, p_member_id, SYSDATE + c_loan_period);

        UPDATE books SET available_copies = available_copies - 1 
        WHERE book_id = p_book_id;

        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20005, 'Invalid Member ID or Book ID.');
    END borrow_book;

    PROCEDURE return_book(
        p_loan_id IN NUMBER
    ) IS
        v_book_id   NUMBER;
        v_due_date  DATE;
        v_fine_amt  NUMBER := 0;
        v_status    loans.status%TYPE;
    BEGIN
        SELECT book_id, due_date, status INTO v_book_id, v_due_date, v_status
        FROM loans WHERE loan_id = p_loan_id FOR UPDATE;

        IF v_status = 'CLOSED' THEN
            RAISE_APPLICATION_ERROR(-20006, 'This loan is already closed.');
        END IF;

        -- Calculate Fine
        IF SYSDATE > v_due_date THEN
            v_fine_amt := TRUNC(SYSDATE - v_due_date) * c_daily_fine_rate;
            INSERT INTO fines (loan_id, amount) VALUES (p_loan_id, v_fine_amt);
        END IF;

        -- Update Records
        UPDATE loans SET return_date = SYSDATE, status = 'CLOSED' WHERE loan_id = p_loan_id;
        UPDATE books SET available_copies = available_copies + 1 WHERE book_id = v_book_id;

        COMMIT;
    END return_book;

    PROCEDURE renew_book(
        p_loan_id IN NUMBER
    ) IS
        v_ren_count NUMBER;
        v_status    loans.status%TYPE;
    BEGIN
        SELECT renewal_count, status INTO v_ren_count, v_status
        FROM loans WHERE loan_id = p_loan_id FOR UPDATE;

        IF v_status != 'OPEN' THEN
            RAISE_APPLICATION_ERROR(-20007, 'Only open loans can be renewed.');
        END IF;

        IF v_ren_count >= c_max_renewals THEN
            RAISE_APPLICATION_ERROR(-20008, 'Maximum renewal limit reached for this book.');
        END IF;

        UPDATE loans 
        SET due_date = due_date + c_loan_period,
            renewal_count = renewal_count + 1
        WHERE loan_id = p_loan_id;

        COMMIT;
    END renew_book;

    FUNCTION get_member_total_fine(p_member_id IN NUMBER) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT SUM(f.amount) INTO v_total
        FROM fines f
        JOIN loans l ON f.loan_id = l.loan_id
        WHERE l.member_id = p_member_id AND f.paid_status = 'N';
        
        RETURN NVL(v_total, 0);
    END get_member_total_fine;

END pkg_library_mgmt;
/
