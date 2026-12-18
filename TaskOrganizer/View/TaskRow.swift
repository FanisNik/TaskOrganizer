//
//  TaskRow.swift
//  TaskOrganizer
//
//  Created by Theofanis Nikolaou on 18/12/26.
//

import SwiftUI
import SwiftData

struct TaskRow: View {
    @Environment(\.modelContext) private var context
    @Bindable var task: TaskItem
    var onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                withAnimation(.snappy(duration: 0.2)) {
                    task.isDone.toggle()
                }
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isDone ? task.color.tint : Color.gray)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.selection, trigger: task.isDone)
            .accessibilityLabel(task.isDone ? "Mark as not done" : "Mark as done")

            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.system(size: 15, weight: .semibold))
                    .strikethrough(task.isDone)
                    .foregroundStyle(task.isDone ? .secondary : .primary)

                HStack(spacing: 8) {
                    Label(task.timeRange, systemImage: "clock")
                    Spacer(minLength: 0)
                    if !task.location.isEmpty {
                        Label(task.location, systemImage: "mappin.and.ellipse")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            .lineLimit(1)
        }
        .padding(.vertical, 14)
        .padding(.leading, 18)
        .padding(.trailing, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
        }
        .overlay(alignment: .leading) {
            UnevenRoundedRectangle(topLeadingRadius: 15, bottomLeadingRadius: 15, style: .continuous)
                .fill(task.color.tint.opacity(task.isDone ? 0.4 : 1))
                .frame(width: 5)
        }
        .opacity(task.isDone ? 0.75 : 1)
        .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .onTapGesture(perform: onEdit)
        .accessibilityAction(named: "Edit", onEdit)
        .contextMenu {
            Button("Edit", systemImage: "pencil", action: onEdit)
            Button(task.isDone ? "Mark as Not Done" : "Mark as Done",
                   systemImage: task.isDone ? "circle" : "checkmark.circle") {
                task.isDone.toggle()
            }
            Button("Delete", systemImage: "trash", role: .destructive) {
                withAnimation(.snappy) {
                    context.delete(task)
                }
            }
        }
    }
}

struct TimelineMarker: View {
    var color: Color
    var isDone: Bool
    var showsLine: Bool

    var body: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(isDone ? color.opacity(0.4) : color)
                .frame(width: 10, height: 10)
                .padding(.top, 18)

            if showsLine {
                Rectangle()
                    .fill(Color.gray.opacity(0.25))
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
                    .padding(.top, 4)
                    .padding(.bottom, -19)
            }
        }
        .frame(width: 12)
        .accessibilityHidden(true)
    }
}

struct EmptyDayRow: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "sun.max")
            Text("Nothing planned")
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(Color.gray.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        }
    }
}
