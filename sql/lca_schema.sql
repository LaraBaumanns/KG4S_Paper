-- =============================================================================
-- LCA (Life Cycle Assessment) Database Schema
-- HDPE Production and Climate Change Characterisation Factors
-- =============================================================================

CREATE DATABASE IF NOT EXISTS lca;
USE lca;

-- =============================================================================
-- Table 1: HDPE Flow Data
-- Source: HDPE_Beispieldatensatz.csv
-- =============================================================================

CREATE TABLE hdpe_flows (
    id INT AUTO_INCREMENT PRIMARY KEY,
    activity VARCHAR(500) NOT NULL,
    flow VARCHAR(500) NOT NULL,
    flow_type VARCHAR(50) NOT NULL,
    flow_direction VARCHAR(20) NOT NULL,
    kategorie VARCHAR(500),
    measure DECIMAL(30, 20),
    unit VARCHAR(50),
    INDEX idx_activity (activity),
    INDEX idx_flow (flow),
    INDEX idx_flow_type (flow_type),
    INDEX idx_flow_direction (flow_direction)
);

-- =============================================================================
-- Table 2: Characterisation Factors (Climate Change 2017)
-- Source: Charakterisierungsfaktoren_ClimateChange2017.csv
-- =============================================================================

CREATE TABLE characterisation_factors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    elementary_flow VARCHAR(500) NOT NULL,
    ef_categories VARCHAR(500) NOT NULL,
    cf DECIMAL(20, 10),
    cf_unit VARCHAR(100),
    INDEX idx_elementary_flow (elementary_flow),
    INDEX idx_ef_categories (ef_categories)
);

-- =============================================================================
-- Data Import from CSV files
-- =============================================================================

LOAD DATA INFILE '/docker-entrypoint-initdb.d/lca/HDPE_Beispieldatensatz.csv'
INTO TABLE hdpe_flows
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(activity, flow, flow_type, flow_direction, kategorie, measure, unit);

LOAD DATA INFILE '/docker-entrypoint-initdb.d/lca/Charakterisierungsfaktoren_ClimateChange2017.csv'
INTO TABLE characterisation_factors
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(elementary_flow, ef_categories, cf, cf_unit);
