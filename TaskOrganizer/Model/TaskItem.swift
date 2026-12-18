//
//  TaskItem.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import Foundation
import SwiftData

@Model
final class TaskItem {
    var title: String
    var day: Date
    var startTime: Date
    var endTime: Date
    var location: String
    var notes: String
    var isDone: Bool
    var colorName: String = TaskColor.blue.rawValue
    var createdAt: Date
    var reminderID: UUID?
    var reminderMinutes: Int?

    var reminder: TaskReminder? {
        TaskReminder(id: reminderID, title: title, start: startTime, minutes: reminderMinutes, isDone: isDone)
    }

    func setReminder(minutes: Int?) {
        if minutes != nil && reminderID == nil { reminderID = UUID() }
        reminderMinutes = minutes
    }

    init(title: String, day: Date, startTime: Date, endTime: Date, location: String = "", notes: String = "", color: TaskColor = .blue, isDone: Bool = false) {
        self.title = title
        self.day = day.startOfDay
        self.startTime = startTime
        self.endTime = endTime
        self.location = location
        self.notes = notes
        self.isDone = isDone
        self.colorName = color.rawValue
        self.createdAt = .now
    }

    var color: TaskColor {
        get { TaskColor(rawValue: colorName) ?? .blue }
        set { colorName = newValue.rawValue }
    }

    var timeRange: String {
        let start = startTime.formatted(date: .omitted, time: .shortened)
        let end = endTime.formatted(date: .omitted, time: .shortened)
        return "\(start) - \(end)"
    }

    static func isValid(title: String, start: Date, end: Date) -> Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && end > start
    }
}
