-- 1.Xác định đầu vào và đầu ra
-- Đầu vào:
	-- p_patient_id → mã bệnh nhân
	-- p_medicine_id → mã thuốc
	-- p_quantity → số lượng cấp phát
-- Đầu ra:
	-- p_message → thông báo trạng thái xử lý
-- Loại tham số phù hợp:
	-- Dùng IN cho dữ liệu nhập vào
	-- Dùng OUT cho thông báo trả về
    
-- 2. Giải pháp kiểm soát giao dịch:Áp dụng Transaction để đảm bảo tính Atomicity:
-- Nếu đủ tồn kho:
	-- Trừ số lượng thuốc trong kho
	-- Cộng tiền vào công nợ bệnh nhân
	-- COMMIT
-- Nếu không đủ tồn kho:
	-- Không cập nhật dữ liệu
	-- ROLLBACK
	-- Trả thông báo lỗi
    
-- Các bước thực hiện
-- Bước 1: Bắt đầu transaction
-- Bước 2: Kiểm tra số lượng tồn kho
-- Bước 3:
	-- Nếu tồn kho không đủ:
	-- rollback
	-- trả thông báo lỗi
-- Bước 4:
	-- Nếu hợp lệ:
	-- cập nhật kho
	-- cập nhật công nợ
-- Bước 5:
	-- commit transaction
	-- trả thông báo thành công

DELIMITER //

CREATE PROCEDURE IssueMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi hệ thống khi cấp phát thuốc';
    END;

    START TRANSACTION;
    SELECT stock_quantity, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;
    IF v_stock < p_quantity THEN
        
        ROLLBACK;
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';

    ELSE
        UPDATE Medicines
        SET stock_quantity = stock_quantity - p_quantity
        WHERE medicine_id = p_medicine_id;
        UPDATE Patient_Invoices
        SET total_due = total_due + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Đã cấp phát thành công';

    END IF;

END //

DELIMITER ;