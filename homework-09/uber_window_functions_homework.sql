USE uber;

SELECT * FROM trips;
SELECT * FROM cancellations;
SELECT * FROM locations;

-- Учебная база uber доступна только для чтения.
-- Подсчёт поездок включает отменённые, поскольку
-- условие не ограничивает их статус.


-- 1. Проблемные города. --
-- В базе uber отсутствует city_id.
-- Название города получаем из locations.city  через pickup_location_id.
-- Отмены определяем по таблице cancellations.
SELECT l.city, COUNT(*) AS trip_cnt,
    COUNT(DISTINCT c.trip_id) AS cancels_cnt, ROUND(
    COUNT(DISTINCT c.trip_id) * 100.0 / COUNT(*), 2) AS cancel_rate
FROM trips AS t
JOIN locations AS l
    ON t.pickup_location_id = l.location_id
LEFT JOIN cancellations AS c
    ON t.trip_id = c.trip_id
GROUP BY l.city;



-- 2. Динамика активности пользователей --
-- В базе uber пользователь обозначен как rider_id.
-- requested_at — дата и время заказа поездки.
SELECT rider_id, requested_at,
    COUNT(*) OVER (PARTITION BY rider_id
    -- ORDER BY отвечает за порядок накопления
ORDER BY requested_at, trip_id) AS cumulative_trips
FROM trips
-- ORDER BY за порядок отображения результата
ORDER BY rider_id, requested_at, trip_id;



-- 3. Пользовательская ценность   +++
-- Способ 1: GROUP BY — одна строка на пользователя.
SELECT rider_id,
    SUM(total_fare) AS total_spent,
    COUNT(*) AS trips_cnt,
    AVG(total_fare) AS avg_check
FROM trips
-- собирает все поездки одного пользователя в группу
GROUP BY rider_id;



-- 3. Пользовательская ценность
-- Способ 2: оконные функции.
-- Статистика пользователя повторяется для каждой его поездки.
SELECT rider_id,
-- оконные функции не объединяют строки.
    SUM(total_fare) OVER (PARTITION BY rider_id) AS total_spent,
    COUNT(*) OVER (PARTITION BY rider_id) AS trips_cnt,
    AVG(total_fare) OVER (PARTITION BY rider_id) AS avg_check
FROM trips;



