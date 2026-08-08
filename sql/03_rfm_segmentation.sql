-- Create Customer RFM Metrics Dimension Table
DROP TABLE IF EXISTS public.dim_customer_rfm;

CREATE TABLE public.dim_customer_rfm AS
WITH base_rfm AS (
    SELECT 
        customer_id,
        MAX(invoice_date) AS max_order_date,
        COUNT(DISTINCT invoice_no) AS total_orders,
        SUM(line_total) AS total_spend,
        -- Calculate Recency relative to the dataset max date
        (SELECT MAX(invoice_date)::DATE FROM public.fact_sales_clean) - MAX(invoice_date)::DATE AS recency_days
    FROM public.fact_sales_clean
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT 
        customer_id,
        recency_days,
        total_orders,
        total_spend,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,  -- Lower recency days = higher score (5)
        NTILE(5) OVER (ORDER BY total_orders ASC) AS f_score,     -- Higher frequency = higher score (5)
        NTILE(5) OVER (ORDER BY total_spend ASC) AS m_score       -- Higher monetary spend = higher score (5)
    FROM base_rfm
)
SELECT 
    customer_id,
    recency_days,
    total_orders,
    total_spend,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) AS total_rfm_score,
    CASE 
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 3 AND f_score <= 2 THEN 'Promising / Recent'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At-Risk High Value'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost / Inactive'
        ELSE 'Needs Attention'
    END AS customer_segment
FROM rfm_scores;

-- Primary Key Indexing
ALTER TABLE public.dim_customer_rfm ADD PRIMARY KEY (customer_id);