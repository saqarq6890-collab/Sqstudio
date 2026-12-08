# SQ Planner — Smart Planner design draft

Status: architecture draft for staged implementation.

## Product goal

Smart Planner turns a long-range plan or learning program into an editable, date-aware plan that feeds the existing SQ Planner workspace. It should accept plans created manually or received as files, then translate them into one shared set of goals, learning topics, learning resources, tasks, study sessions and calendar views.

It must not silently create hundreds of tasks from an uncertain extraction. The user reviews and approves a proposed plan before it changes the calendar or task list.

## User flow

1. Create a plan from scratch or import a PDF, image, Word document, Excel workbook or plain-text source.
2. Set the start date, intended horizon (monthly, multi-month, annual or custom), available days, daily/weekly time capacity, rest days and blocked dates.
3. Extract the document structure and preserve source references such as page, sheet, row, heading or image region where possible.
4. Ask AI to normalize the source into goals, milestones, learning topics, task candidates, time estimates, dependencies and source materials.
5. Validate dates, ordering, missing information, workload and dependencies. Mark ambiguous fields for user review instead of inventing values.
6. Show a preview with conflicts against existing tasks, calendar events and study sessions.
7. On approval, create or update the canonical records and link each created record back to its plan item. Re-importing the same source must not duplicate already-approved items.
8. Show the approved work in the calendar, Today view, task manager, learning paths and reports.

## Data model direction

Build on existing canonical records rather than maintaining duplicate copies:

- `tasks` remains the source of truth for actionable work.
- `learning_paths` and `learning_topics` remain the source of truth for learning structure.
- `learning_resources` holds materials attached to a path or topic.
- `study_plan_sessions` remains the dated learning-session record, but a later phase should connect each session to its actionable task so it appears consistently in Today and Tasks.
- `task_topic_links` links an actionable task to one topic and distinguishes `learning` from `review`. Review tasks never reverse initial topic completion.

Planned additive entities for the Smart Planner phase:

- `planning_plans`: owner, title, plan horizon/type, start/end dates, time zone, daily capacity, work/rest-day rules and lifecycle state.
- `planning_plan_sources`: original file metadata, private Storage path, MIME type, size, checksum and upload timestamp.
- `planning_import_jobs`: extraction/AI processing status, structured result, warnings, source references, failure details and approval state.
- `planning_plan_items`: hierarchical plan items (goal, milestone, learning topic, task, review or event), suggested dates/duration/dependencies, source references, and nullable references to the canonical task/topic/event created after approval.

Exact columns and constraints will be finalized after confirming the desired import and rescheduling behavior; do not create these tables prematurely.

## File and AI processing

- Store source files in a private Supabase Storage bucket with per-user policies and short-lived signed URLs.
- Validate file extension, MIME type and size on upload; do not trust the browser-supplied MIME type alone.
- Extract text/tables from PDFs, DOCX and XLSX with format-specific parsers. Scanned PDFs and images may require OCR and should be marked as lower-confidence when extraction is uncertain.
- Run AI calls only on the server side (for example, a Cloudflare Worker or Supabase Edge Function). Never put an AI provider secret in `app.js` or another browser asset.
- Keep a record of the parser/model version and show low-confidence fields for review.
- Keep the original source and extraction result so the user can inspect where a proposed task or study unit came from.
- Add per-import and per-user usage limits before enabling paid AI APIs.

## Scheduling rules

The scheduler should consider the user's selected start date, available weekdays, daily/weekly capacity, rest days, blocked dates, task duration, priority, dependencies and existing calendar load. It should flag over-capacity days rather than packing them invisibly.

Rescheduling must preserve completed tasks and historical records. Overdue or unfinished items should be proposed for movement, not silently rewritten. The user must be able to accept, edit or reject the proposed changes.

## Approval and consistency

- Preview first; no calendar/task mutation before explicit approval.
- Approval should be transactional or otherwise safely retryable.
- Each plan item that materializes into a task/topic/event stores a stable reference to that canonical record.
- A plan revision should show additions, removals, date changes and conflicts before being applied.
- Deleting or archiving a plan should not automatically delete completed tasks, notes or learning history.
- Importing resources should attach them to the relevant topic through `learning_resources`, rather than copying resource metadata into unrelated modules.

## Implementation stages

1. **Task/topic relationship foundation** — add the learning-vs-review link and synchronized completion semantics. (Database and UI groundwork committed on 2026-12-08; live browser verification remains pending.)
2. **Unified study sessions** — connect study-plan sessions to actionable tasks and make changes reflect in Calendar, Today and Tasks without duplicate task records.
3. **Plan container and source records** — add the plan, source, import-job and hierarchical item model with RLS and private storage.
4. **File intake and extraction** — upload, validate and extract PDF/image/DOCX/XLSX content with source references.
5. **AI structuring** — convert extracted content to a typed draft; surface ambiguity, confidence and missing details.
6. **Review and scheduler** — workload checks, date assignment, dependency ordering, conflict detection and a full preview.
7. **Approved materialization** — transactionally create/update canonical tasks, topics, resources and events; verify idempotency and rollback behavior.
8. **Adaptive planning** — propose rescheduling when a user falls behind or changes availability, without erasing history.

## Acceptance tests

- A completed learning task updates its linked topic; a review task does not.
- Every linked task appears in the normal task list and on its due date in Today/Calendar.
- Reopening a learning task recalculates the topic status; completed review history remains independent.
- Importing the same approved file twice does not create duplicates.
- A user can inspect and edit the draft before approval.
- Ambiguous source dates are never guessed silently.
- Over-capacity schedules are flagged.
- Another user cannot read or modify plan files, plan records or imports.
- A failed approval leaves no partial set of generated tasks.
