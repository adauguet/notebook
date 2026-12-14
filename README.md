# CoRépertoire

A shared address book where everyone keeps **their own** contact details up to date, and their contacts' address books follow automatically.

Each user only manages their own card: phone numbers, emails, postal addresses. Users connect through requests and invitations, forming a private network: only your contacts can see your details. When someone moves or changes number, everyone who has them as a contact gets the update, on the web, on Android, or right inside the iPhone's native Contacts app through CardDAV.

Built in 2020–2021 as a side project and run at corepertoire.com (now offline). The UI is in French.

## Architecture

```
            ┌──────────────┐   ┌──────────────┐   ┌──────────────┐
            │  Web app     │   │  iOS app     │   │ Android app  │
            │  Elm         │   │  SwiftUI     │   │ Compose      │
            └──────┬───────┘   └──────┬───────┘   └──────┬───────┘
                   │ JSON API         │                  │
                   ▼                  ▼                  ▼
            ┌──────────────────────────────────────────────────┐
            │  API server: Haskell (Scotty)                    │
            └──────────────┬──────────────────────┬────────────┘
                           │                      │
                      PostgreSQL               Redis (sessions,
                           │                   reset tokens)
                           │
            ┌──────────────┴───────────┐
            │  CardDAV server: Go      │ ◀── iOS / macOS Contacts
            └──────────────────────────┘
```

| Folder | What | Stack |
| --- | --- | --- |
| [`back/`](back) | API: accounts, email verification, password reset, cards, contact requests, invitations, address collection forms | **Haskell**: Scotty, postgresql-simple, hedis (Redis), katip, cryptonite (PBKDF2-SHA512), Postmark / SMTP |
| [`front/`](front) | Web app: profile, contacts, directory, requests, forms | **Elm**: elm-ui; client-side key derivation with [elm-pbkdf2](https://package.elm-lang.org/packages/adauguet/elm-pbkdf2/latest/) |
| [`carddav/`](carddav) | Hand-written CardDAV server (PROPFIND, REPORT `addressbook-multiget` and `sync-collection`, `current-user-principal`), so contacts sync into the phone's native address book | **Go**: go-vcard, PostgreSQL, Redis |
| [`ios/`](ios) | Native app: onboarding, contacts, invitations, CardDAV setup tutorial | **Swift**: SwiftUI, Combine, Contacts framework |
| [`android/`](android) | Native app | **Kotlin**: Jetpack Compose |

## History

This repository merges five repositories (`notebook-back`, `notebook-front`, `notebook-carddav`, `notebook-ios`, `notebook-android`) into one, keeping each one's full commit history under its folder. Personal data used as sample or seed data was replaced with fictitious values before publication.

## Running locally

Each folder has its own `Makefile`. The backend expects PostgreSQL and Redis, and a `conf.yaml`: see [`back/README.md`](back/README.md).
