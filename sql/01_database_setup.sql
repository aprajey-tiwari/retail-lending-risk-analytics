-- =====================================================
-- PROJECT: Retail Lending Risk Analytics & Data Pipeline
-- PHASE 02: Database and Schema Setup
-- DATABASE: retail_lending_risk_db
-- =====================================================

-- Create database separately before running this script.
-- CREATE DATABASE retail_lending_risk_db;

-- 1. Create logical data layers

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- 2. Create raw customer credit table

CREATE TABLE IF NOT EXISTS raw.customer_credit (

    customer_id INTEGER,

    serious_delinquency INTEGER,

    revolving_utilization NUMERIC,

    age INTEGER,

    dpd_30_59_count INTEGER,

    debt_ratio NUMERIC,

    monthly_income NUMERIC,

    open_credit_lines INTEGER,

    dpd_90_plus_count INTEGER,

    real_estate_loans INTEGER,

    dpd_60_89_count INTEGER,

    number_of_dependents INTEGER

);

-- 3. Verify database schemas

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw', 'staging', 'analytics');

-- 4. Verify raw table structure

SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'customer_credit'
ORDER BY ordinal_position;
