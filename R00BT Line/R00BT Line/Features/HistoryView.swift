import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        JudgeScreen {
            JudgeHeader(
                eyebrow: "Offline history",
                title: "Matches and stats",
                subtitle: "Everything stays on device, ready for the next park court or club night without internet."
            )

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 165), spacing: 12)], spacing: 12) {
                statTile("Matches", "\(appModel.matches.count)", "Local archive", R00BTTheme.gold)
                statTile("Disputes", "\(appModel.totalDisputes)", "Snapshot calls", R00BTTheme.cyan)
                statTile("Active", "\(appModel.activeMatches.count)", "Open tables", R00BTTheme.violet)
                statTile("Finished", "\(appModel.finishedMatches.count)", "Closed games", R00BTTheme.coral)
            }

            JudgeCard {
                Text("Player stats")
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
                ForEach(appModel.playerStats) { stat in
                    HStack(spacing: 12) {
                        Text(String(stat.name.prefix(1)))
                            .font(.headline.weight(.black))
                            .foregroundStyle(R00BTTheme.black)
                            .frame(width: 38, height: 38)
                            .background(R00BTTheme.gold)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(stat.name)
                                .font(.headline.weight(.black))
                                .foregroundStyle(.white)
                            Text("\(stat.wins) wins · \(stat.played) played · \(stat.measuredCalls) measured calls")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(R00BTTheme.textSoft)
                        }
                        Spacer()
                        Text("\(Int((stat.winRate * 100).rounded()))%")
                            .font(.headline.weight(.black))
                            .foregroundStyle(R00BTTheme.gold)
                    }
                    .padding(.vertical, 5)
                }
            }

            JudgeCard {
                Text("Match archive")
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
                ForEach(appModel.matches) { match in
                    Button {
                        appModel.select(match)
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            SnapshotDiagram(distance: Double(max(match.rounds.count, 1)) * 7.4, game: match.game)
                                .frame(width: 82, height: 66)
                            VStack(alignment: .leading, spacing: 5) {
                                Text(match.title)
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(.white)
                                Text("\(match.game.title) · \(match.createdAt.judgeShortText)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(R00BTTheme.gold)
                                Text(summary(match))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(R00BTTheme.textSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                            Image(systemName: match.isFinished ? "checkmark.seal.fill" : "play.circle.fill")
                                .foregroundStyle(match.isFinished ? R00BTTheme.cyan : R00BTTheme.gold)
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func statTile(_ title: String, _ value: String, _ note: String, _ color: Color) -> some View {
        JudgeCard {
            Text(title.uppercased())
                .font(.caption.weight(.black))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text(note)
                .font(.caption.weight(.bold))
                .foregroundStyle(R00BTTheme.textSoft)
        }
    }

    private func summary(_ match: Match) -> String {
        match.teams.map { "\($0.name) \(match.score(for: $0))" }.joined(separator: " · ") + " · \(match.snapshots.count) disputes"
    }
}
