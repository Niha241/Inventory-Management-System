-- ============================================================
--  Inventory Management System
--  File     : 04_create_vendors_table.sql
--  Table    : VENDORS
--  Database : Oracle SQL Developer
--  Author   : IMS Project
-- ============================================================

-- Drop table if it already exists (safe re-run)
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE VENDORS CASCADE CONSTRAINTS';
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- ============================================================
--  Create VENDORS Table
-- ============================================================
CREATE TABLE VENDORS (

    -- Primary Key
    vendor_id         RAW(16)          DEFAULT SYS_GUID()   NOT NULL,

    -- Company Details
    company_name      VARCHAR2(200)                          NOT NULL,
    contact_name      VARCHAR2(150),
    contact_email     VARCHAR2(200),
    contact_phone     VARCHAR2(50),
    support_portal    VARCHAR2(500),

    -- Audit Timestamps
    created_at        TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,
    updated_at        TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,

    -- --------------------------------------------------------
    --  Constraints
    -- --------------------------------------------------------

    CONSTRAINT pk_vendors
        PRIMARY KEY (vendor_id),

    -- Company name must be unique
    CONSTRAINT uq_vendors_company
        UNIQUE (company_name),

    -- Basic email format check
    CONSTRAINT chk_vendors_email
        CHECK (contact_email LIKE '%@%.%' OR contact_email IS NULL)

);
/

-- ============================================================
--  Indexes
-- ============================================================
--CREATE INDEX idx_vendors_company_name  ON VENDORS (company_name);
CREATE INDEX idx_vendors_contact_email ON VENDORS (contact_email);
/

-- ============================================================
--  Comments
-- ============================================================
COMMENT ON TABLE  VENDORS                   IS 'Vendor and supplier records for asset procurement and support.';
COMMENT ON COLUMN VENDORS.vendor_id         IS 'Unique identifier (UUID via SYS_GUID).';
COMMENT ON COLUMN VENDORS.company_name      IS 'Official registered company name of the vendor.';
COMMENT ON COLUMN VENDORS.contact_name      IS 'Primary contact person at the vendor.';
COMMENT ON COLUMN VENDORS.contact_email     IS 'Primary contact email address.';
COMMENT ON COLUMN VENDORS.contact_phone     IS 'Primary contact phone number including country code.';
COMMENT ON COLUMN VENDORS.support_portal    IS 'URL of the vendor support or ticketing portal.';
COMMENT ON COLUMN VENDORS.created_at        IS 'Record creation timestamp.';
COMMENT ON COLUMN VENDORS.updated_at        IS 'Record last-updated timestamp.';
/

-- ============================================================
--  Trigger: auto-update UPDATED_AT on every row change
-- ============================================================
CREATE OR REPLACE TRIGGER trg_vendors_updated_at
    BEFORE UPDATE ON VENDORS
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
WHERE  table_name = 'VENDORS'
ORDER  BY column_id;
/

SELECT username FROM user_users;

