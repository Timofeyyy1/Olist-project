-- Нужен для расстояния продавец-клиент без размножения строк при JOIN.
SELECT
    geolocation_zip_code_prefix AS zip_code_prefix,
    AVG(geolocation_lat)        AS lat,
    AVG(geolocation_lng)        AS lng
FROM geolocation
GROUP BY 1;