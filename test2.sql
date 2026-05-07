CREATE DATABASE QLThuVien;
USE QLThuVien;
CREATE TABLE Category (
    CategoryID VARCHAR(5) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);

INSERT INTO Category (CategoryID, CategoryName) VALUES
('C0001', 'Science'),
('C0002', 'Literature'),
('C0003', 'Technology');

CREATE TABLE Book (
    BookID VARCHAR(6) PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    Author VARCHAR(50),
    PublishYear INT,
    CategoryID VARCHAR(5),
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

INSERT INTO Book (BookID, Title, Author, PublishYear, CategoryID) VALUES
('B00001', 'Physics Basic', 'John Smith', 2020, 'C0001'),
('B00002', 'SQL Master', 'David Lee', 2021, 'C0003'),
('B00003', 'Romeo & Juliet', 'Shakespeare', 2018, 'C0002'),
('B00004', 'Advanced Chemistry', 'Alice Brown', 2022, 'C0001'),
('B00005', 'Modern Web Dev', 'Kevin White', 2020, 'C0003');

CREATE TABLE Reader (
    ReaderID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    Phone VARCHAR(15)
);

INSERT INTO Reader (ReaderID, FullName, Gender, Phone) VALUES
('R00001', 'Nguyen Van A', 'Male', '0987654321'),
('R00002', 'Tran Thi B', 'Female', '0912345678'),
('R00003', 'Le Van C', 'Male', '0978123456');

CREATE TABLE Borrow (
    ReaderID VARCHAR(6),
    BookID VARCHAR(6),
    BorrowDate DATE,
    ReturnDate DATE,
    FineAmount DECIMAL(8,2),
    PRIMARY KEY (ReaderID, BookID),
    FOREIGN KEY (ReaderID) REFERENCES Reader(ReaderID),
    FOREIGN KEY (BookID) REFERENCES Book(BookID)
);

INSERT INTO Borrow (ReaderID, BookID, BorrowDate, ReturnDate, FineAmount) VALUES
('R00001', 'B00001', '2025-05-01', '2025-05-10', 100000),
('R00002', 'B00002', '2025-05-03', '2025-05-12', 0),
('R00001', 'B00004', '2025-05-05', '2025-05-15', 200000),
('R00003', 'B00003', '2025-05-02', '2025-05-09', 0);

CREATE VIEW ViewBookBasic AS
SELECT 
    b.BookID,
    b.Title,
    c.CategoryName
FROM Book b
JOIN Category c 
ON b.CategoryID = c.CategoryID;
SELECT * FROM ViewBookBasic;
CREATE INDEX idxTitle 
ON Book(Title);
DELIMITER $$
CREATE PROCEDURE GetScienceBooks()
BEGIN
    SELECT 
        b.BookID,
        b.Title,
        b.Author,
        b.PublishYear,
        c.CategoryName
    FROM Book b
    JOIN Category c 
    ON b.CategoryID = c.CategoryID
    WHERE c.CategoryName = 'Science'
       OR c.CategoryName LIKE '%Science%';
END $$
CALL GetScienceBooks();
CREATE VIEW ViewBookCountByCategory AS
SELECT 
    c.CategoryName,
    COUNT(b.BookID) AS TotalBooks
FROM Category c
LEFT JOIN Book b 
ON c.CategoryID = b.CategoryID
GROUP BY c.CategoryID, c.CategoryName;
SELECT 
    CategoryName,
    TotalBooks
FROM ViewBookCountByCategory
WHERE TotalBooks = (
    SELECT MAX(TotalBooks)
    FROM ViewBookCountByCategory
);
DELIMITER $$
CREATE PROCEDURE GetMostBorrowedBook(
    IN varCategoryID VARCHAR(5)
)
BEGIN
    SELECT 
        b.BookID,
        b.Title,
        b.Author,
        COUNT(br.BookID) AS BorrowCount
    FROM Book b
    JOIN Borrow br 
    ON b.BookID = br.BookID
    WHERE b.CategoryID = varCategoryID
    GROUP BY b.BookID, b.Title, b.Author
    HAVING COUNT(br.BookID) = (
        SELECT MAX(BorrowTotal)
        FROM (
            SELECT COUNT(br2.BookID) AS BorrowTotal
            FROM Book b2
            JOIN Borrow br2 
            ON b2.BookID = br2.BookID
            WHERE b2.CategoryID = varCategoryID
            GROUP BY b2.BookID
        ) AS TempTable
    );
END $$
CALL GetMostBorrowedBook('C0001');
CREATE VIEW ViewScienceBorrow AS
SELECT 
    br.ReaderID,
    br.BookID,
    br.BorrowDate,
    br.ReturnDate,
    br.FineAmount,
    c.CategoryName
FROM Borrow br
JOIN Book b 
ON br.BookID = b.BookID
JOIN Category c 
ON b.CategoryID = c.CategoryID
WHERE c.CategoryName = 'Science'
WITH CHECK OPTION;

DELIMITER $$

CREATE PROCEDURE UpdateFineScience(
    IN varReaderID VARCHAR(6),
    IN varBookID VARCHAR(6),
    INOUT inoutFineAmount DECIMAL(8,2)
)
BEGIN
    IF inoutFineAmount > 500000.00 THEN
        SET inoutFineAmount = 500000.00;
    END IF;

    UPDATE ViewScienceBorrow
    SET FineAmount = inoutFineAmount
    WHERE ReaderID = varReaderID
      AND BookID = varBookID;
END $$

DELIMITER ;

SET @currentFine = 650000.00;
CALL UpdateFineScience(
    'R00001',
    'B00001',
    @currentFine
);
SELECT @currentFine AS NewFineAmountValue;
SELECT *
FROM ViewScienceBorrow
WHERE ReaderID = 'R00001'
  AND BookID = 'B00001';
