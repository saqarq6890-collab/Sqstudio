# SQ Planner — SQ Studio

A Persian-first responsive planner PWA. Static frontend with Supabase Auth and Postgres.

## Current MVP

- Email sign-in and sign-up
- Daily tasks with due dates, priorities, completion, and delete
- Learning paths, topics, resource links, progress tracking, editable file-based syllabus import (DOCX, XLSX/XLS, CSV/TSV, TXT, text PDFs, and image OCR), and workload-based study-session generation
- Goals, projects, habits, notes, calendar task deadlines, focus timer, and daily journal
- Theme, accent color, brightness, and JSON data export
- Installable PWA shell

## Deploy with Cloudflare Workers

This repository is configured for Cloudflare Workers Static Assets.

1. Open **Workers & Pages** in the Cloudflare dashboard and choose **Create application**.
2. Connect GitHub and select `saqarq6890-collab/Sqstudio`.
3. Use the Worker name `sq-planner` (it must match `name` in `wrangler.jsonc`).
4. Set the production branch to `main`.
5. Leave the build command empty and keep the deploy command as `npx wrangler deploy`.
6. Keep the repository root as the root directory, then save and deploy.

The `wrangler.jsonc` file serves the repository root as static assets. After Git integration is enabled, pushes to the production branch can trigger deployments automatically.

## Supabase

The frontend uses the Supabase project URL and a publishable key configured in `app.js`. A publishable key is intended for client-side use; never place a Supabase service-role or secret key in frontend code. Keep Row Level Security enabled and verify policies before storing real personal data.

## Not yet implemented

- Video upload UI
- Automated learning-news discovery and push notifications
- AI-generated study plans (the current schedule generator is deterministic and based on topic duration and daily study minutes)
- Offline write queue and conflict resolution
