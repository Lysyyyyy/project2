-- Проверка исходного демонстрационного набора
DO $$
BEGIN
    IF (SELECT count(*) FROM orders) <> 5 OR EXISTS (
        SELECT 1 FROM orders o
        JOIN packages p USING (package_id)
        JOIN tariffs t USING (tariff_id)
        JOIN addresses a ON a.address_id = o.delivery_address_id
        WHERE o.total_cost <> round(t.base_cost + p.weight_kg * t.cost_per_kg, 2)
           OR p.weight_kg > t.max_weight
           OR a.client_id <> o.recipient_id OR a.address_type <> 'delivery'
    ) THEN
        RAISE EXCEPTION 'Проверьте число заказов, стоимость, вес и адреса';
    END IF;

    IF EXISTS (
        SELECT 1 FROM orders o
        WHERE o.status_id IS DISTINCT FROM (
            SELECT h.status_id FROM tracking_history h
            WHERE h.order_id = o.order_id
            ORDER BY event_datetime DESC, event_id DESC LIMIT 1
        )
    ) THEN
        RAISE EXCEPTION 'Статус расходится с историей';
    END IF;

    IF EXISTS (
        SELECT 1 FROM orders o LEFT JOIN payments p USING (order_id)
        GROUP BY o.order_id
        HAVING coalesce(sum(p.amount), 0) <>
               CASE WHEN o.payment_status = 'paid' THEN o.total_cost ELSE 0 END
            OR (o.payment_status = 'refunded' AND count(*) FILTER (WHERE p.amount < 0) = 0)
    ) THEN
        RAISE EXCEPTION 'Платежи расходятся со статусом оплаты';
    END IF;
END $$;
