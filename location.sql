-- ============================================================
--  Inventory Management System
--  File     : 03_create_locations_table.sql
--  Table    : LOCATIONS
--  Database : Oracle SQL Developer
--  Author   : IMS Project
-- ============================================================

-- Drop table if it already exists (safe re-run)
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE LOCATIONS CASCADE CONSTRAINTS';
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- ============================================================
--  Create LOCATIONS Table
-- ============================================================
CREATE TABLE LOCATIONS (

    -- Primary Key
    location_id       RAW(16)          DEFAULT SYS_GUID()   NOT NULL,

    -- Location Details
    building_name     VARCHAR2(200)                          NOT NULL,
    floor             VARCHAR2(50),
    room_number       VARCHAR2(50),

    -- Site Manager (FK → USERS.user_id)
    site_manager      RAW(16),

    -- Audit Timestamps
    created_at        TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,
    updated_at        TIMESTAMP        DEFAULT SYSTIMESTAMP  NOT NULL,

    -- --------------------------------------------------------
    --  Constraints
    -- --------------------------------------------------------

    CONSTRAINT pk_locations
        PRIMARY KEY (location_id),

    -- A building+floor+room combo should be unique
    CONSTRAINT uq_locations_room
        UNIQUE (building_name, floor, room_number)

);
/

-- ============================================================
--  Indexes
-- ============================================================
CREATE INDEX idx_locations_building     ON LOCATIONS (building_name);
CREATE INDEX idx_locations_site_manager ON LOCATIONS (site_manager);
/

-- ============================================================
--  Comments
-- ============================================================
COMMENT ON TABLE  LOCATIONS                  IS 'Physical locations where assets are deployed or stored.';
COMMENT ON COLUMN LOCATIONS.location_id      IS 'Unique identifier (UUID via SYS_GUID).';
COMMENT ON COLUMN LOCATIONS.building_name    IS 'Name or code of the building.';
COMMENT ON COLUMN LOCATIONS.floor            IS 'Floor level e.g. Ground, 1st, 2nd.';
COMMENT ON COLUMN LOCATIONS.room_number      IS 'Room or office number within the floor.';
COMMENT ON COLUMN LOCATIONS.site_manager     IS 'FK to USERS table — person responsible for this location.';
COMMENT ON COLUMN LOCATIONS.created_at       IS 'Record creation timestamp.';
COMMENT ON COLUMN LOCATIONS.updated_at       IS 'Record last-updated timestamp.';
/

-- ============================================================
--  Trigger: auto-update UPDATED_AT on every row change
-- ============================================================
CREATE OR REPLACE TRIGGER trg_locations_updated_at
    BEFORE UPDATE ON LOCATIONS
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
WHERE  table_name = 'LOCATIONS'
ORDER  BY column_id;
/


SELECT username FROM user_users;
