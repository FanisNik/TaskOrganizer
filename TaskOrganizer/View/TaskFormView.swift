//
//  TaskFormView.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import SwiftUI
import SwiftData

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
    @State private var confirmDelete = false
    @FocusState private var titleFocused: Bool

    init(task: TaskItem? = nil, day: Date) {
        self.task = task
        let defaultStart = Self.suggestedStart(on: day.startOfDay)
        _title = State(initialValue: task?.title ?? "")
        _day = State(initialValue: task?.day ?? day.startOfDay)
        _start = State(initialValue: task?.startTime ?? defaultStart)
        _end = State(initialValue: task?.endTime ?? defaultStart.addingTimeInterval(3600))
        _location = State(initialValue: task?.location ?? "")
        _notes = State(initialValue: task?.notes ?? "")
        _color = State(initialValue: task?.color ?? .blue)
    }

    private var startDate: Date { day.combined(withTimeOf: start) }
    private var endDate: Date { day.combined(withTimeOf: end) }

    private var timesAreValid: Bool { endDate > startDate }

    private var canSave: Bool {
        TaskItem.isValid(title: title, start: startDate, end: endDate)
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
                        Text("The end time must be after the start time.")
                            .foregroundStyle(.red)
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
                let duration = max(day.combined(withTimeOf: end).timeIntervalSince(day.combined(withTimeOf: oldValue)), 15 * 60)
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
        } else {
            let newTask = TaskItem(title: cleanTitle, day: day, startTime: startDate, endTime: endDate,
                                   location: cleanLocation, notes: cleanNotes, color: color)
            context.insert(newTask)
        }
        dismiss()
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
