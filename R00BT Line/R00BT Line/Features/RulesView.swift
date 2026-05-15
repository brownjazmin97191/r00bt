import SwiftUI

struct RulesView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var selectedGame: GameMode = .petanque
    @State private var customRule = "Local rule: closest clean object wins the end."

    var body: some View {
        JudgeScreen {
            JudgeHeader(
                eyebrow: "Rule modes",
                title: "No more arguing over centimeters",
                subtitle: "Quick rule references for petanque, bocce, cornhole, croquet, and local precision games."
            )

            FlowLayout(spacing: 8) {
                ForEach(GameMode.allCases) { game in
                    Button {
                        selectedGame = game
                    } label: {
                        JudgePill(title: game.title, icon: game.icon, selected: selectedGame == game)
                    }
                    .buttonStyle(.plain)
                }
            }

            JudgeCard {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(selectedGame.title)
                            .font(.title2.weight(.black))
                            .foregroundStyle(.white)
                        Text("Target: \(selectedGame.targetName) · first to \(selectedGame.winningScore)")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(R00BTTheme.gold)
                    }
                    Spacer()
                    Image(systemName: selectedGame.icon)
                        .font(.largeTitle.weight(.black))
                        .foregroundStyle(R00BTTheme.gold)
                }

                ForEach(selectedGame.ruleNotes, id: \.self) { note in
                    Label(note, systemImage: "checkmark.circle.fill")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(R00BTTheme.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            JudgeCard {
                Text("Custom local rule")
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
                TextEditor(text: $customRule)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 110)
                    .padding(8)
                    .background(R00BTTheme.black.opacity(0.62))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                Text("Use this for club house rules, campground games, mini-tournaments, or mixed formats.")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(R00BTTheme.textSoft)
            }

            JudgeCard {
                Text("Judge workflow")
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
                workflowRow("1", "Freeze the layout", "Do not move balls, bags, or markers until the ruling is saved.")
                workflowRow("2", "Measure two points", "Tap target first, object second, then check the centimeter result.")
                workflowRow("3", "Save the call", "Attach a short ruling note and continue the round from the scoreboard.")
            }
        }
        .onAppear {
            selectedGame = appModel.selectedMatch?.game ?? appModel.selectedGame
        }
    }

    private func workflowRow(_ number: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.headline.weight(.black))
                .foregroundStyle(R00BTTheme.black)
                .frame(width: 34, height: 34)
                .background(R00BTTheme.gold)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(R00BTTheme.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
