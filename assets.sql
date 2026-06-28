-- ============================================================
--  Inventory Management System
--  File     : 01_create_assets_table.sql
--  Table    : ASSETS  (Hardware / Devices)
--  Database : Oracle SQL Developer
--  Author   : IMS Project
-- ============================================================

-- Drop table if it already exists (safe re-run)
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE ASSETS CASCADE CONSTRAINTS';
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- ============================================================
--  Create ASSETS Table
-- ============================================================
CREATE TABLE ASSETS (

    -- Primary Key
    asset_id          RAW(16)          DEFAULT SYS_GUID()   NOT NULL,

    -- Identification
    asset_tag         VARCHAR2(100)                          NOT NULL,
    category          VARCHAR2(100)                          NOT NULL,
    sub_category      VARCHAR2(100),
    manufacturer      VARCHAR2(150),
    model_number      VARCHAR2(150),
    serial_number     VARCHAR2(150),

    -- Status & Procurement
    status            VARCHAR2(50)     DEFAULT 'Available'  NOT NULL,
    po_no             VARCHAR2(100),

    -- Assignment & Location
    assigned_to       RAW(16),          -- FK → USERS.user_id
    location_id       RAW(16),          -- FK → LOCATIONS.location_id

    -- Dates & Cost
    purchase_date     DATE,
    warranty_expiry   DATE,
    purchase_cost     NUMBER(10, 2),

    -- Audit Timestamps
    created_at        TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,
    updated_at        TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,

    -- --------------------------------------------------------
    --  Constraints
    -- --------------------------------------------------------

    -- Primary Key
    CONSTRAINT pk_assets
        PRIMARY KEY (asset_id),

    -- Unique asset tag per organisation
    CONSTRAINT uq_assets_tag
        UNIQUE (asset_tag),

    -- Status must be one of the allowed values
    CONSTRAINT chk_assets_status
        CHECK (status IN (
            'Available',
            'Assigned',
            'In Repair',
            'Retired',
            'Lost',
            'Disposed'
        )),

    -- Purchase cost cannot be negative
    CONSTRAINT chk_assets_cost
        CHECK (purchase_cost >= 0),

    -- Warranty expiry must be on or after purchase date
    CONSTRAINT chk_assets_warranty
        CHECK (warranty_expiry >= purchase_date OR warranty_expiry IS NULL)

);
/

-- ============================================================
--  Indexes  (improves query performance)
-- ============================================================

-- Frequently filtered / searched columns
CREATE INDEX idx_assets_status       ON ASSETS (status);
CREATE INDEX idx_assets_category     ON ASSETS (category);
CREATE INDEX idx_assets_assigned_to  ON ASSETS (assigned_to);
CREATE INDEX idx_assets_location_id  ON ASSETS (location_id);
CREATE INDEX idx_assets_serial_no    ON ASSETS (serial_number);
/

-- ============================================================
--  Comments (visible in Oracle Data Dictionary)
-- ============================================================
COMMENT ON TABLE  ASSETS                IS 'Master table for all hardware and device assets in the inventory system.';
COMMENT ON COLUMN ASSETS.asset_id       IS 'Unique identifier (UUID via SYS_GUID).';
COMMENT ON COLUMN ASSETS.asset_tag      IS 'Human-readable asset tag / barcode label.';
COMMENT ON COLUMN ASSETS.category       IS 'Top-level category e.g. Laptop, Desktop, Printer.';
COMMENT ON COLUMN ASSETS.sub_category   IS 'Sub-category e.g. Gaming Laptop, Laser Printer.';
COMMENT ON COLUMN ASSETS.manufacturer   IS 'Manufacturer / brand name.';
COMMENT ON COLUMN ASSETS.model_number   IS 'Manufacturer model number.';
COMMENT ON COLUMN ASSETS.serial_number  IS 'Manufacturer serial number (should be unique per device).';
COMMENT ON COLUMN ASSETS.status         IS 'Current lifecycle status of the asset.';
COMMENT ON COLUMN ASSETS.po_no          IS 'Purchase Order number associated with procurement.';
COMMENT ON COLUMN ASSETS.assigned_to    IS 'FK to USERS table — employee the asset is assigned to.';
COMMENT ON COLUMN ASSETS.location_id    IS 'FK to LOCATIONS table — physical location of the asset.';
COMMENT ON COLUMN ASSETS.purchase_date  IS 'Date the asset was purchased.';
COMMENT ON COLUMN ASSETS.warranty_expiry IS 'Date the manufacturer warranty expires.';
COMMENT ON COLUMN ASSETS.purchase_cost  IS 'Original purchase cost in local currency.';
COMMENT ON COLUMN ASSETS.created_at     IS 'Record creation timestamp.';
COMMENT ON COLUMN ASSETS.updated_at     IS 'Record last-updated timestamp.';
/

-- ============================================================
--  Trigger: auto-update UPDATED_AT on every row change
-- ============================================================
CREATE OR REPLACE TRIGGER trg_assets_updated_at
    BEFORE UPDATE ON ASSETS
    FOR EACH ROW
BEGIN
    :NEW.updated_at := SYSTIMESTAMP;
END;
/

-- ============================================================
--  Verify Table Created Successfully
-- ============================================================
SELECT column_name, data_type, data_length, nullable
FROM   user_tab_columns
WHERE  table_name = 'ASSETS'
ORDER  BY column_id;
/