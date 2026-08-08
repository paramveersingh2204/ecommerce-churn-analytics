-- Create Cleaned Fact Table
DROP TABLE IF EXISTS public.fact_sales_clean;

CREATE TABLE public.fact_sales_clean AS
SELECT 
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    country,
    (quantity * unit_price) AS line_total,
    DATE_TRUNC('month', invoice_date) AS invoice_month
FROM public.raw_online_retail
WHERE customer_id IS NOT NULL               -- Remove missing customer profiles
  AND quantity > 0                          -- Exclude order cancellations and negative quantities
  AND unit_price > 0                        -- Exclude invalid zero or negative unit prices
  AND invoice_no NOT LIKE 'C%';             -- Filter out explicitly flagged cancellation invoices

-- Primary Key & Indexes
ALTER TABLE public.fact_sales_clean ADD PRIMARY KEY (invoice_no, stock_code, invoice_date);
CREATE INDEX idx_fact_sales_customer ON public.fact_sales_clean(customer_id);
CREATE INDEX idx_fact_sales_date ON public.fact_sales_clean(invoice_date);