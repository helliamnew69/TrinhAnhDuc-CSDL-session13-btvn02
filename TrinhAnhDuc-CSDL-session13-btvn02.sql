USE RikkeiClinicDB;

-- PHẦN A: PHÂN TÍCH LỖI

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Giải thích:
-- Phải dùng OLD.status
-- vì cần kiểm tra trạng thái cũ trong database
-- để biết lịch khám này trước đó đã Completed chưa.
--
-- Trigger cũ dùng NEW.status nên chỉ cần cập nhật thành
-- 'Completed' là bị chặn, kể cả trường hợp hợp lệ.

-- PHẦN B: XÓA TRIGGER CŨ

DROP TRIGGER IF EXISTS PreventStatusRevert;

-- PHẦN C: TẠO LẠI TRIGGER ĐÚNG LOGIC

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    -- Nếu trạng thái cũ đã Completed
    -- thì cấm sửa tiếp
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Loi: Khong duoc phep thay doi lich kham da Completed!';
    END IF;

END //

DELIMITER ;

-- KIỂM THỬ

-- Test 1: Hợp lệ
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;


-- Test 2: Không hợp lệ
UPDATE Appointments
SET status = 'Cancelled'
WHERE appointment_id = 104;


-- Test 3: Kiểm tra dữ liệu
SELECT * FROM Appointments;