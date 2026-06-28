CREATE TABLE ASSETS
(
    asset_id NUMBER GENERATED ALWAYS AS IDENTITY,

    asset_tag VARCHAR2(50) UNIQUE,

    category VARCHAR2(100),

    manufacturer VARCHAR2(100),

    status VARCHAR2(50),

    CONSTRAINT pk_assets
    PRIMARY KEY(asset_id)
);