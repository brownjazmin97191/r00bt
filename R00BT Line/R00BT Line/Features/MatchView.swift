import SwiftUI

struct MatchView: View {
    @EnvironmentObject private var appModel: AppModel
    let openMeasure: () -> Void
    let openScoreboard: () -> Void
    @State private var pendingPoints = 1
    @State private var roundNote = "Measured and agreed."

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: UIDevice.current.userInterfaceIdiom == .pad ? 260 : 156), spacing: 12)]
    }

    var body: some View {
        JudgeScreen {
            JudgeHeader(
                eyebrow: "R00BT Line",
                title: "fair play by centimeters.",
                subtitle: "Create a match, keep the round honest, settle tight calls with a measured snapshot."
            )

            gamePicker

            if let match = appModel.selectedMatch {
                matchSelector
                scoreStrip(match)
                quickActions(match)
                roundEntry(match)
                recentRounds(match)
            }
        }
    }

    private var gamePicker: some View {
        JudgeCard {
            Text("New match")
                .font(.title3.weight(.black))
                .foregroundStyle(.white)
            FlowLayout(spacing: 8) {
                ForEach(GameMode.allCases) { game in
                    Button {
                        appModel.createMatch(game: game)
                    } label: {
                        JudgePill(title: game.title, icon: game.icon, selected: appModel.selectedGame == game)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var matchSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(appModel.matches) { match in
                    Button {
                        appModel.select(match)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(match.game.title.uppercased())
                                .font(.caption2.weight(.black))
                                .foregroundStyle(appModel.selectedMatchID == match.id ? R00BTTheme.black.opacity(0.72) : R00BTTheme.gold)
                            Text(match.title)
                                .font(.headline.weight(.black))
                                .foregroundStyle(appModel.selectedMatchID == match.id ? R00BTTheme.black : .white)
                                .lineLimit(1)
                            Text("\(match.rounds.count) rounds · \(match.snapshots.count) disputes")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(appModel.selectedMatchID == match.id ? R00BTTheme.black.opacity(0.7) : R00BTTheme.textSoft)
                        }
                        .padding(13)
                        .frame(width: 210, alignment: .leading)
                        .background(appModel.selectedMatchID == match.id ? R00BTTheme.gold : R00BTTheme.indigo.opacity(0.92))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func scoreStrip(_ match: Match) -> some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(match.teams) { team in
                ScoreCapsule(
                    team: team,
                    score: match.score(for: team),
                    target: match.targetScore,
                    active: match.activeTeam.id == team.id
                )
            }
        }
    }

    private func quickActions(_ match: Match) -> some View {
        LazyVGrid(columns: columns, spacing: 12) {
            Button(action: openMeasure) {
                actionTile(title: "AR ruler", detail: appModel.lastMeasuredCentimeters.centimetersText, icon: "ruler.fill", color: R00BTTheme.gold)
            }
            .buttonStyle(.plain)

            Button(action: openScoreboard) {
                actionTile(title: "Bar scoreboard", detail: "One-screen scoring", icon: "rectangle.grid.2x2.fill", color: R00BTTheme.cyan)
            }
            .buttonStyle(.plain)

            Button {
                appModel.rotateTurn()
            } label: {
                actionTile(title: "Next throw", detail: match.activeTeam.name, icon: "arrow.triangle.2.circlepath", color: R00BTTheme.violet)
            }
            .buttonStyle(.plain)

            Button {
                appModel.finishSelectedMatch()
            } label: {
                actionTile(title: "Close match", detail: match.leader?.name ?? "No leader", icon: "checkmark.seal.fill", color: R00BTTheme.coral)
            }
            .buttonStyle(.plain)
        }
    }

    private func actionTile(title: String, detail: String, icon: String, color: Color) -> some View {
        JudgeCard {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2.weight(.black))
                    .foregroundStyle(color)
                    .frame(width: 34)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline.weight(.black))
                        .foregroundStyle(.white)
                    Text(detail)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(R00BTTheme.textSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                Spacer()
            }
        }
    }

    private func roundEntry(_ match: Match) -> some View {
        JudgeCard {
            Text("Round \(match.nextRoundNumber) ruling")
                .font(.title3.weight(.black))
                .foregroundStyle(.white)
            Stepper("Points: \(pendingPoints)", value: $pendingPoints, in: 1...8)
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
            TextField("Ruling note", text: $roundNote)
                .textFieldStyle(.plain)
                .font(.headline)
                .foregroundStyle(.white)
                .padding(12)
                .background(R00BTTheme.black.opacity(0.62))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            ForEach(match.teams) { team in
                Button {
                    appModel.addRound(team: team, points: pendingPoints, note: roundNote)
                    pendingPoints = 1
                } label: {
                    HStack {
                        Circle()
                            .fill(team.color)
                            .frame(width: 12, height: 12)
                        Text("Award \(pendingPoints) to \(team.name)")
                            .font(.headline.weight(.black))
                        Spacer()
                        Image(systemName: "plus.circle.fill")
                    }
                    .foregroundStyle(R00BTTheme.black)
                    .padding(13)
                    .background(R00BTTheme.gold)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func recentRounds(_ match: Match) -> some View {
        JudgeCard {
            Text("Round log")
                .font(.title3.weight(.black))
                .foregroundStyle(.white)

            if match.rounds.isEmpty {
                Text("No rounds recorded yet.")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(R00BTTheme.textSoft)
            } else {
                ForEach(match.rounds.reversed()) { round in
                    let team = match.teams.first { $0.id == round.scoringTeamID }
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(round.number)")
                            .font(.headline.weight(.black))
                            .foregroundStyle(R00BTTheme.black)
                            .frame(width: 34, height: 34)
                            .background(R00BTTheme.gold)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(team?.name ?? "Team") +\(round.points)")
                                .font(.headline.weight(.black))
                                .foregroundStyle(.white)
                            Text(round.note)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(R00BTTheme.textSoft)
                            if let measured = round.measuredCentimeters {
                                Text("Measured: \(measured.centimetersText)")
                                    .font(.caption2.weight(.black))
                                    .foregroundStyle(R00BTTheme.gold)
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 5)
                }
            }
        }
    }
}
