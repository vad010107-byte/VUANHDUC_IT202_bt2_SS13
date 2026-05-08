-- Phần A: Phân tích
-- 1. Câu lệnh UPDATE để tái hiện lỗi
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Lẽ ra thao tác này hợp lệ vì lịch khám 104 đang ở trạng thái 'Pending'.
-- Tuy nhiên Trigger cũ kiểm tra sai logic nên lại chặn luôn thao tác này.

-- 2. Giải thích lỗi

-- Phải dùng OLD.status để kiểm tra.

-- Vì OLD là giá trị trạng thái trước khi UPDATE diễn ra, giúp xác định lịch khám trước đó đã là 'Completed' hay chưa. Nếu dùng NEW.status thì hệ thống sẽ chặn cả việc cập nhật thành 'Completed', dù đó là thao tác hợp lệ.

-- Phần B: Sửa chữa mã nguồn
-- 1. Xóa Trigger cũ
DROP TRIGGER IF EXISTS PreventStatusRevert;
-- 2. Tạo lại Trigger đúng logic
DELIMITER $$

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Nếu trạng thái cũ đã là Completed thì cấm sửa
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc thay doi lich kham da Completed';
    END IF;
END $$

DELIMITER ;
-- Kiểm thử
-- Trường hợp hợp lệ (được phép)
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Thành công vì trạng thái cũ là 'Pending'.

-- Trường hợp bị chặn
UPDATE Appointments
SET status = 'Cancelled'
WHERE appointment_id = 105;