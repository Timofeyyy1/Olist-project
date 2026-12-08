SELECT
    i.order_id,
    s.seller_zip_code_prefix,
    s.seller_state
FROM order_items i
JOIN sellers s USING (seller_id)
WHERE i.order_item_id = 1;