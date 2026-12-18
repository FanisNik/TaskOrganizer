//
//  Date+Extensions.swift
//  TaskOrganizer
//  Created by Theofanis Nikolaou on 3/8/25.
//

import Foundation

extension Date {
    struct Day: Identifiable, Hashable {
        var date: Date
        var id: Date { date }
    }

    static func week(offset: Int = 0, from reference: Date = .now, calendar: Calendar = .current) -> [Day] {
        guard let start = calendar.dateInterval(of: .weekOfYear, for: reference)?.start,
              let weekStart = calendar.date(byAdding: .weekOfYear, value: offset, to: start) else {
            return []
        }

        return (0..<7).compactMap { index in
            calendar.date(byAdding: .day, value: index, to: weekStart)
                .map { Day(date: calendar.startOfDay(for: $0)) }
        }
    }

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func string(_ format: String) -> String {
        DateFormatter.cached(format).string(from: self)
    }

    func isSame(_ date: Date?) -> Bool {
        guard let date else { return false }
        return Calendar.current.isDate(self, inSameDayAs: date)
    }

    func combined(withTimeOf time: Date, calendar: Calendar = .current) -> Date {
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        return calendar.date(bySettingHour: parts.hour ?? 0, minute: parts.minute ?? 0, second: 0, of: self) ?? self
    }
}

extension DateFormatter {
    private static var cache: [String: DateFormatter] = [:]

    static func cached(_ format: String) -> DateFormatter {
        if let formatter = cache[format] {
            return formatter
        }
        let formatter = DateFormatter()
        formatter.dateFormat = format
        cache[format] = formatter
        return formatter
    }
}
