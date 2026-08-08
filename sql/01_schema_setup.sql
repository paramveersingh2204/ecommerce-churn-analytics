-- Create Staging Table for Raw Ingestion
CREATE TABLE IF NOT EXISTS public.raw_online_retail (
    invoice_no VARCHAR(20),
    stock_code VARCHAR(20),
    description TEXT,
    quantity INT,
    invoice_date TIMESTAMP,
    unit_price NUMERIC(10, 2),
    customer_id INT,
    country VARCHAR(100)
);

-- Indexing for Query Performance
CREATE INDEX IF NOT EXISTS idx_raw_invoice_date ON public.raw_online_retail(invoice_date);
CREATE INDEX IF NOT EXISTS idx_raw_customer_id ON public.raw_online_retail(customer_id);