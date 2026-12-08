
SELECT * FROM Uber.trips;

-- 1. Категория поездки

DELIMITER $$

CREATE FUNCTION trip_category(dist DECIMAL(10, 2))
RETURNS VARCHAR(10)

-- -- результат функции зависит только от переданных аргументов.
DETERMINISTIC
BEGIN
    IF dist < 5 THEN
        RETURN 'short';
    ELSEIF dist <= 15 THEN
        RETURN 'medium';
    ELSE
        RETURN 'long';
    END IF;
END $$

DELIMITER ;

-- Применяем функцию к расстоянию каждой поездки.
SELECT trip_id, distance_km, trip_category(distance_km) AS category
FROM trips
ORDER BY distance_km DESC;

-- DROP FUNCTION IF EXISTS trip_category;


-- 2. Хорошие водители

SELECT * FROM Uber.drivers;

DELIMITER $$

-- Проверяем одновременно активность и рейтинг водителя
-- количество водителей с рейтингом не ниже 4.
CREATE FUNCTION is_good_driver(active BOOLEAN, rating DECIMAL(3, 2))
RETURNS TINYINT
DETERMINISTIC
BEGIN
    IF active = 1 AND rating >= 4 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END $$

DELIMITER ;

-- функция отвечает за проверку одного водителя
-- Суммируем единицы, возвращённые функцией: SUM() -За подсчёт всех подходящих водителей.
SELECT SUM(is_good_driver(is_active, rating)) AS good_drivers
FROM drivers;

-- DROP FUNCTION IF EXISTS is_good_driver;
