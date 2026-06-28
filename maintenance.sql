-- ============================================================
--  Inventory Management System
--  File     : 05_create_maintenance_tickets_table.sql
--  Table    : MAINTENANCE_TICKETS
--  Database : Oracle SQL Developer
--  Author   : IMS Project
-- ============================================================

-- Drop table if it already exists (safe re-run)
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE MAINTENANCE_TICKETS CASCADE CONSTRAINTS';
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- ============================================================
--  Create MAINTENANCE_TICKETS Table
-- ============================================================
CREATE TABLE MAINTENANCE_TICKETS (

    -- Primary Key
    ticket_id           RAW(16)          DEFAULT SYS_GUID()   NOT NULL,

    -- Linked Asset (FK → ASSETS.asset_id)
    asset_id            RAW(16)                                NOT NULL,

    -- Ticket Details
    ticket_type         VARCHAR2(100)                          NOT NULL,
    issue_description   CLOB,                  -- Oracle equivalent of TEXT

    -- Dates
    opened_date         DATE             DEFAULT SYSDATE       NOT NULL,
    resolved_date       DATE,

    -- Cost of repair/maintenance
    cost                NUMBER(10, 2),

    -- Ticket Status
    status              VARCHAR2(50)     DEFAULT 'Open'        NOT NULL,

    -- Audit Timestamps
    created_at          TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,
    updated_at          TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,

    -- --------------------------------------------------------
    --  Constraints
    -- --------------------------------------------------------

    CONSTRAINT pk_maintenance_tickets
        PRIMARY KEY (ticket_id),

    -- Asset must exist in ASSETS table
    CONSTRAINT fk_tickets_asset
        FOREIGN KEY (asset_id)
        REFERENCES ASSETS (asset_id)
        ON DELETE CASCADE,

    -- Ticket type must be one of the allowed values
    CONSTRAINT chk_tickets_type
        CHECK (ticket_type IN (
            'Repair',
            'Preventive Maintenance',
            'Inspection',
            'Upgrade',
            'Replacement',
            'Software Issue',
            'Hardware Issue',
            'Other'
        )),

    -- Ticket status must be valid
    CONSTRAINT chk_tickets_status
        CHECK (status IN (
            'Open',
            'In Progress',
            'On Hold',
            'Resolved',
            'Closed',
            'Cancelled'
        )),

    -- Cost cannot be negative
    CONSTRAINT chk_tickets_cost
        CHECK (cost >= 0 OR cost IS NULL),

    -- Resolved date must be on or after opened date
    CONSTRAINT chk_tickets_dates
        CHECK (resolved_date >= opened_date OR resolved_date IS NULL)

);
/

-- ============================================================
--  Indexes
-- ============================================================
CREATE INDEX idx_tickets_asset_id     ON MAINTENANCE_TICKETS (asset_id);
CREATE INDEX idx_tickets_status       ON MAINTENANCE_TICKETS (status);
CREATE INDEX idx_tickets_type         ON MAINTENANCE_TICKETS (ticket_type);
CREATE INDEX idx_tickets_opened_date  ON MAINTENANCE_TICKETS (opened_date);
CREATE INDEX idx_tickets_resolved_date ON MAINTENANCE_TICKETS (resolved_date);
/

-- ============================================================
--  Comments
-- ============================================================
COMMENT ON TABLE  MAINTENANCE_TICKETS                    IS 'Maintenance and support tickets raised against assets.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.ticket_id          IS 'Unique identifier (UUID via SYS_GUID).';
COMMENT ON COLUMN MAINTENANCE_TICKETS.asset_id           IS 'FK to ASSETS table — the asset this ticket is raised for.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.ticket_type        IS 'Category of maintenance work e.g. Repair, Inspection, Upgrade.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.issue_description  IS 'Detailed description of the issue or work to be done (CLOB).';
COMMENT ON COLUMN MAINTENANCE_TICKETS.opened_date        IS 'Date the ticket was opened / reported.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.resolved_date      IS 'Date the ticket was resolved or closed.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.cost               IS 'Actual cost incurred for maintenance/repair work.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.status             IS 'Current status of the ticket.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.created_at         IS 'Record creation timestamp.';
COMMENT ON COLUMN MAINTENANCE_TICKETS.updated_at         IS 'Record last-updated timestamp.';
/

-- ============================================================
--  Trigger: auto-update UPDATED_AT on every row change
-- ============================================================
CREATE OR REPLACE TRIGGER trg_tickets_updated_at
    BEFORE UPDATE ON MAINTENANCE_TICKETS
    FOR EACH ROW
BEGIN
    :NEW.updated_at := SYSTIMESTAMP;
END;
/

-- ============================================================
--  Useful Views for Reporting
-- ============================================================

-- Open tickets with asset details
CREATE OR REPLACE VIEW vw_open_tickets AS
SELECT
    t.ticket_id,
    a.asset_tag,
    a.category,
    a.manufacturer,
    a.model_number,
    t.ticket_type,
    t.issue_description,
    t.opened_date,
    t.status,
    t.cost
FROM   MAINTENANCE_TICKETS t
JOIN   ASSETS               a ON a.asset_id = t.asset_id
WHERE  t.status NOT IN ('Resolved', 'Closed', 'Cancelled');
/

-- ============================================================
--  Verify Table Created Successfully
-- ============================================================
SELECT column_name, data_type, data_length, nullable
FROM   user_tab_columns
WHERE  table_name = 'MAINTENANCE_TICKETS'
ORDER  BY column_id;
/

SELECT username FROM user_users;
