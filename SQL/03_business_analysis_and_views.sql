CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE analytics.purchases (
    invoice_no TEXT NOT NULL,
    stock_code TEXT,
    description TEXT,
    quantity NUMERIC(18, 4) NOT NULL,
    invoice_date TIMESTAMP WITHOUT TIME ZONE NOT NULL,
    unit_price NUMERIC(18, 6) NOT NULL,
    customer_id TEXT,
    country TEXT,
    line_amount NUMERIC(20, 6) NOT NULL,

    CONSTRAINT purchases_positive_quantity
        CHECK (quantity > 0),

    CONSTRAINT purchases_positive_price
        CHECK (unit_price > 0)
);

CREATE TABLE analytics.customers (
    customer_id TEXT PRIMARY KEY,
    analysis_date TIMESTAMP WITHOUT TIME ZONE NOT NULL,
    first_purchase_date TIMESTAMP WITHOUT TIME ZONE NOT NULL,
    last_purchase_date TIMESTAMP WITHOUT TIME ZONE NOT NULL,

    recency_days INTEGER NOT NULL,
    frequency INTEGER NOT NULL,

    monetary NUMERIC(20, 6) NOT NULL,
    average_order_value NUMERIC(20, 6) NOT NULL,

    r_score INTEGER NOT NULL CHECK (r_score BETWEEN 1 AND 5),
    f_score INTEGER NOT NULL CHECK (f_score BETWEEN 1 AND 5),
    m_score INTEGER NOT NULL CHECK (m_score BETWEEN 1 AND 5),

    rfm_code TEXT NOT NULL,
    rfm_total_score INTEGER NOT NULL,
    segment TEXT NOT NULL,

    negative_transaction_amount_abs NUMERIC(20, 6),
    cancellation_rows INTEGER,
    signed_transaction_balance NUMERIC(20, 6),

    has_negative_transactions BOOLEAN,
    negative_to_purchase_pct NUMERIC(20, 6),
    negative_amount_review_flag BOOLEAN,

    CONSTRAINT customers_positive_frequency
        CHECK (frequency >= 1),

    CONSTRAINT customers_positive_monetary
        CHECK (monetary > 0),

    CONSTRAINT customers_valid_recency
        CHECK (recency_days >= 1)
);


-----

--- Data Validation 


SELECT
    'Purchase rows' AS metric,
    COUNT(*)::NUMERIC AS actual_value
FROM analytics.purchases

UNION ALL

SELECT
    'Customer rows',
    COUNT(*)::NUMERIC
FROM analytics.customers

UNION ALL

SELECT
    'Purchase orders',
    COUNT(DISTINCT invoice_no)::NUMERIC
FROM analytics.purchases

UNION ALL

SELECT
    'Identified purchasing customers',
    COUNT(DISTINCT customer_id)::NUMERIC
FROM analytics.purchases

UNION ALL

SELECT
    'Purchase Revenue',
    ROUND(SUM(line_amount), 2)
FROM analytics.purchases

UNION ALL

SELECT
    'Customer RFM Monetary',
    ROUND(SUM(monetary), 2)
FROM analytics.customers;


------


---- Missing Customer id check 

SELECT
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_id_rows,

    COUNT(*) FILTER (
        WHERE customer_id = ''
    ) AS empty_string_customer_id_rows,

    MIN(invoice_date) AS first_purchase,
    MAX(invoice_date) AS last_purchase

FROM analytics.purchases;


-----


----Identified-customer revenue reconciliation


SELECT
    ROUND(
        (
            SELECT SUM(line_amount)
            FROM analytics.purchases
            WHERE customer_id IS NOT NULL
        ),
        2
    ) AS identified_purchase_revenue,

    ROUND(
        (
            SELECT SUM(monetary)
            FROM analytics.customers
        ),
        2
    ) AS rfm_monetary;


------


---- Missing IDs and customer mapping validation

SELECT
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_id_rows,

    COUNT(*) FILTER (
        WHERE customer_id = ''
    ) AS empty_customer_id_rows,

    MIN(invoice_date) AS first_purchase,
    MAX(invoice_date) AS last_purchase

FROM analytics.purchases;


-----


---- Customer Mapping 

SELECT
    COUNT(*) AS unmapped_identified_purchase_rows
FROM analytics.purchases AS p
LEFT JOIN analytics.customers AS c
    ON p.customer_id = c.customer_id
WHERE p.customer_id IS NOT NULL
  AND c.customer_id IS NULL;


-----

----SQL business analysis: overview KPIs

SELECT
    ROUND(
        SUM(line_amount),
        2
    ) AS purchase_revenue,

    COUNT(DISTINCT invoice_no) AS purchase_orders,

    COUNT(DISTINCT customer_id)
        AS identified_purchasing_customers,

    ROUND(
        SUM(line_amount)
        / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS average_order_value,

    ROUND(
        SUM(line_amount) FILTER (
            WHERE customer_id IS NOT NULL
        ),
        2
    ) AS identified_customer_purchase_revenue

FROM analytics.purchases;


---- Monthly purchase analysis

CREATE OR REPLACE VIEW analytics.v_monthly_purchases AS

WITH observation_window AS (
    SELECT
        MIN(invoice_date)::DATE AS first_observed_day,
        MAX(invoice_date)::DATE AS last_observed_day
    FROM analytics.purchases
),

monthly AS (
    SELECT
        DATE_TRUNC(
            'month',
            invoice_date
        )::DATE AS month_start,

        SUM(line_amount) AS purchase_revenue,

        COUNT(DISTINCT invoice_no) AS purchase_orders,

        COUNT(DISTINCT customer_id)
            AS identified_customers

    FROM analytics.purchases

    GROUP BY
        DATE_TRUNC('month', invoice_date)::DATE
)

SELECT
    m.month_start,

    m.purchase_revenue,

    m.purchase_orders,

    m.identified_customers,

    m.purchase_revenue
        / NULLIF(m.purchase_orders, 0)
        AS average_order_value,

    CASE
        WHEN
            m.month_start < o.first_observed_day
            OR
            (
                m.month_start
                + INTERVAL '1 month'
                - INTERVAL '1 day'
            )::DATE > o.last_observed_day

        THEN 'Partial observation month'

        ELSE 'Within observation window'

    END AS coverage_note

FROM monthly AS m
CROSS JOIN observation_window AS o;

SELECT
    month_start,
    ROUND(purchase_revenue, 2) AS purchase_revenue,
    purchase_orders,
    identified_customers,
    ROUND(average_order_value, 2) AS average_order_value,
    coverage_note

FROM analytics.v_monthly_purchases

ORDER BY month_start;


---- Country Performance 

CREATE OR REPLACE VIEW analytics.v_country_purchases AS

WITH country_totals AS (
    SELECT
        country,

        SUM(line_amount) AS purchase_revenue,

        COUNT(DISTINCT invoice_no) AS purchase_orders,

        COUNT(DISTINCT customer_id)
            AS identified_customers

    FROM analytics.purchases

    GROUP BY country
)

SELECT
    country,

    purchase_revenue,

    purchase_orders,

    identified_customers,

    purchase_revenue
        / NULLIF(purchase_orders, 0)
        AS average_order_value,

    100.0 * purchase_revenue
        / NULLIF(
            SUM(purchase_revenue) OVER (),
            0
        )
        AS purchase_revenue_share_pct

FROM country_totals;


SELECT
    country,
    ROUND(purchase_revenue, 2) AS purchase_revenue,
    purchase_orders,
    identified_customers,
    ROUND(
        purchase_revenue_share_pct,
        2
    ) AS purchase_revenue_share_pct,
    ROUND(
        average_order_value,
        2
    ) AS average_order_value

FROM analytics.v_country_purchases

ORDER BY purchase_revenue DESC

LIMIT 10;


---- Customer Segment 

CREATE OR REPLACE VIEW analytics.v_segment_summary AS

WITH segment_totals AS (
    SELECT
        segment,

        COUNT(*) AS customer_count,

        SUM(monetary) AS purchase_revenue,

        AVG(recency_days) AS avg_recency_days,

        AVG(frequency) AS avg_orders_per_customer,

        AVG(monetary) AS avg_purchase_value_per_customer,

        COUNT(*) FILTER (
            WHERE negative_amount_review_flag IS TRUE
        ) AS flagged_customer_count

    FROM analytics.customers

    GROUP BY segment
)

SELECT
    segment,

    customer_count,

    100.0 * customer_count
        / NULLIF(
            SUM(customer_count) OVER (),
            0
        )
        AS customer_share_pct,

    purchase_revenue,

    100.0 * purchase_revenue
        / NULLIF(
            SUM(purchase_revenue) OVER (),
            0
        )
        AS purchase_revenue_share_pct,

    avg_recency_days,

    avg_orders_per_customer,

    avg_purchase_value_per_customer,

    flagged_customer_count

FROM segment_totals;

SELECT
    segment,
    customer_count,

    ROUND(
        customer_share_pct,
        2
    ) AS customer_share_pct,

    ROUND(
        purchase_revenue,
        2
    ) AS purchase_revenue,

    ROUND(
        purchase_revenue_share_pct,
        2
    ) AS purchase_revenue_share_pct,

    flagged_customer_count

FROM analytics.v_segment_summary

ORDER BY purchase_revenue DESC;


----  Repeat customers and review KPIs

SELECT
    COUNT(*) AS identified_purchasing_customers,

    COUNT(*) FILTER (
        WHERE frequency = 1
    ) AS single_order_customers,

    COUNT(*) FILTER (
        WHERE frequency >= 2
    ) AS repeat_customers,

    ROUND(
        100.0
        * COUNT(*) FILTER (
            WHERE frequency >= 2
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customer_rate_pct,

    COUNT(*) FILTER (
        WHERE has_negative_transactions IS TRUE
    ) AS customers_with_negative_transactions,

    COUNT(*) FILTER (
        WHERE negative_amount_review_flag IS TRUE
    ) AS flagged_customers

FROM analytics.customers;


---- Purchase View for Power bi 

CREATE OR REPLACE VIEW analytics.v_purchase_detail AS

SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,

    invoice_date::DATE AS purchase_date,

    unit_price,
    customer_id,
    country,
    line_amount

FROM analytics.purchases;

SELECT *
FROM analytics.v_purchase_detail
LIMIT 5;

---- 

SELECT
    'Purchase detail rows' AS check_name,
    COUNT(*)::NUMERIC AS actual_value
FROM analytics.v_purchase_detail

UNION ALL

SELECT
    'Monthly revenue total',
    ROUND(SUM(purchase_revenue), 2)
FROM analytics.v_monthly_purchases

UNION ALL

SELECT
    'Country revenue total',
    ROUND(SUM(purchase_revenue), 2)
FROM analytics.v_country_purchases

UNION ALL

SELECT
    'Segment customer total',
    SUM(customer_count)
FROM analytics.v_segment_summary

UNION ALL

SELECT
    'Segment purchase revenue total',
    ROUND(SUM(purchase_revenue), 2)
FROM analytics.v_segment_summary;

