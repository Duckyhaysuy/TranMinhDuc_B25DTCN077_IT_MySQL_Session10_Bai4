CREATE DATABASE Pharmacy_Inventory;
USE Pharmacy_Inventory;
CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);

-- CHÈN 100.000 DÒNG DỮ LIỆU MẪU
DELIMITER $$
CREATE PROCEDURE PopulateData()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 100000 DO
        INSERT INTO Pharmacy_Inventory (Drug_Name, Batch_Number, Expiry_Date, Quantity)
        VALUES (
            ELT(FLOOR(1 + RAND() * 5), 'Paracetamol', 'Amoxicillin', 'Ibuprofen', 'Vitamin C', 'Aspirin'),
            CONCAT('LOT-', FLOOR(1000 + RAND() * 9000)),
            DATE_ADD('2024-01-01', INTERVAL FLOOR(RAND() * 1000) DAY),
            FLOOR(10 + RAND() * 500)
        );
        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;
CALL PopulateData();

-- TRIỂN KHAI COMPOSITE INDEX (TỐI ƯU NHẤT)
CREATE INDEX idx_drug_expiry ON Pharmacy_Inventory(Drug_Name, Expiry_Date);

-- KIỂM TRA HIỆU NĂNG (EXPLAIN)
EXPLAIN SELECT * FROM Pharmacy_Inventory 
WHERE Drug_Name = 'Paracetamol' AND Expiry_Date < '2025-01-01';

-- GIẢI PHÁP TÌM KIẾM CHUỖI (FULL-TEXT SEARCH)
ALTER TABLE Pharmacy_Inventory ADD FULLTEXT(Drug_Name);

-- TRUY VẤN TÌM KIẾM NHANH THAY THẾ LIKE '%keyword%'
SELECT * FROM Pharmacy_Inventory 
WHERE MATCH(Drug_Name) AGAINST('Para*' IN BOOLEAN MODE)
AND Expiry_Date < '2025-01-01'
ORDER BY Expiry_Date ASC;