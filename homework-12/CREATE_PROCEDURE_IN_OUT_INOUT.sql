
-- CREATE DATABASE IF NOT EXISTS `100726-wdm_rabe`;  - Создание базы, (Схемы)
-- CREATE TABLE `100726-wdm_rabe`.books LIKE bookstore.books;  - копирование структуры таблицы.
-- INSERT INTO `100726-wdm_rabe`.books SELECT * FROM bookstore.books; - копирование данных таблицы.


USE `100726-wdm_rabe`;

SELECT * FROM `100726-wdm_rabe`.books;




-- Задание 1. Получение цены книги

DROP PROCEDURE IF EXISTS get_price;

DELIMITER //


CREATE PROCEDURE get_price(IN p_id INT, OUT p_price DECIMAL(10, 2)
)
BEGIN
    SELECT price INTO p_price
    FROM books
    WHERE id = p_id;
END //

DELIMITER ;

-- Вызов процедуры

CALL get_price(1, @book_price);

-- Просмотр результата
SELECT @book_price AS book_price;
-- p_price — параметр внутри процедуры,  @book_price — переменная снаружи. OUT связывает их при вызове.




-- Задание 2. Массовая скидка на книги автора

DROP PROCEDURE IF EXISTS discount_by_author;

DELIMITER //

CREATE PROCEDURE discount_by_author(
    IN p_author VARCHAR(100),
    IN p_discount DECIMAL(5, 2)
)
BEGIN
    UPDATE books 
    SET price = ROUND(price * (1 - p_discount / 100), 2)
    WHERE author = p_author;
END //

DELIMITER ;

-- Проверка цены до скидки
SELECT id, title, author, price
FROM books
WHERE author = 'George Orwell';

-- Отключаем Safe Updates
SET SQL_SAFE_UPDATES = 0;

-- Применяем скидку 15%
CALL discount_by_author('George Orwell', 15);

-- Возвращаем защиту
SET SQL_SAFE_UPDATES = 1;

-- Проверка цены после скидки
SELECT id, title, author, price
FROM books
WHERE author = 'George Orwell';




-- Задание 3. Продажа с возвратом остатка

DROP PROCEDURE IF EXISTS sell_with_remaining;

DELIMITER //

CREATE PROCEDURE sell_with_remaining(
    IN p_id INT,
    IN p_quantity INT,
    OUT p_remaining INT
)
BEGIN
    UPDATE books
    SET stock = stock - p_quantity
    WHERE id = p_id
	AND stock >= p_quantity
	AND p_quantity > 0;

    SELECT stock INTO p_remaining
    FROM books
    WHERE id = p_id;
END //

DELIMITER ;

-- остаток до продажи
SELECT id, title, stock
FROM books
WHERE id = 2;

-- Продаём один экземпляр
CALL sell_with_remaining(2, 1, @remaining);

-- Получаем остаток через OUT
SELECT @remaining AS remaining_stock;

-- Проверка изменения в таблице
SELECT id, title, stock
FROM books
WHERE id = 2;

