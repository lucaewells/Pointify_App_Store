import Foundation

final class PointStore: ObservableObject {
    @Published var dailyGoal = 60
    @Published var activities: [Activity] = []
    @Published var entries: [LogEntry] = []

    private let calendar = Calendar.current
    private let fileURL: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = documents.appendingPathComponent("pointify-data.json")
        load()
    }

    func addActivity(name: String, category: PointCategory, points: Int, logToday: Bool = true) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, points > 0 else { return }

        let activity = Activity(name: trimmedName, category: category, points: points)
        activities.append(activity)

        if logToday {
            log(activity, on: Date())
        }

        save()
    }

    func deleteActivity(_ activity: Activity) {
        activities.removeAll { $0.id == activity.id }
        save()
    }

    func log(_ activity: Activity, on date: Date) {
        entries.append(LogEntry(activityName: activity.name, category: activity.category, points: activity.points, date: date))
        save()
    }

    func deleteEntry(_ entry: LogEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func entries(on date: Date) -> [LogEntry] {
        entries
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date > $1.date }
    }

    func summary(for date: Date) -> DailySummary {
        var totals = Dictionary(uniqueKeysWithValues: PointCategory.allCases.map { ($0, 0) })

        for entry in entries(on: date) {
            totals[entry.category, default: 0] += entry.points
        }

        return DailySummary(date: calendar.startOfDay(for: date), totals: totals)
    }

    func recentSummaries(days: Int) -> [DailySummary] {
        let today = calendar.startOfDay(for: Date())

        return (0..<days).reversed().map { offset in
            let date = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            return summary(for: date)
        }
    }

    var personalBest: DailySummary? {
        let groupedDates = Set(entries.map { calendar.startOfDay(for: $0.date) })
        return groupedDates
            .map { summary(for: $0) }
            .max { $0.total < $1.total }
    }

    var sevenDayAverage: Int {
        let summaries = recentSummaries(days: 7)
        guard !summaries.isEmpty else { return 0 }
        return summaries.map(\.total).reduce(0, +) / summaries.count
    }

    var goalStreak: Int {
        let today = calendar.startOfDay(for: Date())
        var streak = 0

        for offset in 0..<365 {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { break }
            if summary(for: date).total >= dailyGoal {
                streak += 1
            } else {
                break
            }
        }

        return streak
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else {
            dailyGoal = 60
            activities = Self.defaultActivities
            entries = []
            return
        }

        do {
            let saved = try JSONDecoder().decode(SavedState.self, from: data)
            dailyGoal = saved.dailyGoal
            activities = saved.activities.isEmpty ? Self.defaultActivities : saved.activities
            entries = saved.entries
        } catch {
            dailyGoal = 60
            activities = Self.defaultActivities
            entries = []
        }
    }

    func save() {
        let saved = SavedState(dailyGoal: dailyGoal, activities: activities, entries: entries)

        do {
            let data = try JSONEncoder().encode(saved)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            assertionFailure("Could not save Pointify data: \(error.localizedDescription)")
        }
    }

    private struct SavedState: Codable {
        var dailyGoal: Int
        var activities: [Activity]
        var entries: [LogEntry]
    }

    private static let defaultActivities = [
        Activity(name: "Balanced meal", category: .eating, points: 10),
        Activity(name: "Workout", category: .exercising, points: 25),
        Activity(name: "Deep study block", category: .studying, points: 20)
    ]
}
