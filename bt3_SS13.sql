DROP DATABASE IF EXISTS RikkeiClinicDB3;
CREATE DATABASE RikkeiClinicDB3;
USE RikkeiClinicDB3;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

INSERT INTO Medicines VALUES
(1, 'Amoxicillin 500mg', 15000, 100),
(2, 'Panadol Extra', 5000, 5);

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id)
    REFERENCES Medicines(medicine_id)
);

-- PHÂN TÍCH LOGIC

-- OLD.price:
-- Giá cũ trước khi UPDATE
-- NEW.price:
-- Giá mới sau khi UPDATE
-- BEFORE UPDATE:
-- Dùng để chặn giá âm hoặc bằng 0
-- AFTER UPDATE:
-- Dùng để ghi log sau khi cập nhật thành công
-- Nếu giá không đổi:
-- Không ghi log

-- 5. TRIGGER CHẶN GIÁ KHÔNG HỢP LỆ

DELIMITER //
CREATE TRIGGER PreventInvalidMedicinePrice
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Chỉ kiểm tra khi giá bị thay đổi
    IF NEW.price <> OLD.price THEN
        IF NEW.price <= 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
        END IF;
    END IF;
END //
DELIMITER ;

-- RIGGER GHI LOG BIẾN ĐỘNG GIÁ

DELIMITER //
CREATE TRIGGER LogMedicinePriceChanges
AFTER UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Chỉ ghi log khi giá thay đổi
    IF NEW.price <> OLD.price THEN
        -- TĂNG GIÁ
        IF NEW.price > OLD.price THEN
            INSERT INTO Price_Changes_Log
            (
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TANG GIA',
                NEW.price - OLD.price
            );
        END IF;
        --  GIẢM GIÁ
        IF NEW.price < OLD.price THEN
            INSERT INTO Price_Changes_Log
            (
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIAM GIA',
                OLD.price - NEW.price
            );
        END IF;
    END IF;
END //
DELIMITER ;

-- KIỂM THỬ

-- TĂNG GIÁ HỢP LỆ
UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;

-- GIẢM GIÁ HỢP LỆ
UPDATE Medicines
SET price = 3000
WHERE medicine_id = 2;

-- CHỈ CẬP NHẬT TỒN KHO
-- KHÔNG ĐỔI GIÁ
-- KHÔNG SINH LOG
UPDATE Medicines
SET stock = 999
WHERE medicine_id = 1;

-- GIÁ ÂM
-- BỊ CHẶN
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;

-- XEM DỮ LIỆU

SELECT * FROM Medicines;
SELECT * FROM Price_Changes_Log;