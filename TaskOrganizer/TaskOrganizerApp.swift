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
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: TaskItem.self)
    }
}
