import Foundation
import SwiftUI

enum GameMode: String, CaseIterable, Identifiable, Codable {
    case petanque
    case bocce
    case cornhole
    case croquet
    case custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .petanque: "Petanque"
        case .bocce: "Bocce"
        case .cornhole: "Cornhole"
        case .croquet: "Croquet"
        case .custom: "Custom"
        }
    }

    var icon: String {
        switch self {
        case .petanque: "circle.circle.fill"
        case .bocce: "circle.grid.cross.fill"
        case .cornhole: "rectangle.inset.filled.and.person.filled"
        case .croquet: "figure.golf"
        case .custom: "slider.horizontal.3"
        }
    }

    var targetName: String {
        switch self {
        case .petanque: "cochonnet"
        case .bocce: "pallino"
        case .cornhole: "hole edge"
        case .croquet: "next wicket"
        case .custom: "target"
        }
    }

    var winningScore: Int {
        switch self {
        case .petanque, .bocce: 13
        case .cornhole: 21
        case .croquet: 26
        case .custom: 15
        }
    }

    var ruleNotes: [String] {
        switch self {
        case .petanque:
            ["Closest boule scores.", "Only one team scores each end.", "Measure from the nearest edge of the boule to the cochonnet."]
        case .bocce:
            ["Closest ball to the pallino scores.", "Score one point per closer ball than the opponent's nearest.", "Mark moved balls before disputes are settled."]
        case .cornhole:
            ["Bag in the hole is 3.", "Bag on the board is 1.", "Use cancellation scoring at the end of each frame."]
        case .croquet:
            ["Track wicket order per player.", "Confirm roquet and continuation strokes.", "Record penalties before the next player starts."]
        case .custom:
            ["Set local target and scoring rules before play.", "Use snapshots to preserve disputed layouts.", "Keep the ruling note short and visible."]
        }
    }
}

struct Team: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var colorHex: String
    var players: [String]

    init(id: UUID = UUID(), name: String, colorHex: String, players: [String]) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.players = players
    }

    var color: Color { Color(hex: colorHex) }
}

struct RoundRecord: Identifiable, Codable, Hashable {
    let id: UUID
    var number: Int
    var scoringTeamID: UUID
    var points: Int
    var note: String
    var measuredCentimeters: Double?
    var createdAt: Date

    init(id: UUID = UUID(), number: Int, scoringTeamID: UUID, points: Int, note: String, measuredCentimeters: Double? = nil, createdAt: Date = .now) {
        self.id = id
        self.number = number
        self.scoringTeamID = scoringTeamID
        self.points = points
        self.note = note
        self.measuredCentimeters = measuredCentimeters
        self.createdAt = createdAt
    }
}

struct DisputeSnapshot: Identifiable, Codable, Hashable {
    let id: UUID
    var game: GameMode
    var title: String
    var distanceCentimeters: Double
    var ruling: String
    var createdAt: Date

    init(id: UUID = UUID(), game: GameMode, title: String, distanceCentimeters: Double, ruling: String, createdAt: Date = .now) {
        self.id = id
        self.game = game
        self.title = title
        self.distanceCentimeters = distanceCentimeters
        self.ruling = ruling
        self.createdAt = createdAt
    }
}

struct Match: Identifiable, Codable, Hashable {
    let id: UUID
    var game: GameMode
    var title: String
    var teams: [Team]
    var rounds: [RoundRecord]
    var snapshots: [DisputeSnapshot]
    var createdAt: Date
    var targetScore: Int
    var activeTeamIndex: Int
    var isFinished: Bool

    init(id: UUID = UUID(), game: GameMode, title: String, teams: [Team], rounds: [RoundRecord] = [], snapshots: [DisputeSnapshot] = [], createdAt: Date = .now, targetScore: Int? = nil, activeTeamIndex: Int = 0, isFinished: Bool = false) {
        self.id = id
        self.game = game
        self.title = title
        self.teams = teams
        self.rounds = rounds
        self.snapshots = snapshots
        self.createdAt = createdAt
        self.targetScore = targetScore ?? game.winningScore
        self.activeTeamIndex = activeTeamIndex
        self.isFinished = isFinished
    }

    func score(for team: Team) -> Int {
        rounds.filter { $0.scoringTeamID == team.id }.map(\.points).reduce(0, +)
    }

    var leader: Team? {
        teams.max { score(for: $0) < score(for: $1) }
    }

    var nextRoundNumber: Int {
        rounds.count + 1
    }

    var activeTeam: Team {
        teams[min(activeTeamIndex, max(teams.count - 1, 0))]
    }
}

struct PlayerStat: Identifiable {
    let id = UUID()
    let name: String
    let wins: Int
    let played: Int
    let measuredCalls: Int

    var winRate: Double {
        played == 0 ? 0 : Double(wins) / Double(played)
    }
}

enum JudgeTab: CaseIterable, Identifiable {
    case match
    case measure
    case scoreboard
    case history
    case rules

    var id: Self { self }

    var title: String {
        switch self {
        case .match: "Match"
        case .measure: "Measure"
        case .scoreboard: "Board"
        case .history: "History"
        case .rules: "Rules"
        }
    }

    var icon: String {
        switch self {
        case .match: "flag.checkered"
        case .measure: "ruler.fill"
        case .scoreboard: "rectangle.grid.2x2.fill"
        case .history: "clock.arrow.circlepath"
        case .rules: "book.closed.fill"
        }
    }
}
