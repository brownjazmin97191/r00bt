import Foundation

@MainActor
final class AppModel: ObservableObject {
    @Published var matches: [Match] = [] {
        didSet { save() }
    }
    @Published var selectedMatchID: UUID? {
        didSet { saveSelectedMatch() }
    }
    @Published var selectedGame: GameMode = .petanque
    @Published var lastMeasuredCentimeters: Double = 18.4

    private let matchesKey = "rbt.linejudge.matches"
    private let selectedKey = "rbt.linejudge.selectedMatchID"

    init() {
        load()
        if matches.isEmpty {
            matches = Self.sampleMatches
        }
        if selectedMatchID == nil {
            selectedMatchID = matches.first?.id
        }
    }

    var selectedMatch: Match? {
        get {
            guard let selectedMatchID else { return matches.first }
            return matches.first { $0.id == selectedMatchID } ?? matches.first
        }
        set {
            guard let newValue, let index = matches.firstIndex(where: { $0.id == newValue.id }) else { return }
            matches[index] = newValue
            selectedMatchID = newValue.id
        }
    }

    var activeMatches: [Match] {
        matches.filter { !$0.isFinished }
    }

    var finishedMatches: [Match] {
        matches.filter(\.isFinished)
    }

    var totalDisputes: Int {
        matches.map { $0.snapshots.count }.reduce(0, +)
    }

    var playerStats: [PlayerStat] {
        var played: [String: Int] = [:]
        var wins: [String: Int] = [:]
        var calls: [String: Int] = [:]

        for match in matches {
            for team in match.teams {
                let teamCalls = match.snapshots.count
                for player in team.players {
                    played[player, default: 0] += 1
                    calls[player, default: 0] += teamCalls
                }
            }
            if match.isFinished, let leader = match.leader {
                for player in leader.players {
                    wins[player, default: 0] += 1
                }
            }
        }

        return played.keys.sorted().map {
            PlayerStat(name: $0, wins: wins[$0, default: 0], played: played[$0, default: 0], measuredCalls: calls[$0, default: 0])
        }
    }

    func createMatch(game: GameMode) {
        let number = matches.count + 1
        let match = Match(
            game: game,
            title: "\(game.title) Table \(number)",
            teams: [
                Team(name: "Gold Line", colorHex: "#FFC21A", players: ["Alex", "Mika"]),
                Team(name: "Indigo Crew", colorHex: "#6B74FF", players: ["Sam", "Jo"])
            ]
        )
        matches.insert(match, at: 0)
        selectedMatchID = match.id
        selectedGame = game
    }

    func select(_ match: Match) {
        selectedMatchID = match.id
        selectedGame = match.game
    }

    func addRound(team: Team, points: Int, note: String) {
        guard var match = selectedMatch else { return }
        match.rounds.append(
            RoundRecord(
                number: match.nextRoundNumber,
                scoringTeamID: team.id,
                points: points,
                note: note,
                measuredCentimeters: lastMeasuredCentimeters
            )
        )
        if match.score(for: team) >= match.targetScore {
            match.isFinished = true
        }
        match.activeTeamIndex = (match.activeTeamIndex + 1) % max(match.teams.count, 1)
        selectedMatch = match
    }

    func rotateTurn() {
        guard var match = selectedMatch else { return }
        match.activeTeamIndex = (match.activeTeamIndex + 1) % max(match.teams.count, 1)
        selectedMatch = match
    }

    func addSnapshot(distance: Double, ruling: String) {
        guard var match = selectedMatch else { return }
        lastMeasuredCentimeters = distance
        match.snapshots.insert(
            DisputeSnapshot(
                game: match.game,
                title: "Round \(match.nextRoundNumber) dispute",
                distanceCentimeters: distance,
                ruling: ruling
            ),
            at: 0
        )
        selectedMatch = match
    }

    func finishSelectedMatch() {
        guard var match = selectedMatch else { return }
        match.isFinished = true
        selectedMatch = match
    }

    func resetSelectedMatch() {
        guard var match = selectedMatch else { return }
        match.rounds.removeAll()
        match.snapshots.removeAll()
        match.activeTeamIndex = 0
        match.isFinished = false
        selectedMatch = match
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: matchesKey),
           let decoded = try? JSONDecoder().decode([Match].self, from: data) {
            matches = decoded
        }
        if let stored = UserDefaults.standard.string(forKey: selectedKey) {
            selectedMatchID = UUID(uuidString: stored)
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(matches) else { return }
        UserDefaults.standard.set(data, forKey: matchesKey)
    }

    private func saveSelectedMatch() {
        UserDefaults.standard.set(selectedMatchID?.uuidString, forKey: selectedKey)
    }

    static let sampleMatches: [Match] = {
        let gold = Team(name: "Gold Line", colorHex: "#FFC21A", players: ["Alex", "Mika"])
        let blue = Team(name: "Indigo Crew", colorHex: "#6B74FF", players: ["Sam", "Jo"])
        let park = Match(
            game: .petanque,
            title: "Park League Final",
            teams: [gold, blue],
            rounds: [
                RoundRecord(number: 1, scoringTeamID: gold.id, points: 2, note: "Two boules closer after measure.", measuredCentimeters: 14.2),
                RoundRecord(number: 2, scoringTeamID: blue.id, points: 1, note: "Blue held the jack side.", measuredCentimeters: 20.8),
                RoundRecord(number: 3, scoringTeamID: gold.id, points: 3, note: "Clean end, no dispute.")
            ],
            snapshots: [
                DisputeSnapshot(game: .petanque, title: "Round 1 dispute", distanceCentimeters: 14.2, ruling: "Gold boule closer by 2.1 cm")
            ]
        )

        let barA = Team(name: "Boardwalk", colorHex: "#46D7B8", players: ["Nina", "Rae"])
        let barB = Team(name: "Back Bar", colorHex: "#FF7A6A", players: ["Leo", "Kai"])
        let cornhole = Match(
            game: .cornhole,
            title: "Friday Bar Board",
            teams: [barA, barB],
            rounds: [
                RoundRecord(number: 1, scoringTeamID: barA.id, points: 4, note: "One in, one on after cancellation."),
                RoundRecord(number: 2, scoringTeamID: barB.id, points: 6, note: "Two bags in the hole.")
            ],
            snapshots: [],
            targetScore: 21
        )

        return [park, cornhole]
    }()
}
