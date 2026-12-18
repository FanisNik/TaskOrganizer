//
//  TaskOrganizerApp.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 3/8/25.
//

import SwiftUI
import SwiftData

@main
struct TaskOrganizerApp: App {
    @UIApplicationDelegateAdaptor(NotificationDelegate.self) private var notifications

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: TaskItem.self)
    }
}
