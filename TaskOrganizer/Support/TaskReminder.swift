//
//  TaskReminder.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import Foundation

struct TaskReminder: Equatable {
    static let prefix = "task-reminder."
    let id: String
    let title: String
    let start: Date
    let minutes: Int

    var fireDate: Date { start.addingTimeInterval(-Double(minutes) * 60) }

    init?(id: UUID?, title: String, start: Date, minutes: Int?, isDone: Bool) {
        guard !isDone, let id, let minutes, minutes >= 0 else { return nil }
        self.id = Self.prefix + id.uuidString
        self.title = title
        self.start = start
        self.minutes = minutes
    }

    static func upcoming(_ items: [Self], now: Date, available: Int) -> [Self] {
        let sorted = items.filter { $0.fireDate > now }.sorted {
            if $0.fireDate == $1.fireDate { return $0.id < $1.id }
            return $0.fireDate < $1.fireDate
        }
        return Array(sorted.prefix(max(0, available)))
    }

    static func obsolete(_ pending: [String], keeping items: [Self]) -> [String] {
        let keep = Set(items.map(\.id))
        return pending.filter { $0.hasPrefix(prefix) && !keep.contains($0) }
    }
}
