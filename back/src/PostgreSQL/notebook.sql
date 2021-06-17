CREATE TABLE users (
    id bigserial PRIMARY KEY NOT NULL,
    email text UNIQUE NOT NULL,
    password bytea NOT NULL,
    salt bytea NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email_verification_code text NOT NULL,
    is_email_verified boolean NOT NULL,
    created_at timestamptz NOT NULL DEFAULT NOW()
);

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
    street text,
    street_line_2 text,
    postal_code text,
    city text,
    country text,
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

CREATE TABLE invites (
    id bigserial PRIMARY KEY NOT NULL,
    sender_id bigint NOT NULL,
    email text NOT NULL,
    UNIQUE (sender_id, email)
);

-- This view is designed to simplify queries on table 'requests'.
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

-- diacritic insensitive search: https://stackoverflow.com/questions/11005036/does-postgresql-support-accent-insensitive-collations
CREATE EXTENSION unaccent;

CREATE OR REPLACE FUNCTION public.immutable_unaccent (regdictionary, text)
    RETURNS text
    LANGUAGE c
    IMMUTABLE STRICT
    AS '$libdir/unaccent',
    'unaccent_dict';

CREATE OR REPLACE FUNCTION public.f_unaccent (text)
    RETURNS text
    LANGUAGE sql
    IMMUTABLE STRICT
    AS $func$
    SELECT
        public.immutable_unaccent (regdictionary 'public.unaccent', $1)
$func$;

-- finding similar strings: https://stackoverflow.com/questions/11249635/finding-similar-strings-with-postgresql-quickly
CREATE EXTENSION pg_trgm;

SET pg_trgm.similarity_threshold = 0.8;

-- source https://stackoverflow.com/questions/31826028/optimization-of-search-on-concatenated-firstname-and-lastname-in-postgresql
CREATE INDEX users_unaccent_first_name_idx ON users (public.f_unaccent (first_name));

CREATE INDEX users_unaccent_last_name_idx ON users (public.f_unaccent (last_name));

CREATE INDEX users_unaccent_first_name_trgm_idx ON users USING gist (f_unaccent (first_name) gist_trgm_ops);

CREATE INDEX users_unaccent_last_name_trgm_idx ON users USING gist (f_unaccent (last_name) gist_trgm_ops);

-- changes done locally on the 2021/05/11
ALTER TABLE users RENAME first_name TO given_name;

ALTER TABLE users RENAME last_name TO family_name;

ALTER TABLE users
    ADD COLUMN prefix text,
    ADD COLUMN middle_name text,
    ADD COLUMN previous_family_name text,
    ADD COLUMN suffix text,
    ADD COLUMN nickname text;

ALTER TABLE users
    ADD COLUMN has_completed_onboarding BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE users
    ALTER COLUMN has_completed_onboarding DROP DEFAULT;

-- changes done locally on the 2021/05/25
CREATE TABLE cards (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    prefix text NOT NULL,
    given_name text NOT NULL,
    middle_name text NOT NULL,
    family_name text NOT NULL,
    previous_family_name text NOT NULL,
    suffix text NOT NULL,
    nickname text NOT NULL,
    note text NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

CREATE TABLE cards_emails (
    id bigserial PRIMARY KEY NOT NULL,
    card_id bigint NOT NULL,
    email text NOT NULL,
    FOREIGN KEY (card_id) REFERENCES cards (id) ON DELETE CASCADE
);

CREATE TABLE cards_phone_numbers (
    id bigserial PRIMARY KEY NOT NULL,
    card_id bigint NOT NULL,
    phone_number text NOT NULL,
    FOREIGN KEY (card_id) REFERENCES cards (id) ON DELETE CASCADE
);

CREATE TABLE cards_addresses (
    id bigserial PRIMARY KEY NOT NULL,
    card_id bigint NOT NULL,
    street text,
    street_line_2 text,
    postal_code text,
    city text,
    country text,
    FOREIGN KEY (card_id) REFERENCES cards (id) ON DELETE CASCADE
);

--

ALTER TABLE users
    ADD COLUMN note TEXT;

ALTER TABLE users
    DROP COLUMN nickname;

ALTER TABLE cards
    ADD COLUMN image_url TEXT;

CREATE TABLE forms (
    id bigserial PRIMARY KEY NOT NULL,
    user_id bigint NOT NULL,
    uuid TEXT NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

CREATE TABLE form_answers (
    id bigserial PRIMARY KEY NOT NULL,
    form_id bigint NOT NULL,
    name TEXT NOT NULL,
    street TEXT,
    street_line_2 TEXT,
    postal_code TEXT,
    city TEXT,
    country TEXT,
    FOREIGN KEY (form_id) REFERENCES forms (id) ON DELETE CASCADE
);

ALTER TABLE forms ADD COLUMN created_at timestamptz NOT NULL DEFAULT NOW();

ALTER TABLE form_answers ADD COLUMN created_at timestamptz NOT NULL DEFAULT NOW();

-- 16/06/2021 not yet in production

ALTER TABLE form_answers DROP COLUMN name;

ALTER TABLE form_answers ADD COLUMN first_name TEXT NOT NULL;

ALTER TABLE form_answers ADD COLUMN last_name TEXT NOT NULL;

ALTER TABLE form_answers RENAME COLUMN first_name to first_name1;

ALTER TABLE form_answers ADD COLUMN first_name2 TEXT;