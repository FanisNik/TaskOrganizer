//
//  ReminderTests.swift
//  TaskOrganizerTests
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import Foundation
import Testing
import UserNotifications
@testable import TaskOrganizer

struct ReminderTests {
    private let start = Date(timeIntervalSince1970: 2_000_000_040)
    private let id = UUID()

    @Test func reminderLifecycle() throws {
        let task = TaskItem(title: "Movie", day: start, startTime: start, endTime: start.addingTimeInterval(3600))
        #expect(task.reminder == nil)
        task.setReminder(minutes: 15)
        let first = try #require(task.reminder)
        #expect(first.fireDate == start.addingTimeInterval(-900))
        task.startTime = start.addingTimeInterval(1800)
        task.title = "Movie night"
        let edit = try #require(task.reminder)
        #expect(edit.id == first.id)
        #expect(edit.title == "Movie night")
        #expect(edit.fireDate == start.addingTimeInterval(900))
        task.isDone = true
        #expect(task.reminder == nil)
        task.isDone = false
        #expect(task.reminder == edit)
        task.setReminder(minutes: nil)
        #expect(task.reminder == nil)
    }

    @Test func cancellationLeavesUnrelatedRequestsAlone() throws {
        let item = try #require(TaskReminder(id: id, title: "Test", start: start, minutes: 0, isDone: false))
        let pending = [item.id, "other"]
        #expect(TaskReminder.obsolete(pending, keeping: [item]).isEmpty)
        #expect(TaskReminder.obsolete(pending, keeping: []) == [item.id])
    }

    @Test func futureAlertsUseEarliestAvailableSlots() throws {
        let items = [60, 120, 0, 15, 5].compactMap {
            TaskReminder(id: UUID(), title: "Test", start: start, minutes: $0, isDone: false)
        }
        let now = start.addingTimeInterval(-3600)
        #expect(TaskReminder.upcoming(items, now: now, available: 2).map(\.minutes) == [15, 5])
        #expect(TaskReminder.upcoming(items, now: now, available: 0).isEmpty)
    }

    @MainActor @Test func calendarRequestIsOneShot() throws {
        let item = try #require(TaskReminder(id: id, title: "Test", start: start, minutes: 10, isDone: false))
        let request = ReminderCenter.request(for: item)
        let trigger = try #require(request.trigger as? UNCalendarNotificationTrigger)
        #expect(trigger.repeats == false)
        #expect(trigger.dateComponents.date == item.fireDate)
        #expect(request.content.title == item.title)
        #expect(request.content.sound != nil)
    }
}
