-- Tạo Function
CREATE OR REPLACE FUNCTION add_order_and_update_customer(
    p_customer_id INT, 
    p_amount NUMERIC
) 
RETURNS VOID AS $$
DECLARE
    v_customer_exists INT;
BEGIN
    SELECT 
        COUNT(*)
    INTO 
        v_customer_exists
    FROM 
        Customers
    WHERE 
        customer_id = p_customer_id;
        
    IF v_customer_exists = 0 THEN
        -- Sử dụng RAISE EXCEPTION để báo lỗi và hủy toàn bộ giao dịch (ROLLBACK)
        RAISE EXCEPTION 'Lỗi Thêm Đơn hàng: Customer ID % không tồn tại.', p_customer_id
        USING HINT = 'Thao tác Thêm Đơn hàng và Cập nhật tổng chi tiêu đã bị hủy bỏ.';
    END IF;
    
    INSERT INTO Orders (customer_id, total_amount)
    VALUES (p_customer_id, p_amount);
    
    UPDATE Customers
    SET total_spent = total_spent + p_amount
    WHERE customer_id = p_customer_id;
    
    RAISE NOTICE 'Thành công: Đơn hàng mới đã được thêm (ID %) và total_spent đã được cập nhật.', p_customer_id;

END;
$$ LANGUAGE plpgsql;

SELECT add_order_and_update_customer(102, 50.00);

SELECT * FROM Customers WHERE customer_id = 102;

SELECT * FROM Orders WHERE customer_id = 102;