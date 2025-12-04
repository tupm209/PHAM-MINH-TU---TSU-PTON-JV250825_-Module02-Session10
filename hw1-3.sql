CREATE DATABASE ss10;
USE ss10;

CREATE TABLE Products(
	productId INT PRIMARY KEY auto_increment,
    productName VARCHAR(100),
    quantity INT
);

CREATE TABLE InventoryChanges(
	changeId INT PRIMARY KEY auto_increment,
    productId INT NOT NULL,
    oldQuantity INT,
    newQuantity INT,
    changeDate DATETIME,
    foreign key (productId) references Products(productId)
);

-- ////////////////// Bài 1 //////////////////
-- Tạo Trigger AfterProductUpdate để ghi lại các thay đổi số lượng hàng:
DELIMITER $$
CREATE TRIGGER AfterProductUpdate
AFTER UPDATE
ON Products
FOR EACH ROW
BEGIN
	INSERT INTO InventoryChanges(productId, oldQuantity, newQuantity, changeDate)
    VALUES (NEW.productId, OLD.quantity, NEW.quantity, NOW());
END $$
DELIMITER ;

-- ////////////////// Bài 2 //////////////////
-- Tạo Trigger BeforeProductDelete để kiểm tra số lượng sản phẩm trước khi xóa:
-- Kiểm tra xóa một sản phẩm có số lượng lớn hơn 10 và kiểm tra thông báo lỗi.
DELIMITER $$
CREATE TRIGGER BeforeProductDelete
BEFORE DELETE
ON Products
FOR EACH ROW
BEGIN
	IF (SELECT quantity FROM Products WHERE productId = OLD.productId) > 10 THEN
		signal sqlstate '45000'
        set message_text = 'Sản phẩm có số lượng lớn hơn 10 không thể xóa';
	END IF;
END $$
DELIMITER ;

-- ////////////////// Bài 3 //////////////////
-- Thay đổi cấu trúc bảng Products để bao gồm một trường LastUpdated
-- Tạo Trigger AfterProductUpdateSetDate để cập nhật trường LastUpdated khi có thay đổi;
ALTER TABLE Products ADD COLUMN lastUpdated DATETIME;
DELIMITER $$
CREATE TRIGGER BeforeProductUpdateSetDate
BEFORE UPDATE
ON Products
FOR EACH ROW
BEGIN
	SET NEW.lastUpdated = NOW();
END $$
DELIMITER ;
DROP TRIGGER AfterProductUpdateSetDate;
UPDATE Products SET quantity = 6 WHERE productId = 1;