# Architecture

SwiftUI views on top of a SwiftData model. There is no separate view model: views read data with `@Query` and change it through the model context.

## Components

- **Model**
  - `TaskItem` (`@Model`): title, day, start and end time, location, notes, done state.
- **Views**
  - `Home`: header with the week strip, and one section per day with its tasks.
  - `TaskRow`: a task card with a done checkbox, tap to edit, context menu.
  - `TaskFormView`: one form for creating and editing a task, with validation.
  - `ProfileButton`: profile photo picked with `PhotosPicker`.
- **Support**
  - `Date+Extensions`: week calculation, cached date formatters, combining a day with a time.
  - `ProfileImageStore`: saves the profile photo in the app's Documents folder.

## Data Flow

1. `Home` queries all tasks sorted by start time and groups them by day.
2. Adding, editing, completing or deleting a task changes the `TaskItem` in the model context.
3. SwiftData saves the change and `@Query` refreshes the views.

## Local notifications

Home observes reminder values from the task query and refreshes them on activation. ReminderCenter serializes updates to the pending notification queue. Each reminder has a stable UUID, so an edit replaces the corresponding request. TaskReminder filters completed or overdue items. NotificationDelegate enables banners and sounds while the app is open.
