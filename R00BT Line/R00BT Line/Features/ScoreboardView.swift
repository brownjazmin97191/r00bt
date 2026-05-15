import SwiftUI

struct ScoreboardView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var compactMode = false

    var body: some View {
        JudgeScreen {
            JudgeHeader(
                eyebrow: "Bar scoreboard",
                title: appModel.selectedMatch?.title ?? "Scoreboard",
                subtitle: "Big, tap-friendly scoring for clubs, bars, parks, and tournament tables."
            )

            if let match = appModel.selectedMatch {
                Toggle("Compact table mode", isOn: $compactMode)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .tint(R00BTTheme.gold)
                    .padding(14)
                    .background(R00BTTheme.indigo.opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                if compactMode {
                    compactScoreboard(match)
                } else {
                    largeScoreboard(match)
                }

                JudgeCard {
                    Text("Frame controls")
                        .font(.title3.weight(.black))
                        .foregroundStyle(.white)
                    ForEach(match.teams) { team in
                        HStack(spacing: 8) {
                            ForEach([1, 2, 3], id: \.self) { point in
                                Button {
                                    appModel.addRound(team: team, points: point, note: quickNote(for: match.game, points: point))
                                } label: {
                                    Text("+\(point)")
                                        .font(.headline.weight(.black))
                                        .foregroundStyle(R00BTTheme.black)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(team.color)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                            Text(team.name)
                                .font(.caption.weight(.black))
                                .foregroundStyle(R00BTTheme.textSoft)
                                .frame(width: 86, alignment: .leading)
                                .lineLimit(2)
                                .minimumScaleFactor(0.68)
                        }
                    }
                }
            }
        }
    }

    private func largeScoreboard(_ match: Match) -> some View {
        VStack(spacing: 12) {
            ForEach(match.teams) { team in
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Circle()
                            .fill(team.color)
                            .frame(width: 16, height: 16)
                        Text(team.name)
                            .font(.title2.weight(.black))
                            .foregroundStyle(.white)
                        Spacer()
                        Text(match.activeTeam.id == team.id ? "THROW" : "WAIT")
                            .font(.caption.weight(.black))
                            .foregroundStyle(match.activeTeam.id == team.id ? R00BTTheme.black : .white.opacity(0.72))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(match.activeTeam.id == team.id ? R00BTTheme.gold : R00BTTheme.graphite)
                            .clipShape(Capsule())
                    }
                    Text("\(match.score(for: team))")
                        .font(.system(size: 112, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .minimumScaleFactor(0.5)
                    ProgressView(value: min(Double(match.score(for: team)) / Double(match.targetScore), 1))
                        .tint(team.color)
                        .background(.white.opacity(0.16))
                }
                .padding(18)
                .background(R00BTTheme.indigo.opacity(0.93))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(match.activeTeam.id == team.id ? R00BTTheme.gold : .white.opacity(0.08), lineWidth: 1)
                )
            }

            HStack {
                Label("First to \(match.targetScore)", systemImage: "flag.checkered")
                Spacer()
                Label("\(match.rounds.count) rounds", systemImage: "list.number")
            }
            .font(.headline.weight(.black))
            .foregroundStyle(R00BTTheme.gold)
            .padding(14)
            .background(R00BTTheme.black.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private func compactScoreboard(_ match: Match) -> some View {
        JudgeCard {
            ForEach(match.teams) { team in
                HStack {
                    Circle()
                        .fill(team.color)
                        .frame(width: 14, height: 14)
                    Text(team.name)
                        .font(.title3.weight(.black))
                        .foregroundStyle(.white)
                    Spacer()
                    Text("\(match.score(for: team))")
                        .font(.system(size: 54, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.vertical, 4)
            }
        }
    }

    private func quickNote(for game: GameMode, points: Int) -> String {
        switch game {
        case .cornhole:
            points == 3 ? "Bag in the hole." : "Cancellation score recorded."
        case .croquet:
            "Gate progress confirmed."
        default:
            "Closest object scored."
        }
    }
}
