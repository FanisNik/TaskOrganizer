# Task Organizer – Specification

## Overview
**Task Organizer** is an iOS app built with SwiftUI that lets users plan their tasks in a weekly calendar view. Tasks are saved on the device with SwiftData.

---

## Features

- **Task Management**
  - Add, edit and delete tasks
  - Mark tasks as done
  - Move a task to another day
  - Pick a colour for each task
  - Choose a one-time reminder or turn it off
- **Week View**
  - Previous / next week with arrows or a swipe
  - Weekly progress (done / total)
- **Validation**
  - A task needs a title
  - The end time must differ from the start time (an earlier end time means the next day)

---

## Data Model

| Entity   | Attributes |
|----------|------------|
| TaskItem | title: String, day: Date, startTime: Date, endTime: Date, location: String, notes: String, isDone: Bool, colorName: String, createdAt: Date, reminderID: UUID?, reminderMinutes: Int? |

---

## Limitations
- No recurring tasks
- No sync between devices
