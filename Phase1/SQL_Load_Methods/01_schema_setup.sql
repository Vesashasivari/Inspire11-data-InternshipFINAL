-- Create the exact schemas mentioned in the guide
CREATE SCHEMA IF NOT EXISTS landing;
CREATE SCHEMA IF NOT EXISTS staging;

-- Create Configuration & Auditing tables inside staging
CREATE TABLE IF NOT EXISTS staging.etl_config (
    table_name VARCHAR(100) PRIMARY KEY,
    last_loaded_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.audit_log (
    audit_id SERIAL PRIMARY KEY,
    procedure_name VARCHAR(100),
    error_message TEXT,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Landing and Staging data tables
CREATE TABLE IF NOT EXISTS landing.sales_data (
    sale_id INT,
    product_name VARCHAR(100),
    amount NUMERIC(10, 2),
    is_deleted BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.sales_data (
    sale_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    amount NUMERIC(10, 2),
    updated_at TIMESTAMP
);

-- Seed initial configuration timestamp and dummy data
INSERT INTO staging.etl_config (table_name, last_loaded_timestamp)
VALUES ('sales_data', '2000-01-01 00:00:00')
ON CONFLICT (table_name) DO NOTHING;

INSERT INTO landing.sales_data (sale_id, product_name, amount, is_deleted, updated_at) VALUES
(101, 'Monitor', 250.00, FALSE, '2026-11-23 09:00:00'),
(102, 'Docking Station', 120.00, FALSE, '2026-11-23 09:15:00'),
(103, 'Webcam', 80.00, FALSE, '2026-11-23 09:30:00');
