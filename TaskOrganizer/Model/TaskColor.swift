//
//  TaskColor.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import SwiftUI

enum TaskColor: String, CaseIterable, Identifiable {
    case blue, green, orange, pink, purple, teal

    var id: String { rawValue }

    var tint: Color {
        switch self {
        case .blue: .blue
        case .green: .green
        case .orange: .orange
        case .pink: .pink
        case .purple: .purple
        case .teal: .teal
        }
    }
}
