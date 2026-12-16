-- Запускать в новой учебной БД. Расширение нужно для сравнения ID в GiST.
BEGIN;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE SCHEMA rental;

CREATE TABLE rental.city (
    city_id integer PRIMARY KEY,
    city_name text NOT NULL UNIQUE CHECK (btrim(city_name) <> '')
);

CREATE TABLE rental.property_type (
    type_id integer PRIMARY KEY,
    type_name text NOT NULL UNIQUE CHECK (btrim(type_name) <> '')
);

CREATE TABLE rental.owner (
    owner_id integer PRIMARY KEY,
    full_name text NOT NULL CHECK (btrim(full_name) <> ''),
    email text NOT NULL UNIQUE CHECK (btrim(email) <> '')
);

CREATE TABLE rental.tenant (
    tenant_id integer PRIMARY KEY,
    full_name text NOT NULL CHECK (btrim(full_name) <> ''),
    email text NOT NULL UNIQUE CHECK (btrim(email) <> '')
);

CREATE TABLE rental.property (
    property_id integer PRIMARY KEY,
    city_id integer NOT NULL REFERENCES rental.city,
    type_id integer NOT NULL REFERENCES rental.property_type,
    owner_id integer NOT NULL REFERENCES rental.owner,
    address_line text NOT NULL CHECK (btrim(address_line) <> ''),
    UNIQUE (city_id, address_line)
);

CREATE TABLE rental.booking (
    booking_id integer PRIMARY KEY,
    property_id integer NOT NULL REFERENCES rental.property,
    tenant_id integer NOT NULL REFERENCES rental.tenant,
    check_in date NOT NULL,
    check_out date NOT NULL,
    agreed_amount numeric(12,2) NOT NULL CHECK (agreed_amount > 0),
    CHECK (check_out > check_in),
    CONSTRAINT booking_no_overlap EXCLUDE USING gist (
        property_id WITH =,
        daterange(check_in, check_out, '[)') WITH &&
    )
);

CREATE TABLE rental.payment (
    booking_id integer NOT NULL REFERENCES rental.booking,
    payment_no integer NOT NULL CHECK (payment_no > 0),
    paid_on date NOT NULL,
    amount numeric(12,2) NOT NULL CHECK (amount > 0),
    PRIMARY KEY (booking_id, payment_no)
);
COMMIT;
