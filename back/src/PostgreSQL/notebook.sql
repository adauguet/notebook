CREATE TABLE auths (
    id bigserial PRIMARY KEY NOT NULL,
    email text UNIQUE NOT NULL,
    password text NOT NULL,
    email_verification_code text NOT NULL,
    is_email_verified boolean NOT NULL
);

CREATE TABLE users (
    id bigserial PRIMARY KEY NOT NULL,
    auth_id bigint NOT NULL UNIQUE,
    first_name text NOT NULL,
    last_name text NOT NULL
);

CREATE TABLE addresses (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    street_address_1 text,
    street_address_2 text,
    postal_code text,
    city text,
    country text,
    label text
);

CREATE TABLE email_addresses (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    email_address text,
    label text
);

CREATE TABLE phone_number (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    phone_number text,
    label text
);

