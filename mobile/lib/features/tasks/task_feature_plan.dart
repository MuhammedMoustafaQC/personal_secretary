// Task feature plan (13/12/2025)
// This file documents agreed behavior before implementation.
//
// Display & UX
// - Single list showing today + overdue tasks (no tabs). Overdue styled differently.
// - Inline stats for today only: completed-today, overdue, total-today.
// - Search by title/date/category.
//
// Completion flow
// - On complete: confirmation dialog with optional image, contact, notes attachments.
// - On un-complete after completion: remove completion details and (if assigned) notify assigner.
//
// Permissions
// - Assignee cannot edit core task fields; can add sub-tasks only.
// - Replace task linking with sub-tasks (checklist style).
//
// Recurrence
// - Pre-generate recurring instances up to 3650 days (10 years) if no end date.
// - On edit/delete of a recurring instance: prompt [this only] vs [all future]; apply to future only.
//
// Deletion
// - Hard delete after confirmation (no recycle bin).
//
// Settings additions
// - Default category, default priority, default reminder time.
// - Notification toggles: task reminders (local), daily summary, assigned tasks.
// - Local reminders: configurable lead time before due.
//
// Assignment
// - Assignee chosen from friends list with search by name/phone (no manual phone input).
// - Limit: max 10 tasks (pending + accepted) per assignee.
// - When assigner deletes assigned task → notify assignee.
// - Assignee completion/un-completion notifies assigner; un-completion clears completion details.
//
// Attachments
// - Completion dialog allows optional image, contact (store name+phone snapshot), notes.
//
// Spam/abuse
// - Reporting system: 5 reports from 5 distinct users ⇒ 7-day suspension (no sending tasks/requests; can finish current tasks).
//
// Pending design
// - Sub-task data model and UI (checklist) to replace task linking.
// - Local notification scheduling for reminders and daily summary.
