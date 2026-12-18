//
//  DemoData.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

#if DEBUG
import Foundation
import SwiftData

enum DemoData {
    private struct Entry {
        var day: Int
        var title: String
        var start: (Int, Int)
        var end: (Int, Int)
        var location: String = ""
        var notes: String = ""
        var color: TaskColor
    }

    private static let entries: [Entry] = [
        Entry(day: 0, title: "Morning run", start: (7, 30), end: (8, 15), location: "Retiro Park", color: .green),
        Entry(day: 0, title: "Software Architecture lecture", start: (10, 0), end: (12, 0), location: "UPM Campus", color: .blue),
        Entry(day: 0, title: "Team project meeting", start: (16, 0), end: (17, 0), location: "Library", notes: "Bring the interview notes", color: .purple),

        Entry(day: 1, title: "Spanish class", start: (9, 0), end: (10, 30), location: "Language school", color: .orange),
        Entry(day: 1, title: "Gym", start: (18, 0), end: (19, 15), location: "Gym", color: .green),

        Entry(day: 2, title: "iOS side project", start: (10, 0), end: (13, 0), location: "Home", notes: "Finish the settings screen", color: .teal),
        Entry(day: 2, title: "Lunch with Alex", start: (14, 0), end: (15, 0), location: "Malasaña", color: .pink),
        Entry(day: 2, title: "Databases lab", start: (16, 30), end: (18, 30), location: "UPM Campus", color: .blue),

        Entry(day: 3, title: "Internship interview", start: (11, 0), end: (12, 0), location: "Online", notes: "Review the system design answers", color: .purple),
        Entry(day: 3, title: "Grocery shopping", start: (19, 0), end: (19, 45), location: "Supermarket", color: .orange),

        Entry(day: 4, title: "Thesis meeting", start: (10, 0), end: (11, 0), location: "UPM Campus", color: .blue),
        Entry(day: 4, title: "Gym", start: (13, 0), end: (14, 0), location: "Gym", color: .green),
        Entry(day: 4, title: "Movie night", start: (21, 0), end: (23, 0), location: "Cine Callao", color: .pink),

        Entry(day: 5, title: "Brunch", start: (11, 30), end: (13, 0), location: "La Latina", color: .pink),
        Entry(day: 5, title: "Weekly review", start: (18, 0), end: (18, 30), notes: "Plan next week", color: .teal),

        Entry(day: 6, title: "Call family", start: (12, 0), end: (12, 45), color: .orange),
    ]

    static func load(into context: ModelContext) {
        clear(context)

        let calendar = Calendar.current
        let week = Date.week()
        let now = Date.now

        for entry in entries where entry.day < week.count {
            let day = week[entry.day].date
            guard let start = calendar.date(bySettingHour: entry.start.0, minute: entry.start.1, second: 0, of: day),
                  let end = calendar.date(bySettingHour: entry.end.0, minute: entry.end.1, second: 0, of: day) else {
                continue
            }
            let task = TaskItem(title: entry.title, day: day, startTime: start, endTime: end,
                                location: entry.location, notes: entry.notes, color: entry.color,
                                isDone: end < now)
            context.insert(task)
        }
    }

    static func clear(_ context: ModelContext) {
        let tasks = (try? context.fetch(FetchDescriptor<TaskItem>())) ?? []
        for task in tasks {
            context.delete(task)
        }
    }
}
#endif
