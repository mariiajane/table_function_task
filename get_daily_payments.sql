CREATE OR REPLACE FUNCTION get_daily_payments(
    p_client_id BIGINT,
    p_sd        DATE,
    p_ed        DATE
)
RETURNS TABLE (
    dt     DATE,
    amount MONEY
)
LANGUAGE sql
AS
$$
    WITH days AS (
        SELECT generate_series(p_sd, p_ed, interval '1 day')::date AS dt
    ),
    daily_sums AS (
        SELECT
            date_trunc('day', dt)::date AS dt,
            SUM(amount)::money        AS amount
        FROM clientpayments
        WHERE clientid = p_client_id
          AND dt >= p_sd
          AND dt <  (p_ed + 1)
        GROUP BY date_trunc('day', dt)::date
    )
    SELECT
        d.dt,
        COALESCE(s.amount, 0::money) AS amount
    FROM days d
    LEFT JOIN daily_sums s
      ON s.dt = d.dt
    ORDER BY d.dt;
$$;