-- Одна строка на почтовый индекс: средние координаты.
-- В geolocation есть точки вне Бразилии (ошибки данных), они искажали среднее,
-- поэтому оставляем только точки в границах страны:
-- широта от -34 до 5.5, долгота от -74 до -34.

SELECT
    geolocation_zip_code_prefix AS zip_code_prefix,
    AVG(geolocation_lat)        AS lat,
    AVG(geolocation_lng)        AS lng
FROM geolocation
WHERE geolocation_lat BETWEEN -34 AND 5.5
  AND geolocation_lng BETWEEN -74 AND -34
GROUP BY 1;