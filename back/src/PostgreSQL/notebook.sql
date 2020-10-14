CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    email_verification_code TEXT NOT NULL,
    is_email_verified BOOLEAN NOT NULL
);