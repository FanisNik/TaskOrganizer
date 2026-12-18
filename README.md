# TaskOrganizer

A **weekly planner** for iPhone built with **SwiftUI** and **SwiftData**.  
Plan tasks day by day, mark them as done and follow your progress through the week.  
Everything is saved on the device.

---

##  Features

-  Weekly view: change week with the arrows or a swipe, "Today" to jump back
-  Add, edit and delete tasks with title, day, start and end time, location and notes
-  Local reminders at the start of a task or 5, 10, 15, 30 or 60 minutes before it
-  Mark tasks as done and follow the week's progress with a progress ring
-  Colour for each task, day timeline and dots on the days that have tasks
-  Dark mode support
-  Tasks are saved on the device with SwiftData
-  Validation: a title is required, and a task can run past midnight
-  Profile picture picker (saved between launches)
-  Smooth SwiftUI animations, haptics and VoiceOver labels

---

##  Demo

<p align="center">
  <img src="docs/demo.gif" width="560" alt="Task Organizer demo: weekly view, adding a task with a colour and checking tasks off">
</p>

---

##  Built With

- [Swift](https://developer.apple.com/swift/)  
- [SwiftUI](https://developer.apple.com/xcode/swiftui/)  
- [SwiftData](https://developer.apple.com/documentation/swiftdata)  
- [PhotosUI](https://developer.apple.com/documentation/photosui)

  
---

## Documentation

- [Specification](docs/specifications.md)  
- [Architecture](docs/architecture.md)  
- [Usage Guide](docs/usage.md)  
---

## Getting Started

### Prerequisites
- macOS with **Xcode 16+**
- iOS 18.5+

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/FanisNik/TaskOrganizer.git
   ```
2. Open `TaskOrganizer.xcodeproj` in Xcode.
3. Choose your team under Signing & Capabilities, then build and run (⌘R). Tests: ⌘U.
