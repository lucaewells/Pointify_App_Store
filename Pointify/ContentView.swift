import Charts
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: PointStore
    @State private var selectedDate = Date()
    @State private var activityName = ""
    @State private var selectedCategory = PointCategory.eating
    @State private var pointsText = ""

    private var selectedSummary: DailySummary {
        store.summary(for: selectedDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    scoreCards
                    quickLog
                    addActivity
                    categoryTotals
                    dailyLog
                    charts
                    history
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Pointify")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Daily points tracker")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            DatePicker("Log date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact)
        }
    }

    private var scoreCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCard(
                title: "Personal Best",
                value: "\(store.personalBest?.total ?? 0)",
                subtitle: store.personalBest.map { $0.date.formatted(date: .abbreviated, time: .omitted) } ?? "No logs yet",
                tint: .orange
            )

            MetricCard(title: "Today", value: "\(store.summary(for: Date()).total)", subtitle: "points logged", tint: .green)
            MetricCard(title: "7 day average", value: "\(store.sevenDayAverage)", subtitle: "points per day", tint: .teal)
            MetricCard(title: "Locked in streak", value: "\(store.goalStreak)", subtitle: "days over goal", tint: .blue)
        }
    }

    private var quickLog: some View {
        SectionCard(title: "Quick log") {
            if store.activities.isEmpty {
                Text("Add an activity to start logging points.")
                    .foregroundStyle(.secondary)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(store.activities) { activity in
                        Button {
                            store.log(activity, on: selectedDate)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(activity.name)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text("\(activity.category.title) - \(activity.points) pts")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(activity.category.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var addActivity: some View {
        SectionCard(title: "Add activity") {
            VStack(spacing: 12) {
                TextField("Activity name", text: $activityName)
                    .textInputAutocapitalization(.sentences)
                    .textFieldStyle(.roundedBorder)

                Picker("Category", selection: $selectedCategory) {
                    ForEach(PointCategory.allCases) { category in
                        Text(category.title).tag(category)
                    }
                }
                .pickerStyle(.segmented)

                TextField("Points", text: $pointsText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)

                Button {
                    addNewActivity()
                } label: {
                    Label("Add and log", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(activityName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || Int(pointsText) == nil)
            }
        }
    }

    private var categoryTotals: some View {
        SectionCard(title: "Category totals") {
            HStack(spacing: 10) {
                ForEach(PointCategory.allCases) { category in
                    VStack(alignment: .leading, spacing: 8) {
                        Circle()
                            .fill(category.color)
                            .frame(width: 10, height: 10)
                        Text(category.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("\(selectedSummary.points(for: category))")
                            .font(.title3.weight(.bold))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var dailyLog: some View {
        SectionCard(title: "Daily log") {
            let entries = store.entries(on: selectedDate)

            if entries.isEmpty {
                Text("No points logged for this date yet.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(entries) { entry in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.activityName)
                                .font(.headline)
                            Text(entry.category.title)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text("\(entry.points) pts")
                            .font(.headline)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(.tertiarySystemGroupedBackground), in: Capsule())
                    }
                    .swipeActions {
                        Button(role: .destructive) {
                            store.deleteEntry(entry)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private var charts: some View {
        VStack(spacing: 18) {
            SectionCard(title: "Daily fluctuations") {
                Chart {
                    ForEach(store.recentSummaries(days: 14)) { day in
                        LineMark(
                            x: .value("Date", day.date, unit: .day),
                            y: .value("Points", day.total)
                        )
                        .foregroundStyle(.green)

                        PointMark(
                            x: .value("Date", day.date, unit: .day),
                            y: .value("Points", day.total)
                        )
                        .foregroundStyle(day.total >= store.dailyGoal ? .green : .red)
                    }

                    RuleMark(y: .value("Goal", store.dailyGoal))
                        .foregroundStyle(.orange)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [6]))
                }
                .frame(height: 220)
                .chartYAxisLabel("Points")
            }

            SectionCard(title: "Category mix") {
                Chart(PointCategory.allCases) { category in
                    BarMark(
                        x: .value("Category", category.title),
                        y: .value("Points", selectedSummary.points(for: category))
                    )
                    .foregroundStyle(category.color)
                }
                .frame(height: 220)
            }
        }
    }

    private var history: some View {
        SectionCard(title: "Recent days") {
            ForEach(store.recentSummaries(days: 7).reversed()) { day in
                HStack {
                    Text(day.date.formatted(date: .abbreviated, time: .omitted))
                    Spacer()
                    Text("\(day.total) pts")
                        .fontWeight(.semibold)
                }
                .padding(.vertical, 6)
            }
        }
    }

    private func addNewActivity() {
        guard let points = Int(pointsText) else { return }
        store.addActivity(name: activityName, category: selectedCategory, points: points, logToday: true)
        activityName = ""
        pointsText = ""
    }
}

private struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline)
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Text(value)
                .font(.largeTitle.weight(.bold))
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
        .padding()
        .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
    }
}
