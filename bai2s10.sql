-- Tạo bảng Patients
CREATE TABLE Patients (
    Patient_ID INT PRIMARY KEY AUTO_INCREMENT,
    Full_Name VARCHAR(100),
    Phone VARCHAR(15),
    Age INT,
    Address VARCHAR(255)
);

-- Khởi tạo Procedure chèn 500,000 dòng
DELIMITER //
CREATE PROCEDURE SeedPatients()
BEGIN
    DECLARE i INT DEFAULT 1;
    -- Tắt AutoCommit tạm thời để chèn dữ liệu nhanh hơn
    SET autocommit = 0; 
    WHILE i <= 500000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (CONCAT('Patient ', i), CONCAT('090', i), FLOOR(RAND()*100), 'Ho Chi Minh City');
        SET i = i + 1;
    END WHILE;
    COMMIT; -- Lưu toàn bộ dữ liệu 1 lần
    SET autocommit = 1; -- Bật lại AutoCommit
END //
DELIMITER ;

-- Gọi hàm để bắt đầu chèn dữ liệu
CALL SeedPatients();

-- 2. Đo lường tốc độ truy vấn (Read Performance)
-- KỊCH BẢN 1: KHI CHƯA CÓ INDEX
-- 1. Tìm kiếm thông thường
SELECT * FROM Patients WHERE Phone = '090123456';

-- 2. Phân tích cách Database vận hành bằng EXPLAIN
EXPLAIN SELECT * FROM Patients WHERE Phone = '090123456';
-- Kết quả em sẽ thấy ở cột 'type' là 'ALL', và cột 'rows' xấp xỉ 500,000. 
-- Điều này chứng tỏ MySQL đang phải lật từng trang để quét toàn bộ bảng (Full Table Scan) 


-- KỊCH BẢN 2: KHI ĐÃ ĐÁNH INDEX
-- 1. Tạo Index trên cột Phone
CREATE INDEX idx_phone ON Patients(Phone);

-- 2. Tìm kiếm lại (Em sẽ thấy tốc độ trả về gần như là 0.000 giây)
SELECT * FROM Patients WHERE Phone = '090123456';

-- 3. Phân tích lại bằng EXPLAIN
EXPLAIN SELECT * FROM Patients WHERE Phone = '090123456';
-- Kết quả lúc này cột 'type' sẽ chuyển thành 'ref', và cột 'rows' chỉ còn 1. 
-- Hệ thống đã dùng "mục lục" B-Tree để nhảy thẳng đến đúng dòng cần tìm.

-- 3. Đo lường tốc độ ghi (Write Performance)

DELIMITER //
CREATE PROCEDURE Insert1000Patients()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 1000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (CONCAT('New Patient ', i), CONCAT('091', i), 30, 'Hanoi');
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

-- BƯỚC 1: ĐO TỐC ĐỘ GHI KHI CÓ INDEX
-- (Vì ta vừa tạo idx_phone ở trên rồi nên cứ thế chạy)
CALL Insert1000Patients(); 
-- Ghi lại thời gian chạy (Ví dụ: 0.150 giây)

-- BƯỚC 2: ĐO TỐC ĐỘ GHI KHI KHÔNG CÓ INDEX
-- Xóa Index đi
DROP INDEX idx_phone ON Patients;

-- Chạy lại lệnh chèn 1000 dòng
CALL Insert1000Patients();
-- Ghi lại thời gian chạy (Ví dụ: 0.080 giây - Chắc chắn sẽ nhanh hơn Bước 1)