import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var selectedTab: JudgeTab = .match

    var body: some View {
        ZStack(alignment: .bottom) {
            currentView
            tabBar
                .padding(.horizontal, 14)
                .padding(.bottom, 10)
        }
    }

    @ViewBuilder
    private var currentView: some View {
        switch selectedTab {
        case .match:
            MatchView(openMeasure: { selectedTab = .measure }, openScoreboard: { selectedTab = .scoreboard })
        case .measure:
            MeasureView()
        case .scoreboard:
            ScoreboardView()
        case .history:
            HistoryView()
        case .rules:
            RulesView()
        }
    }

    private var tabBar: some View {
        HStack(spacing: 7) {
            R00BTLineMark(size: 42)
            ForEach(JudgeTab.allCases) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 17, weight: .bold))
                        Text(tab.title)
                            .font(.caption2.weight(.black))
                            .lineLimit(1)
                            .minimumScaleFactor(0.62)
                    }
                    .foregroundStyle(selectedTab == tab ? R00BTTheme.gold : .white.opacity(0.68))
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(selectedTab == tab ? R00BTTheme.graphite.opacity(0.9) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: 820)
        .padding(7)
        .background(R00BTTheme.black.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(R00BTTheme.gold.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.35), radius: 18, y: 8)
    }
}
