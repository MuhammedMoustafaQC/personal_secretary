// Models sketch for upcoming task features (13/12/2025)
// Not final code; for reference when implementing.
/*
TaskModel additions:
- imageUrl: String?
- contactName: String?
- contactPhone: String?
- recurrenceGroupId: String?
- recurrenceEndDate: DateTime?
- completionDetails: TaskCompletionDetails?
- assignment: TaskAssignment?
- subTasks: List<SubTask>

TaskCompletionDetails:
- completedAt: DateTime
- imageUrl: String?
- contactName: String?
- contactPhone: String?
- notes: String?
- completedBy: String (userId)

TaskAssignment:
- assignedBy: String (phone/userId)
- assignedByName: String
- assignedTo: String (phone/userId)
- status: pending | accepted | rejected | completed | cancelled
- responseReason: String?
- assignedAt: DateTime
- respondedAt: DateTime?
- completedAt: DateTime?
- deletedByAssigner: bool

SubTask:
- id: String
- title: String
- isDone: bool
- createdAt: DateTime
- updatedAt: DateTime

Recurrence rules:
- Pre-generate to 3650 days max when no endDate.
- Edit/Delete prompt: apply to this only OR all future.
- Apply changes to future instances only.

Limits & rules:
- Assignment cap: 10 tasks (pending + accepted) per recipient.
- Reports: 5 reports from 5 distinct users => 7-day suspension.
- Assignee cannot edit core task fields; can add subTasks; can attach completion details on completion dialog.
- On un-complete after completion: clear completionDetails and notify assigner.
*/
