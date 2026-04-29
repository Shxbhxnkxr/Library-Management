CREATE OR REPLACE TRIGGER trg_suspend_on_fine
AFTER INSERT OR UPDATE ON fines
FOR EACH ROW
DECLARE
    v_member_id NUMBER;
    v_total_due NUMBER;
BEGIN
    -- Identify the member
    SELECT member_id INTO v_member_id FROM loans WHERE loan_id = :NEW.loan_id;
    
    -- Calculate total unpaid fines
    v_total_due := pkg_library_mgmt.get_member_total_fine(v_member_id);
    
    -- If fine > $50, suspend member
    IF v_total_due > 50 THEN
        UPDATE members SET status = 'SUSPENDED' 
        WHERE member_id = v_member_id;
    END IF;
END;
/
