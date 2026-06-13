import Foundation
import SwiftUI

enum PointCategory: String, CaseIterable, Codable, Identifiable {
    case eating
    case exercising
    case studying

    var id: String { rawValue }

    var title: String {
        switch self {
        case .eating:
            return "Eating"
        case .exercising:
            return "Exercise"
        case .studying:
            return "Study"
        }
    }

    var color: Color {
        switch self {
        case .eating:
            return Color(red: 0.81, green: 0.35, blue: 0.23)
        case .exercising:
            return Color(red: 0.18, green: 0.56, blue: 0.36)
        case .studying:
            return Color(red: 0.12, green: 0.48, blue: 0.55)
        }
    }
}

struct Activity: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var category: PointCategory
    var points: Int
}

struct LogEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    var activityName: String
    var category: PointCategory
    var points: Int
    var date: Date
}

struct DailySummary: Identifiable {
    let date: Date
    let totals: [PointCategory: Int]

    var id: Date { date }
    var total: Int { totals.values.reduce(0, +) }

    func points(for category: PointCategory) -> Int {
        totals[category, default: 0]
    }
}
