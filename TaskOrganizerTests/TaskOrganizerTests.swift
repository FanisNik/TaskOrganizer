//
//  TaskOrganizerTests.swift
//  TaskOrganizerTests
//
//  Created by Theofanis Nikolaou on 3/8/25.
//

import Foundation
import Testing
@testable import TaskOrganizer

struct DateTests {

    @Test func weekHasSevenConsecutiveDays() {
        let week = Date.week()
        #expect(week.count == 7)
        for (day, next) in zip(week, week.dropFirst()) {
            #expect(Calendar.current.dateComponents([.day], from: day.date, to: next.date).day == 1)
        }
    }

    @Test func currentWeekContainsToday() {
        #expect(Date.week().contains { $0.date.isSame(.now) })
    }

    @Test func offsetMovesByOneWeek() {
        let thisWeek = Date.week()[0].date
        let nextWeek = Date.week(offset: 1)[0].date
        #expect(Calendar.current.dateComponents([.day], from: thisWeek, to: nextWeek).day == 7)
    }

    @Test func yearIsTheCalendarYear() throws {
        let date = try #require(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2025, month: 12, day: 29)))
        #expect(date.string("yyyy") == "2025")
    }

    @Test func combinesDayWithTime() throws {
        let calendar = Calendar.current
        let day = try #require(calendar.date(from: DateComponents(year: 2026, month: 3, day: 10)))
        let time = try #require(calendar.date(from: DateComponents(year: 2000, month: 1, day: 1, hour: 14, minute: 30)))
        let result = day.combined(withTimeOf: time)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: result)
        #expect(parts.year == 2026 && parts.month == 3 && parts.day == 10)
        #expect(parts.hour == 14 && parts.minute == 30)
    }
}

struct TaskValidationTests {

    @Test func needsATitle() {
        let start = Date.now
        #expect(!TaskItem.isValid(title: "   ", start: start, end: start.addingTimeInterval(3600)))
        #expect(TaskItem.isValid(title: "Gym", start: start, end: start.addingTimeInterval(3600)))
    }

    @Test func endMustBeAfterStart() {
        let start = Date.now
        #expect(!TaskItem.isValid(title: "Gym", start: start, end: start))
        #expect(!TaskItem.isValid(title: "Gym", start: start, end: start.addingTimeInterval(-60)))
    }

    @Test func dayIsStoredAsStartOfDay() {
        let task = TaskItem(title: "Gym", day: .now, startTime: .now, endTime: .now.addingTimeInterval(3600))
        #expect(task.day == Calendar.current.startOfDay(for: .now))
    }

    @Test func unknownColorFallsBackToBlue() {
        let task = TaskItem(title: "Gym", day: .now, startTime: .now, endTime: .now.addingTimeInterval(3600), color: .green)
        #expect(task.color == .green)
        task.colorName = "gold"
        #expect(task.color == .blue)
    }
}
