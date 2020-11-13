CREATE TABLE users (
    id bigserial PRIMARY KEY NOT NULL,
    email text UNIQUE NOT NULL,
    password text NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email_verification_code text NOT NULL,
    is_email_verified boolean NOT NULL
);

INSERT INTO users (email, PASSWORD, first_name, last_name, email_verification_code, is_email_verified)
    VALUES ('person24@example.com', 'hd', 'Bernard', 'DAUGUET', 'email_verification_code', TRUE), ('person12@example.com', 'ed', 'Monique', 'DAUGUET', 'email_verification_code', TRUE), ('person22@example.com', 'cd', 'Alice', 'DAUGUET', 'email_verification_code', TRUE), ('person11@example.com', 'lmd', 'Jean-Marc', 'DAUGUET', 'email_verification_code', TRUE), ('person20@example.com', 'ad', 'Julie', 'DAUGUET', 'email_verification_code', TRUE), ('person21@example.com', 'cv', 'Alice', 'ROBERT', 'email_verification_code', TRUE), ('person13@example.com', 'gv', 'Thomas', 'ROBERT', 'email_verification_code', TRUE), ('bénéperson25@example.com', 'bd', 'Sophie', 'DAUGUET', 'email_verification_code', TRUE), ('person9@example.com', 'jbd', 'Pierre-Yves', 'DAUGUET', 'email_verification_code', TRUE);

CREATE TABLE requests (
    id bigserial PRIMARY KEY NOT NULL,
    sender_id bigint NOT NULL,
    recipient_id bigint NOT NULL,
    created_at timestamptz NOT NULL,
    accepted_at timestamptz,
    denied_at timestamptz,
    FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
    FOREIGN KEY (recipient_id) REFERENCES users (id) ON DELETE CASCADE,
    UNIQUE (sender_id, recipient_id)
);

CREATE TABLE emails (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    email text NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

CREATE TABLE phone_numbers (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    phone_number text NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

CREATE TABLE addresses (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    street_address_1 text,
    street_address_2 text,
    postal_code text,
    city text,
    country text,
    label text,
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

-- This view is designed to simplify requests on table 'requests'.
-- For example when you want to request all contacts from a given user_id.
-- SELECT * FROM contacts_view WHERE user_id = ?
CREATE VIEW contacts_view AS
SELECT
    sender_id AS user_id,
    recipient_id AS contact_id
FROM
    requests
WHERE
    accepted_at IS NOT NULL
UNION
SELECT
    recipient_id AS user_id,
    sender_id AS contact_id
FROM
    requests
WHERE
    accepted_at IS NOT NULL;

