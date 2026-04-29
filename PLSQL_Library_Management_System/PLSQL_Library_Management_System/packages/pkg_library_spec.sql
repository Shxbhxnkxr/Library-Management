CREATE OR REPLACE PACKAGE pkg_library_mgmt AS
    /*
    || Global Constants
    */
    c_daily_fine_rate CONSTANT NUMBER := 2.50;
    c_loan_period     CONSTANT NUMBER := 14; -- days
    c_max_renewals    CONSTANT NUMBER := 2;

    /*
    || Procedures & Functions
    */
    
    -- Register a new member
    PROCEDURE register_member(
        p_first_name IN VARCHAR2,
        p_last_name  IN VARCHAR2,
        p_email      IN VARCHAR2,
        p_phone      IN VARCHAR2 DEFAULT NULL
    );

    -- Borrow a book
    PROCEDURE borrow_book(
        p_member_id IN NUMBER,
        p_book_id   IN NUMBER
    );

    -- Return a book and calculate fines if any
    PROCEDURE return_book(
        p_loan_id IN NUMBER
    );

    -- Renew an existing loan
    PROCEDURE renew_book(
        p_loan_id IN NUMBER
    );

    -- Utility: Get total unpaid fines for a member
    FUNCTION get_member_total_fine(p_member_id IN NUMBER) RETURN NUMBER;

END pkg_library_mgmt;
/
