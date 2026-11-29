USE `100726-wdm_rabe`;


-- 1 Цветные принтеры.
SELECT *
FROM Printer
WHERE color = 'y';


-- 2. Модели и цены товаров производителя B
SELECT Product.model, PC.price
FROM Product
JOIN PC ON Product.model = PC.model
WHERE Product.maker = 'B'

UNION ALL

SELECT Product.model, Laptop.price
FROM Product
JOIN Laptop ON Product.model = Laptop.model
WHERE Product.maker = 'B'

UNION ALL

SELECT Product.model, Printer.price
FROM Product
JOIN Printer ON Product.model = Printer.model
WHERE Product.maker = 'B';



-- 3 Производители PC, не выпускающие Laptop
-- внешний запрос находит производителей ПК, а подзапрос исключает тех, у кого есть ноутбуки
SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND maker NOT IN (
SELECT maker
FROM Product
WHERE type = 'Laptop'
  );
  
  
  -- 4. Производители PC со скоростью >= 450 МГц
SELECT DISTINCT Product.maker
FROM Product
JOIN PC ON Product.model = PC.model
WHERE PC.speed >= 450;
  
  
  -- 5. Средняя скорость всех PC
SELECT ROUND(AVG(speed), 2) AS avg_speed
FROM PC;



-- 6. Средний размер экрана Laptop по производителям
SELECT Product.maker,
       ROUND(AVG(Laptop.screen), 2) AS avg_screen
FROM Product
JOIN Laptop ON Product.model = Laptop.model
GROUP BY Product.maker;
