# ShineArt User App

## Overview

Flutter mobile application for ShineArt users. Includes an order management workflow where:

1. **Customer** places an order
2. **Supervisor** accepts/rejects and edits orders
3. **Manager** accepts/rejects and edits orders (after supervisor)

## Tech Stack

- Flutter (Dart) — `lib/`
- Firebase (Auth, Messaging, Crashlytics)
- Backend API (see `backend_tasks.md`)

## Key Directories

- `lib/features/` — feature modules (orders, auth, etc.)
- `lib/data/` — data layer (repositories, models, services)
- `lib/provider/` — state management
- `lib/theme/`, `lib/utill/` — theming & utilities

## Status

- Bootstrap date: 2026-08-12
- Tracking: GSD (`.planning/`)
