//
//  TaskFormView.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import SwiftUI
import SwiftData
import UserNotifications
import UIKit

struct TaskFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    private let task: TaskItem?

    @State private var title: String
    @State private var day: Date
    @State private var start: Date
    @State private var end: Date
    @State private var location: String
    @State private var notes: String
    @State private var color: TaskColor
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var notificationsDenied = false
    @State private var reminderMinutes: Int?
    @State private var confirmDelete = false
    @FocusState private var titleFocused: Bool

    init(task: TaskItem? = nil, day: Date) {
        self.task = task
        let defaultStart = Self.suggestedStart(on: day.startOfDay)
        _reminderMinutes = State(initialValue: task == nil ? 0 : task?.reminderMinutes)
        _title = State(initialValue: task?.title ?? "")
        _day = State(initialValue: task?.day ?? day.startOfDay)
        _start = State(initialValue: task?.startTime ?? defaultStart)
        _end = State(initialValue: task?.endTime ?? defaultStart.addingTimeInterval(3600))
        _location = State(initialValue: task?.location ?? "")
        _notes = State(initialValue: task?.notes ?? "")
        _color = State(initialValue: task?.color ?? .blue)
    }

    private var startDate: Date { day.combined(withTimeOf: start) }
    private var endDate: Date { resolvedEnd(after: startDate) }

    private var endsNextDay: Bool { !Calendar.current.isDate(endDate, inSameDayAs: startDate) }

    private var timesAreValid: Bool { day.combined(withTimeOf: end) != startDate }

    private var canSave: Bool {
        timesAreValid && TaskItem.isValid(title: title, start: startDate, end: endDate)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                        .focused($titleFocused)
                        .submitLabel(.next)
                    TextField("Location", text: $location)
                }

                Section {
                    DatePicker("Day", selection: $day, displayedComponents: .date)
                    DatePicker("Starts", selection: $start, displayedComponents: .hourAndMinute)
                    DatePicker("Ends", selection: $end, displayedComponents: .hourAndMinute)
                } footer: {
                    if !timesAreValid {
                        Text("The end time must be different from the start time.")
                            .foregroundStyle(.red)
                    } else if endsNextDay {
                        Text("Ends the next day.")
                    }
                }

                Section {
                    Picker("Reminder", selection: $reminderMinutes) {
                        Text("None").tag(nil as Int?)
                        Text("At start time").tag(Int?.some(0))
                        ForEach([5, 10, 15, 30, 60], id: \.self) { minutes in
                            Text(minutes == 60 ? "1 hour before" : "\(minutes) minutes before")
                                .tag(Optional(minutes))
                        }
                    }
                    if notificationsDenied && reminderMinutes != nil {
                        Button("Enable notifications in Settings") {
                            if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                                openURL(url)
                            }
                        }
                    }
                } footer: {
                    if let minutes = reminderMinutes {
                        if task?.isDone == true {
                            Text("Completed tasks won’t send reminders.")
                        } else if startDate.addingTimeInterval(-Double(minutes) * 60) <= .now {
                            Text("This reminder time has passed. No alert will be sent.")
                        } else if notificationsDenied {
                            Text("Notifications are off. Your reminder will be saved.")
                        }
                    }
                }

                Section("Color") {
                    HStack {
                        ForEach(TaskColor.allCases) { option in
                            Button {
                                color = option
                            } label: {
                                Circle()
                                    .fill(option.tint)
                                    .frame(width: 28, height: 28)
                                    .overlay {
                                        if option == color {
                                            Image(systemName: "checkmark")
                                                .font(.caption.bold())
                                                .foregroundStyle(.white)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                            .frame(maxWidth: .infinity)
                            .accessibilityLabel(option.rawValue.capitalized)
                            .accessibilityAddTraits(option == color ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                    .sensoryFeedback(.selection, trigger: color)
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                if task != nil {
                    Section {
                        Button("Delete Task", role: .destructive) {
                            confirmDelete = true
                        }
                    }
                }
            }
            .navigationTitle(task == nil ? "New Task" : "Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
            }
            .onChange(of: start) { oldValue, newValue in
                let oldStart = day.combined(withTimeOf: oldValue)
                let duration = max(resolvedEnd(after: oldStart).timeIntervalSince(oldStart), 15 * 60)
                end = newValue.addingTimeInterval(duration)
            }
            .confirmationDialog("Delete this task?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    if let task {
                        context.delete(task)
                    }
                    dismiss()
                }
            }
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                let settings = await UNUserNotificationCenter.current().notificationSettings()
                notificationsDenied = settings.authorizationStatus == .denied
            }
            .onAppear {
                if task == nil {
                    titleFocused = true
                }
            }
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        if let task {
            task.title = cleanTitle
            task.day = day.startOfDay
            task.startTime = startDate
            task.endTime = endDate
            task.location = cleanLocation
            task.notes = cleanNotes
            task.color = color
            task.setReminder(minutes: reminderMinutes)
        } else {
            let newTask = TaskItem(title: cleanTitle, day: day, startTime: startDate, endTime: endDate,
                                   location: cleanLocation, notes: cleanNotes, color: color)
            newTask.setReminder(minutes: reminderMinutes)
            context.insert(newTask)
        }
        dismiss()
    }

    private func resolvedEnd(after start: Date) -> Date {
        let sameDay = day.combined(withTimeOf: end)
        guard sameDay <= start else { return sameDay }
        return Calendar.current.date(byAdding: .day, value: 1, to: sameDay) ?? sameDay
    }

    private static func suggestedStart(on day: Date) -> Date {
        let calendar = Calendar.current
        var hour = 9
        if calendar.isDateInToday(day) {
            hour = min(calendar.component(.hour, from: .now) + 1, 22)
        }
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }
}

#Preview {
    TaskFormView(day: .now)
        .modelContainer(for: TaskItem.self, inMemory: true)
}
