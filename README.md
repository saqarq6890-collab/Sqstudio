# SQ Planner — SQ Studio

Persian-first responsive planner PWA. Static deployment; Supabase Auth + Postgres.

## Current MVP
- Email sign-in / sign-up
- Daily tasks with due dates, priorities, completion and delete
- Learning paths, topics, resource links, progress tracking and workload-based study-session generation
- Goals, projects, habits, notes, calendar task deadlines, focus timer, daily journal
- Theme, accent color, brightness and JSON data export
- Installable PWA shell

## Setup
Import repository into Vercel as a static site: Framework preset Other, build command empty, output directory `.`.
Supabase project is configured in `app.js` using a publishable key only.

## Not yet implemented
- File/video uploads (storage bucket and attachment tables exist but upload UI is not connected)
- Automated learning-news discovery and push notifications
- True AI-generated study plans; current schedule generator is deterministic based on topic duration and daily minutes
- Offline write queue and conflict resolution

Never put a Supabase service-role/secret key in frontend code.
