-- =====================================================================
-- Demo 4, step 2: normal business activity that must SURVIVE the recovery.
-- Execution context: [PSQL] inside "pgdemo".
-- Start it from [WINDOWS POWERSHELL] with:
--   docker exec -u postgres pgdemo psql -X -f /demo/demo4_good_business.sql
-- =====================================================================

\connect salesdb

INSERT INTO orders (customer_id, order_date, amount, status, note)
SELECT g, CURRENT_DATE, 100 * g, 'NEW', 'PITR-GOOD'
FROM generate_series(1, 5) AS g;

SELECT count(*) AS orders_total,
       count(*) FILTER (WHERE note = 'PITR-GOOD') AS good_new_orders
FROM orders;

\connect hrdb

INSERT INTO activity_log (message)
VALUES ('GOOD: written before the mistake');

SELECT log_id, message FROM activity_log ORDER BY log_id;
