
SELECT COUNT(*) AS total_records
FROM traffic;

SELECT *
FROM traffic
LIMIT 10;



PRAGMA table_info(traffic);


SELECT
    CAST(strftime('%Y', date_time) AS INTEGER) AS year,
    COUNT(*) AS hours_recorded,
    SUM(traffic_volume) AS total_traffic,
    ROUND(AVG(traffic_volume), 2) AS average_traffic
FROM traffic
WHERE CAST(strftime('%Y', date_time) AS INTEGER)
      BETWEEN 2012 AND 2017
GROUP BY year
ORDER BY year;


WITH yearly AS (
    SELECT
        CAST(strftime('%Y', date_time) AS INTEGER) AS year,
        SUM(traffic_volume) AS total_traffic
    FROM traffic
    WHERE CAST(strftime('%Y', date_time) AS INTEGER)
          BETWEEN 2012 AND 2017
    GROUP BY year
)
SELECT
    year,
    total_traffic,
    LAG(total_traffic) OVER (ORDER BY year) AS previous_year,
    ROUND(
        100.0 * (
            total_traffic -
            LAG(total_traffic) OVER (ORDER BY year)
        ) / NULLIF(
            LAG(total_traffic) OVER (ORDER BY year), 0
        ), 2
    ) AS percentage_change
FROM yearly
ORDER BY year;


SELECT
    strftime('%Y', date_time) AS year,
    ROUND(AVG(temp), 2) AS average_temperature_kelvin,
    ROUND(MIN(temp), 2) AS minimum_temperature_kelvin,
    ROUND(MAX(temp), 2) AS maximum_temperature_kelvin
FROM traffic
WHERE strftime('%m-%d', date_time) = '01-01'
  AND strftime('%Y', date_time) BETWEEN '2015' AND '2017'
GROUP BY year
ORDER BY year;


SELECT
    strftime('%Y', date_time) AS year,
    ROUND(AVG(temp), 2) AS average_temperature_kelvin,
    ROUND(MIN(temp), 2) AS minimum_temperature_kelvin,
    ROUND(MAX(temp), 2) AS maximum_temperature_kelvin
FROM traffic
WHERE strftime('%Y', date_time) BETWEEN '2015' AND '2017'
  AND strftime('%m', date_time) = '09'
  AND strftime('%w', date_time) = '1'
  AND CAST(strftime('%d', date_time) AS INTEGER) <= 7
GROUP BY year
ORDER BY year;


SELECT
    COUNT(traffic_volume) AS record_count,
    ROUND(AVG(traffic_volume), 2) AS mean_traffic,
    MIN(traffic_volume) AS minimum_traffic,
    MAX(traffic_volume) AS maximum_traffic,
    MAX(traffic_volume) - MIN(traffic_volume) AS traffic_range
FROM traffic;


WITH ranked AS (
    SELECT
        traffic_volume,
        ROW_NUMBER() OVER (ORDER BY traffic_volume) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM traffic
)
SELECT AVG(traffic_volume) AS median_traffic
FROM ranked
WHERE rn IN (
    (total_rows + 1) / 2,
    (total_rows + 2) / 2
);



WITH events AS (
    SELECT
        CASE WHEN traffic_volume > 5500
             THEN 1 ELSE 0 END AS congestion,
        CASE WHEN weather_main = 'Clear'
             THEN 1 ELSE 0 END AS clear_weather,
        CASE WHEN temp > 292
             THEN 1 ELSE 0 END AS high_temperature
    FROM traffic
),
totals AS (
    SELECT
        COUNT(*) AS n,
        SUM(congestion) AS congestion_count,
        SUM(clear_weather) AS clear_count,
        SUM(congestion * clear_weather) AS both_count,
        SUM(congestion * high_temperature) AS congestion_high_temp
    FROM events
)
SELECT
    ROUND(1.0 * congestion_count / n, 4)
        AS probability_congestion,
    ROUND(1.0 * clear_count / n, 4)
        AS probability_clear_weather,
    ROUND(1.0 * both_count / n, 4)
        AS probability_congestion_and_clear,
    ROUND(1.0 * both_count / congestion_count, 4)
        AS probability_clear_given_congestion,
    ROUND(1.0 * congestion_high_temp / congestion_count, 4)
        AS probability_high_temp_given_congestion
FROM totals;


WITH events AS (
    SELECT
        CASE WHEN traffic_volume > 5500
             THEN 1 ELSE 0 END AS congestion,
        CASE WHEN weather_main = 'Clear'
             THEN 1 ELSE 0 END AS clear_weather
    FROM traffic
)
SELECT
    AVG(congestion * clear_weather) AS probability_both,
    AVG(congestion) * AVG(clear_weather) AS probability_if_independent
FROM events;


WITH events AS (
    SELECT
        CASE WHEN traffic_volume > 5500
             THEN 1 ELSE 0 END AS congestion,
        CASE WHEN weather_main = 'Clear'
             THEN 1 ELSE 0 END AS clear_weather
    FROM traffic
),
counts AS (
    SELECT
        SUM(CASE WHEN clear_weather = 1
                  AND congestion = 1 THEN 1 ELSE 0 END) AS a,
        SUM(CASE WHEN clear_weather = 1
                  AND congestion = 0 THEN 1 ELSE 0 END) AS b,
        SUM(CASE WHEN clear_weather = 0
                  AND congestion = 1 THEN 1 ELSE 0 END) AS c,
        SUM(CASE WHEN clear_weather = 0
                  AND congestion = 0 THEN 1 ELSE 0 END) AS d
    FROM events
)
SELECT
    1.0 * a * d / NULLIF(b * c, 0) AS odds_ratio
FROM counts;

