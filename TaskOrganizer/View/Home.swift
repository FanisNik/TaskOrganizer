//
//  Home.swift
//  TaskOrganizer
//  Created by Theofanis Nikolaou on 3/8/25.
//

import SwiftUI
import SwiftData
import PhotosUI

struct Home: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TaskItem.startTime) private var tasks: [TaskItem]

    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var reminders = ReminderCenter.shared

    @State private var weekOffset = 0
    @State private var selectedDate: Date?
    @State private var editor: Editor?
    @Namespace private var namespace

    private var week: [Date.Day] {
        Date.week(offset: weekOffset)
    }

    private var tasksByDay: [Date: [TaskItem]] {
        Dictionary(grouping: tasks, by: \.day)
    }

    var body: some View {
        VStack(spacing: 0) {
            HeaderView()
                .environment(\.colorScheme, .dark)

            GeometryReader { geo in
                let size = geo.size
                ScrollView(.vertical) {
                    LazyVStack(spacing: 15, pinnedViews: [.sectionHeaders]) {
                        ForEach(week) { day in
                            DaySection(day: day, size: size)
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.all, 20, for: .scrollContent)
                .contentMargins(.vertical, 20, for: .scrollIndicators)
                .scrollPosition(id: $selectedDate, anchor: .top)
            }
            .background(Color(.systemGroupedBackground))
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 30, style: .continuous))
            .ignoresSafeArea(.all, edges: .bottom)
        }
        .background(.mainBackground)
        .onChange(of: tasks.compactMap(\.reminder), initial: true) { _, snapshot in
            reminders.update(snapshot)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { reminders.update(tasks.compactMap(\.reminder)) }
        }
        .alert("Couldn’t schedule a reminder", isPresented: $reminders.schedulingFailed) {
            Button("Retry") { reminders.update(tasks.compactMap(\.reminder)) }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your tasks are saved. Check notification settings and try again.")
        }
        .sheet(item: $editor) { editor in
            switch editor {
            case .new(let date):
                TaskFormView(day: date)
            case .edit(let task):
                TaskFormView(task: task, day: task.day)
            }
        }
        .onAppear {
            if selectedDate == nil {
                selectedDate = Date.now.startOfDay
            }
        }
    }

    // MARK: - Header

    @ViewBuilder
    func HeaderView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                ProgressRing(progress: weekProgress)
                    .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(weekTitle)
                        .font(.title.bold())
                        .contentTransition(.numericText())
                    Text(progressText)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                #if DEBUG
                .contextMenu {
                    Button("Load Demo Week", systemImage: "wand.and.stars") {
                        withAnimation(.snappy) {
                            goToToday()
                            DemoData.load(into: context)
                        }
                    }
                    Button("Clear All Tasks", systemImage: "trash", role: .destructive) {
                        withAnimation(.snappy) {
                            DemoData.clear(context)
                        }
                    }
                }
                #endif

                Spacer(minLength: 0)

                if weekOffset != 0 {
                    Button("Today", action: goToToday)
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.15), in: .capsule)
                        .transition(.opacity.combined(with: .scale))
                }

                ProfileButton()
            }

            HStack(spacing: 0) {
                Button {
                    changeWeek(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 28, height: 44)
                }
                .accessibilityLabel("Previous week")

                ForEach(week) { day in
                    let date = day.date
                    let isSelected = date.isSame(selectedDate)

                    VStack(spacing: 6) {
                        Text(date.string("EEE"))
                            .font(.caption)

                        Text(date.string("dd"))
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundStyle(isSelected ? .black : .white)
                            .frame(width: 38, height: 38)
                            .background {
                                if isSelected {
                                    Circle()
                                        .fill(.white)
                                        .matchedGeometryEffect(id: "ACTIVEDATE", in: namespace)
                                } else if date.isSame(.now) {
                                    Circle()
                                        .stroke(.white.opacity(0.6), lineWidth: 1)
                                }
                            }

                        HStack(spacing: 3) {
                            ForEach((tasksByDay[date] ?? []).prefix(3)) { task in
                                Circle()
                                    .fill(task.color.tint)
                                    .frame(width: 5, height: 5)
                            }
                        }
                        .frame(height: 5)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.snappy(duration: 0.2, extraBounce: 0)) {
                            selectedDate = date
                        }
                    }
                }

                Button {
                    changeWeek(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .frame(width: 28, height: 44)
                }
                .accessibilityLabel("Next week")
            }
            .foregroundStyle(.white)
            .animation(.snappy(duration: 0.25, extraBounce: 0), value: selectedDate)
            .frame(height: 90)
            .padding(.vertical, 5)
            .offset(y: 5)
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        if value.translation.width < -50 {
                            changeWeek(by: 1)
                        } else if value.translation.width > 50 {
                            changeWeek(by: -1)
                        }
                    }
            )

            HStack {
                Text(selectedDate?.string("MMMM") ?? "")
                Spacer()
                Text(selectedDate?.string("yyyy") ?? "")
            }
            .font(.caption2)
        }
        .padding([.horizontal, .top], 15)
        .padding(.bottom, 10)
    }

    // MARK: - Day

    @ViewBuilder
    func DaySection(day: Date.Day, size: CGSize) -> some View {
        let date = day.date
        let isLast = week.last?.id == day.id
        let dayTasks = tasksByDay[date] ?? []

        Section {
            HStack(alignment: .top, spacing: 0) {
                VStack(spacing: 4) {
                    Text(date.string("EEE"))
                        .font(.caption)
                    Text(date.string("dd"))
                        .font(.largeTitle.bold())
                }
                .foregroundStyle(date.isSame(.now) ? Color.accentColor : Color.primary)
                .frame(width: 55)
                .padding(.top, 10)

                VStack(alignment: .leading, spacing: 15) {
                    if dayTasks.isEmpty {
                        EmptyDayRow()
                            .transition(.opacity)
                    } else {
                        ForEach(Array(dayTasks.enumerated()), id: \.element.id) { index, task in
                            HStack(alignment: .top, spacing: 10) {
                                TimelineMarker(color: task.color.tint, isDone: task.isDone, showsLine: index < dayTasks.count - 1)
                                TaskRow(task: task) {
                                    editor = .edit(task)
                                }
                            }
                            .transition(.asymmetric(insertion: .scale(scale: 0.95).combined(with: .opacity), removal: .opacity))
                        }
                    }

                    Button {
                        editor = .new(date)
                    } label: {
                        Label("Add Task", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.medium))
                    }
                }
                .padding(.leading, 15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(.snappy(duration: 0.3), value: dayTasks.map(\.id))
            }
            .padding(.vertical, 10)
            .frame(minHeight: isLast ? size.height - 110 : nil, alignment: .top)
        } header: {
            Color.clear.frame(height: 0)
        }
    }

    // MARK: - Week

    private var weekTitle: String {
        switch weekOffset {
        case 0: return "This Week"
        case -1: return "Last Week"
        case 1: return "Next Week"
        default: return "Week of " + (week.first?.date.string("d MMM") ?? "")
        }
    }

    private var weekTasks: [TaskItem] {
        guard let first = week.first?.date, let last = week.last?.date else { return [] }
        return tasks.filter { $0.day >= first && $0.day <= last }
    }

    private var weekProgress: Double {
        let weekTasks = self.weekTasks
        guard !weekTasks.isEmpty else { return 0 }
        return Double(weekTasks.filter(\.isDone).count) / Double(weekTasks.count)
    }

    private var progressText: String {
        let weekTasks = self.weekTasks
        if weekTasks.isEmpty {
            return "Nothing planned yet"
        }
        let done = weekTasks.filter(\.isDone).count
        return "\(done) of \(weekTasks.count) done"
    }

    private func changeWeek(by value: Int) {
        withAnimation(.snappy(duration: 0.25, extraBounce: 0)) {
            weekOffset += value
            selectedDate = weekOffset == 0 ? Date.now.startOfDay : week.first?.date
        }
    }

    private func goToToday() {
        withAnimation(.snappy(duration: 0.25, extraBounce: 0)) {
            weekOffset = 0
            selectedDate = Date.now.startOfDay
        }
    }
}

// MARK: - Editor

private enum Editor: Identifiable {
    case new(Date)
    case edit(TaskItem)

    var id: String {
        switch self {
        case .new(let date): return "new-\(date.timeIntervalSince1970)"
        case .edit(let task): return "edit-\(task.persistentModelID)"
        }
    }
}

// MARK: - Progress

struct ProgressRing: View {
    var progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.2), lineWidth: 4)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if progress >= 1 {
                Image(systemName: "checkmark")
                    .font(.caption.bold())
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.5, bounce: 0.2), value: progress)
        .accessibilityElement()
        .accessibilityLabel("Week progress")
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}

// MARK: - Profile

struct ProfileButton: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var image: UIImage? = ProfileImageStore.load()

    var body: some View {
        PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            .frame(width: 35, height: 35)
            .clipShape(Circle())
            .overlay(Circle().stroke(.white, lineWidth: 1))
        }
        .accessibilityLabel("Profile photo")
        .onChange(of: selectedItem) { _, newItem in
            guard let newItem else { return }
            Task { @MainActor in
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    ProfileImageStore.save(uiImage)
                    image = uiImage
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    Home()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
