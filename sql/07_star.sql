BEGIN;
CREATE SCHEMA mart;
CREATE TABLE mart.dim_date (
    calendar_date date PRIMARY KEY,
    year_no integer NOT NULL,
    month_no integer NOT NULL CHECK (month_no BETWEEN 1 AND 12),
    day_no integer NOT NULL CHECK (day_no BETWEEN 1 AND 31)
);
CREATE TABLE mart.dim_property (
    property_id integer PRIMARY KEY,
    city_name text NOT NULL,
    address_line text NOT NULL,
    type_name text NOT NULL,
    owner_name text NOT NULL
);
CREATE TABLE mart.dim_tenant (
    tenant_id integer PRIMARY KEY,
    full_name text NOT NULL
);
CREATE TABLE mart.fact_payment (
    booking_id integer NOT NULL,
    payment_no integer NOT NULL,
    calendar_date date NOT NULL REFERENCES mart.dim_date,
    property_id integer NOT NULL REFERENCES mart.dim_property,
    tenant_id integer NOT NULL REFERENCES mart.dim_tenant,
    amount numeric(12,2) NOT NULL CHECK (amount > 0),
    PRIMARY KEY (booking_id, payment_no)
);
COMMIT;
