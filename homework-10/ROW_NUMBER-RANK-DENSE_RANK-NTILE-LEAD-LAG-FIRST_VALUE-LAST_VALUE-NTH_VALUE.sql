USE uber;

SELECT * FROM uber.reviews;
SELECT * FROM uber.trips;
SELECT * FROM uber.locations;


-- 1. Нумерация отзывов по получателю
SELECT review_id, reviewee_id, reviewed_at,
	ROW_NUMBER() OVER(PARTITION BY reviewee_id
	ORDER BY reviewed_at, review_id) AS rn
FROM reviews
ORDER BY reviewee_id, rn;


-- 2 Глобальная нумерация поездок по длительности
SELECT trip_id, duration_mins,
	ROW_NUMBER() OVER(ORDER BY duration_mins DESC, trip_id) AS rn
FROM trips
ORDER BY rn;


-- 3 Изменение длительности поездок водителя
-- Для первой поездки каждого водителя duration_diff будет NULL, поскольку предыдущей поездки нет.
SELECT trip_id, driver_id, duration_mins, duration_mins - LAG(duration_mins) 
OVER(PARTITION BY driver_id ORDER BY requested_at, trip_id) AS duration_diff
FROM trips
ORDER BY driver_id, requested_at, trip_id;




-- 4 Первая стоимость поездки в городе
-- В базе нет city_id: используется locations.city.
-- Город определяется по месту отправления.
SELECT t.trip_id, l.city, t.total_fare,
	FIRST_VALUE(t.total_fare) OVER(PARTITION BY l.city
	ORDER BY t.requested_at, t.trip_id) AS first_fare_in_city
FROM trips AS t
JOIN locations AS l
    ON t.pickup_location_id = l.location_id
ORDER BY l.city, t.requested_at, t.trip_id;


-- 5 Последняя стоимость поездки водителя
-- Последняя поездка определяется по времени заказа requested_at, 
-- Если требуется именно последняя завершённая поездка, понадобится фильтр по статусу и соответствующее поле времени.
SELECT trip_id, driver_id, total_fare,
	LAST_VALUE(total_fare) OVER(PARTITION BY driver_id
	ORDER BY requested_at, trip_id
	ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_fare
FROM trips
ORDER BY driver_id, requested_at, trip_id;


-- 6 Вторая поездка пассажира
-- во всех строках будет указан идентификатор его второй поездки. Если поездка была только одна, результат — NULL.
SELECT trip_id, rider_id, requested_at,
	NTH_VALUE(trip_id, 2) OVER(PARTITION BY rider_id
	ORDER BY requested_at, trip_id
	ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS second_trip_id
FROM trips
ORDER BY rider_id, requested_at, trip_id;
