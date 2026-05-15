import SwiftUI

struct JudgeScreen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            R00BTTheme.background.ignoresSafeArea()
            CourtLines()
                .opacity(0.42)
                .ignoresSafeArea()
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    content
                }
                .frame(maxWidth: UIDevice.current.userInterfaceIdiom == .pad ? 1040 : 680, alignment: .leading)
                .padding(.horizontal, UIDevice.current.userInterfaceIdiom == .pad ? 28 : 16)
                .padding(.top, 18)
                .padding(.bottom, 112)
                .frame(maxWidth: .infinity, alignment: .top)
            }
        }
    }
}

struct JudgeHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(eyebrow.uppercased())
                    .font(.caption.weight(.black))
                    .foregroundStyle(R00BTTheme.gold)
                Text(title)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(R00BTTheme.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            R00BTLineMark(size: 66)
        }
    }
}

struct JudgeCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(R00BTTheme.indigo.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.white.opacity(0.09), lineWidth: 1)
        )
    }
}

struct R00BTLineMark: View {
    let size: CGFloat

    var body: some View {
        Image("R00BTLineLogo")
            .resizable()
            .scaledToFill()
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(R00BTTheme.gold.opacity(0.45), lineWidth: 1)
        )
    }
}

struct JudgePill: View {
    let title: String
    let icon: String?
    let selected: Bool

    var body: some View {
        HStack(spacing: 7) {
            if let icon {
                Image(systemName: icon)
            }
            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .font(.caption.weight(.black))
        .foregroundStyle(selected ? R00BTTheme.black : .white.opacity(0.86))
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(selected ? R00BTTheme.gold : R00BTTheme.graphite.opacity(0.74))
        .clipShape(Capsule())
    }
}

struct ScoreCapsule: View {
    let team: Team
    let score: Int
    let target: Int
    let active: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle()
                    .fill(team.color)
                    .frame(width: 12, height: 12)
                Text(team.name)
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                Spacer()
                if active {
                    Image(systemName: "arrowtriangle.right.fill")
                        .foregroundStyle(R00BTTheme.gold)
                }
            }
            Text("\(score)")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
            ProgressView(value: min(Double(score) / Double(max(target, 1)), 1))
                .tint(team.color)
                .background(.white.opacity(0.14))
        }
        .padding(16)
        .background(active ? R00BTTheme.graphite.opacity(0.92) : R00BTTheme.indigo.opacity(0.86))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(active ? R00BTTheme.gold.opacity(0.7) : .white.opacity(0.08), lineWidth: 1)
        )
    }
}

struct FlowLayout: Layout {
    let spacing: CGFloat

    init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .greatestFiniteMagnitude
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + spacing + size.width > width {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += (x == 0 ? 0 : spacing) + size.width
            rowHeight = max(rowHeight, size.height)
            maxWidth = max(maxWidth, x)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + spacing + size.width > bounds.maxX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

private struct CourtLines: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            for index in 0..<8 {
                let y = CGFloat(index) * size.height / 7
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y + 44))
            }
            context.stroke(path, with: .color(R00BTTheme.gold.opacity(0.08)), lineWidth: 1)

            var lane = Path()
            lane.addRoundedRect(in: CGRect(x: size.width * 0.08, y: size.height * 0.12, width: size.width * 0.84, height: size.height * 0.76), cornerSize: CGSize(width: 20, height: 20))
            context.stroke(lane, with: .color(.white.opacity(0.05)), lineWidth: 2)
        }
    }
}
