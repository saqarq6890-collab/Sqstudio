# SQ Planner — SQ Studio

Responsive Persian-first planner PWA using Supabase Auth and Postgres.

## Setup
1. Import this repository into Vercel as a static site. No build command; output directory `.`.
2. Supabase project `sq-planner` is provisioned with the required schema and private storage bucket.

## Included in this MVP
Tasks, learning paths/topics, workload-based suggested study sessions, goals, projects, habits, notes, focus timer, daily journal, settings and JSON export.

## Important limits
- Study sessions are estimated from topic duration and daily capacity; this is not an AI model.
- Private Storage exists, but an upload interface is not yet included.
- Learning-news monitoring and push notifications are not activated.
- The service worker caches the app shell only; offline edits and conflict-safe syncing are not implemented.
- Only a Supabase publishable key is used in the browser. Never add a service-role key here.
