-- no iof rolls ordered
select count(order_id) from customer_orders;

-- no of unique customer order
select count(distinct customer_id) from customer_orders;

-- successfull order delivered by each driver
select driver_id, count(distinct order_id) as no_of_sdo from driver_order where cancellation is null group by driver_id;

-- no of each type of rolls delivered
SELECT roll_id, COUNT(roll_id)
FROM customer_orders c
LEFT JOIN driver_order d
ON c.order_id=d.order_id
WHERE cancellation is NULL
GROUP BY roll_id;

-- no of veg and non veg roll order by each customer
SELECT customer_id, 
    SUM(IF(roll_id = 2, 1, 0)) AS veg_roll, 
    SUM(IF(roll_id = 1, 1, 0)) AS non_veg_roll 
FROM customer_orders 
GROUP BY customer_id;

-- max no of roll delivered in single order
select d.order_id, count(c.order_id) from driver_order as d 
join customer_orders as c on c.order_id = d.order_id where d.cancellation is null
group by d.order_id
ORDER BY count(c.order_id) DESC
LIMIT 1;

-- for each customer no. of devlivered roll with at least 1 change and with no change
SELECT c.customer_id, 
  SUM(IF(c.not_include_items IS NOT NULL OR c.extra_items_included IS NOT NULL, 1, 0)) AS at_least_1_change,
  SUM(IF(c.not_include_items IS NULL AND c.extra_items_included IS NULL, 1, 0)) AS no_change
FROM customer_orders AS c
JOIN driver_order AS d ON d.order_id = c.order_id
WHERE d.cancellation IS NULL
GROUP BY c.customer_id;

-- how many delivered rolls had both exclusion and include
-- column bna ke count karo ya sum if use karlo
SELECT SUM(IF(c.not_include_items IS not NULL AND c.extra_items_included IS not NULL, 1, 0)) as both_e_i_delv
FROM customer_orders AS c
JOIN driver_order AS d ON d.order_id = c.order_id
WHERE d.cancellation IS NULL
;

-- no of rolls orderd for each hour of a day
SELECT 
  CONCAT(LPAD(HOUR(order_date), 2, '0'), '-', LPAD(HOUR(order_date) + 1, 2, '0')) AS hour_range,
  COUNT(*) AS total_orders
FROM customer_orders
GROUP BY hour_range
ORDER BY hour_range;
-- alternate
SELECT 
HOUR(order_date) AS order_hour,
COUNT(*) AS no_of_rolls
FROM customer_orders
GROUP BY HOUR(order_date)
ORDER BY HOUR(order_date)

-- no of order for each day of week
SELECT 
  DAYname(order_date) AS day_of_week,
  COUNT(*) AS total_orders
FROM customer_orders
GROUP BY day_of_week;

-- avg time in minutes taken taken by driver to arrive fassos HQ
SELECT 
    d.driver_id,
    AVG(TIMESTAMPDIFF(MINUTE, c.order_date, d.pickup_time)) AS avg_arrival_minutes
FROM customer_orders AS c
JOIN driver_order AS d ON c.order_id = d.order_id
WHERE d.cancellation IS NULL
  AND d.pickup_time IS NOT NULL
  AND TIMESTAMPDIFF(MINUTE, c.order_date, d.pickup_time) BETWEEN 0 AND 120
GROUP BY d.driver_id;


-- avg distance travelled for each customer
SELECT c.customer_id, AVG(d.distance)
FROM customer_orders c
LEFT JOIN driver_order d 
    ON c.order_id = d.order_id
WHERE d.cancellation IS NULL
GROUP BY c.customer_id
-- diff btw longest and the shortest delivery time overall for all orderes
SELECT 
    MAX(CAST(REPLACE(REPLACE(duration, 'minutes', ''), 'mins', '') AS UNSIGNED)) -
    MIN(CAST(REPLACE(REPLACE(duration, 'minutes', ''), 'mins', '') AS UNSIGNED)) AS overall_diff_duration
FROM driver_order
WHERE cancellation IS NULL
  AND duration IS NOT NULL;

-- avg speed im km/h of each driver
select driver_id, round(avg((distance/duration)*60),2) as avg_speed from driver_order
where cancellation is null 
and distance is not null
and duration is not null
group by driver_id;
-- successfull driver percentage
SELECT 
    driver_id, 
    (SUM(IF(cancellation IS NULL, 1, 0)) / COUNT(*)) * 100 AS per
FROM driver_order
GROUP BY driver_id;


