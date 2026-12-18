//
//  ReminderCenter.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import SwiftUI
import UserNotifications
import UIKit

final class NotificationDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                             willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}

@MainActor
final class ReminderCenter: ObservableObject {
    static let shared = ReminderCenter()
    @Published var schedulingFailed = false
    private let center = UNUserNotificationCenter.current()
    private var next: [TaskReminder]?
    private var updating = false

    func update(_ reminders: [TaskReminder]) {
        next = reminders
        guard !updating else { return }
        updating = true
        Task {
            defer { updating = false }
            while let snapshot = next {
                next = nil
                await reconcile(snapshot)
            }
        }
    }

    private func reconcile(_ snapshot: [TaskReminder]) async {
        let pending = await center.pendingNotificationRequests()
        let otherCount = pending.filter { !$0.identifier.hasPrefix(TaskReminder.prefix) }.count
        let upcoming = TaskReminder.upcoming(snapshot, now: .now, available: 64 - otherCount)
        let obsolete = TaskReminder.obsolete(pending.map(\.identifier), keeping: upcoming)
        if !obsolete.isEmpty { center.removePendingNotificationRequests(withIdentifiers: obsolete) }
        guard !upcoming.isEmpty, next == nil else { return }

        let settings = await center.notificationSettings()
        do {
            switch settings.authorizationStatus {
            case .notDetermined:
                guard try await center.requestAuthorization(options: [.alert, .sound]) else { return }
            case .authorized, .provisional, .ephemeral:
                break
            default:
                return
            }
        } catch {
            schedulingFailed = true
            return
        }

        for item in upcoming {
            guard next == nil else { return }
            guard item.fireDate > .now else { continue }
            let request = Self.request(for: item)
            if let old = pending.first(where: { $0.identifier == item.id }),
               old.content.title == request.content.title,
               old.content.body == request.content.body,
               (old.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() == item.fireDate {
                continue
            }
            do {
                try await center.add(request)
            } catch {
                center.removePendingNotificationRequests(withIdentifiers: [item.id])
                schedulingFailed = true
            }
        }
    }

    static func request(for item: TaskReminder) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = item.title
        content.body = item.minutes == 0 ? "Starts now" :
            "Starts at " + item.start.formatted(date: .omitted, time: .shortened)
        content.sound = .default

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let components = calendar.dateComponents(in: calendar.timeZone, from: item.fireDate)
        var date = DateComponents()
        date.calendar = calendar
        date.timeZone = calendar.timeZone
        date.year = components.year
        date.month = components.month
        date.day = components.day
        date.hour = components.hour
        date.minute = components.minute
        date.second = components.second
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: false)
        return UNNotificationRequest(identifier: item.id, content: content, trigger: trigger)
    }
}
