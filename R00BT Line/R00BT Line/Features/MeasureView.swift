import ARKit
import SceneKit
import SwiftUI

struct MeasureView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var measuredCentimeters = 18.4
    @State private var ruling = "Closest object confirmed."
    @State private var useLiveAR = false

    private static var canUseLiveAR: Bool {
        #if targetEnvironment(simulator)
        false
        #else
        ARWorldTrackingConfiguration.isSupported
        #endif
    }

    var body: some View {
        JudgeScreen {
            JudgeHeader(
                eyebrow: appModel.selectedMatch?.game.title ?? "Measure",
                title: "Camera ruler",
                subtitle: "Mark the target and object. R00BT Line stores the measurement with the dispute ruling."
            )

            JudgeCard {
                HStack(alignment: .center, spacing: 12) {
                    Label(useLiveAR ? "Live field measurement" : "Precision board", systemImage: useLiveAR ? "arkit" : "scope")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.white)
                    Spacer()
                    if Self.canUseLiveAR {
                        Button {
                            useLiveAR.toggle()
                        } label: {
                            Text(useLiveAR ? "Stop camera" : "Start camera")
                                .font(.caption.weight(.black))
                                .foregroundStyle(useLiveAR ? .white : R00BTTheme.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(useLiveAR ? R00BTTheme.graphite : R00BTTheme.gold)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text("Calibrated layout")
                            .font(.caption.weight(.black))
                            .foregroundStyle(R00BTTheme.gold)
                    }
                }
            }

            rulerSurface

            JudgeCard {
                Text("Dispute Snapshot")
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
                TextField("Ruling", text: $ruling)
                    .textFieldStyle(.plain)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(R00BTTheme.black.opacity(0.64))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(measuredCentimeters.centimetersText)
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Distance to \(appModel.selectedMatch?.game.targetName ?? "target")")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(R00BTTheme.textSoft)
                    }
                    Spacer()
                    Button {
                        appModel.addSnapshot(distance: measuredCentimeters, ruling: ruling)
                    } label: {
                        Label("Save", systemImage: "camera.metering.center.weighted")
                            .font(.headline.weight(.black))
                            .foregroundStyle(R00BTTheme.black)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 13)
                            .background(R00BTTheme.gold)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            if let match = appModel.selectedMatch, !match.snapshots.isEmpty {
                JudgeCard {
                    Text("Saved calls")
                        .font(.title3.weight(.black))
                        .foregroundStyle(.white)
                    ForEach(match.snapshots.prefix(4)) { snapshot in
                        HStack(spacing: 12) {
                            SnapshotDiagram(distance: snapshot.distanceCentimeters, game: snapshot.game)
                                .frame(width: 78, height: 64)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(snapshot.title)
                                    .font(.headline.weight(.black))
                                    .foregroundStyle(.white)
                                Text(snapshot.ruling)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(R00BTTheme.textSoft)
                                Text(snapshot.createdAt.judgeShortText)
                                    .font(.caption2.weight(.black))
                                    .foregroundStyle(R00BTTheme.gold)
                            }
                            Spacer()
                            Text(snapshot.distanceCentimeters.centimetersText)
                                .font(.headline.weight(.black))
                                .foregroundStyle(.white)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var rulerSurface: some View {
        if useLiveAR && Self.canUseLiveAR {
            LiveARRulerView(measuredCentimeters: $measuredCentimeters)
                .frame(height: UIDevice.current.userInterfaceIdiom == .pad ? 500 : 360)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(alignment: .topLeading) {
                    Label("Tap two points", systemImage: "smallcircle.filled.circle")
                        .font(.caption.weight(.black))
                        .foregroundStyle(R00BTTheme.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(R00BTTheme.gold)
                        .clipShape(Capsule())
                        .padding(12)
                }
        } else {
            ManualRulerBoard(measuredCentimeters: $measuredCentimeters)
                .frame(height: UIDevice.current.userInterfaceIdiom == .pad ? 460 : 340)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

private struct ManualRulerBoard: View {
    @Binding var measuredCentimeters: Double
    @State private var target = CGPoint(x: 0.28, y: 0.34)
    @State private var object = CGPoint(x: 0.68, y: 0.56)
    @State private var selectedMarker: Marker = .object

    private enum Marker {
        case target
        case object
    }

    var body: some View {
        GeometryReader { proxy in
            let start = CGPoint(x: target.x * proxy.size.width, y: target.y * proxy.size.height)
            let end = CGPoint(x: object.x * proxy.size.width, y: object.y * proxy.size.height)
            let distance = hypot(end.x - start.x, end.y - start.y)
            let boardCentimeters = max(1, Double(distance / 6.8))

            ZStack {
                R00BTTheme.black
                VStack {
                    HStack(spacing: 8) {
                        boardButton("Target", selected: selectedMarker == .target) {
                            selectedMarker = .target
                        }
                        boardButton("Object", selected: selectedMarker == .object) {
                            selectedMarker = .object
                        }
                        Spacer()
                        Text("Set disputed layout")
                            .font(.caption.weight(.black))
                            .foregroundStyle(R00BTTheme.textSoft)
                    }
                    .padding(12)
                    Spacer()
                }
                .zIndex(3)

                ForEach(0..<9, id: \.self) { index in
                    Path { path in
                        let y = CGFloat(index) * proxy.size.height / 8
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: proxy.size.width, y: y))
                    }
                    .stroke(.white.opacity(0.06), lineWidth: 1)
                }

                Path { path in
                    path.move(to: start)
                    path.addLine(to: end)
                }
                .stroke(R00BTTheme.gold, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [8, 8]))

                distanceTicks(start: start, end: end)
                    .stroke(.white.opacity(0.46), lineWidth: 1)

                draggableMarker(point: $target, proxy: proxy, label: "T", color: R00BTTheme.gold, marker: .target)
                draggableMarker(point: $object, proxy: proxy, label: "O", color: R00BTTheme.cyan, marker: .object)

                Text(measuredCentimeters.centimetersText)
                    .font(.headline.weight(.black))
                    .foregroundStyle(R00BTTheme.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(R00BTTheme.gold)
                    .clipShape(Capsule())
                    .position(x: (start.x + end.x) / 2, y: (start.y + end.y) / 2 - 28)

                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        Image(systemName: "camera.metering.center.weighted")
                            .foregroundStyle(R00BTTheme.gold)
                        Slider(value: $measuredCentimeters, in: 1...120, step: 0.5)
                            .tint(R00BTTheme.gold)
                        Text(measuredCentimeters.centimetersText)
                            .font(.caption.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 74, alignment: .trailing)
                    }
                    .padding(12)
                    .background(R00BTTheme.indigo.opacity(0.9))
                }
                .zIndex(3)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { value in
                    let point = CGPoint(
                        x: min(max(value.location.x / proxy.size.width, 0.06), 0.94),
                        y: min(max(value.location.y / proxy.size.height, 0.16), 0.82)
                    )
                    switch selectedMarker {
                    case .target:
                        target = point
                    case .object:
                        object = point
                    }
                }
            )
            .onAppear { measuredCentimeters = boardCentimeters }
            .onChange(of: target) { _ in measuredCentimeters = boardCentimeters }
            .onChange(of: object) { _ in measuredCentimeters = boardCentimeters }
        }
    }

    private func boardButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(selected ? R00BTTheme.black : .white)
                .padding(.horizontal, 11)
                .padding(.vertical, 8)
                .background(selected ? R00BTTheme.gold : R00BTTheme.graphite)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func distanceTicks(start: CGPoint, end: CGPoint) -> Path {
        var path = Path()
        let dx = end.x - start.x
        let dy = end.y - start.y
        let length = max(hypot(dx, dy), 1)
        let normal = CGPoint(x: -dy / length * 8, y: dx / length * 8)
        for point in [start, end] {
            path.move(to: CGPoint(x: point.x - normal.x, y: point.y - normal.y))
            path.addLine(to: CGPoint(x: point.x + normal.x, y: point.y + normal.y))
        }
        return path
    }

    private func draggableMarker(point: Binding<CGPoint>, proxy: GeometryProxy, label: String, color: Color, marker: Marker) -> some View {
        Circle()
            .fill(color)
            .frame(width: 42, height: 42)
            .overlay(Text(label).font(.headline.weight(.black)).foregroundStyle(R00BTTheme.black))
            .overlay(
                Circle()
                    .stroke(selectedMarker == marker ? .white : .clear, lineWidth: 3)
            )
            .position(x: point.wrappedValue.x * proxy.size.width, y: point.wrappedValue.y * proxy.size.height)
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { value in
                    selectedMarker = marker
                    point.wrappedValue = CGPoint(
                        x: min(max(value.location.x / proxy.size.width, 0.05), 0.95),
                        y: min(max(value.location.y / proxy.size.height, 0.16), 0.82)
                    )
                }
            )
    }
}

private struct LiveARRulerView: UIViewRepresentable {
    @Binding var measuredCentimeters: Double

    func makeCoordinator() -> Coordinator {
        Coordinator(measuredCentimeters: $measuredCentimeters)
    }

    func makeUIView(context: Context) -> ARSCNView {
        let view = ARSCNView()
        view.delegate = context.coordinator
        view.automaticallyUpdatesLighting = true
        view.scene = SCNScene()
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tap)

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        view.session.run(config)
        context.coordinator.view = view
        return view
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {}

    final class Coordinator: NSObject, ARSCNViewDelegate {
        @Binding var measuredCentimeters: Double
        weak var view: ARSCNView?
        private var points: [SCNVector3] = []

        init(measuredCentimeters: Binding<Double>) {
            _measuredCentimeters = measuredCentimeters
        }

        @objc func handleTap(_ recognizer: UITapGestureRecognizer) {
            guard let view else { return }
            let location = recognizer.location(in: view)
            guard let query = view.raycastQuery(from: location, allowing: .estimatedPlane, alignment: .any),
                  let result = view.session.raycast(query).first else { return }
            let transform = result.worldTransform
            let point = SCNVector3(transform.columns.3.x, transform.columns.3.y, transform.columns.3.z)

            if points.count == 2 {
                points.removeAll()
                view.scene.rootNode.childNodes.forEach { $0.removeFromParentNode() }
            }
            points.append(point)
            addMarker(at: point, in: view)

            if points.count == 2 {
                let start = points[0]
                let end = points[1]
                let meters = sqrt(pow(end.x - start.x, 2) + pow(end.y - start.y, 2) + pow(end.z - start.z, 2))
                measuredCentimeters = Double(meters * 100)
                addLine(from: start, to: end, in: view)
            }
        }

        private func addMarker(at point: SCNVector3, in view: ARSCNView) {
            let sphere = SCNSphere(radius: 0.012)
            sphere.firstMaterial?.diffuse.contents = UIColor(Color(hex: "#FFC21A"))
            let node = SCNNode(geometry: sphere)
            node.position = point
            view.scene.rootNode.addChildNode(node)
        }

        private func addLine(from start: SCNVector3, to end: SCNVector3, in view: ARSCNView) {
            let source = SCNGeometrySource(vertices: [start, end])
            let element = SCNGeometryElement(indices: [Int32(0), Int32(1)], primitiveType: .line)
            let geometry = SCNGeometry(sources: [source], elements: [element])
            geometry.firstMaterial?.diffuse.contents = UIColor(Color(hex: "#FFC21A"))
            view.scene.rootNode.addChildNode(SCNNode(geometry: geometry))
        }
    }
}

struct SnapshotDiagram: View {
    let distance: Double
    let game: GameMode

    var body: some View {
        Canvas { context, size in
            let target = CGPoint(x: size.width * 0.28, y: size.height * 0.5)
            let object = CGPoint(x: size.width * min(0.84, 0.38 + distance / 70), y: size.height * 0.54)
            var line = Path()
            line.move(to: target)
            line.addLine(to: object)
            context.stroke(line, with: .color(R00BTTheme.gold), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [5, 4]))
            context.fill(Path(ellipseIn: CGRect(x: target.x - 9, y: target.y - 9, width: 18, height: 18)), with: .color(R00BTTheme.gold))
            context.fill(Path(ellipseIn: CGRect(x: object.x - 12, y: object.y - 12, width: 24, height: 24)), with: .color(R00BTTheme.cyan))
        }
        .background(R00BTTheme.black)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            Text(game.title.prefix(1))
                .font(.caption.weight(.black))
                .foregroundStyle(R00BTTheme.black)
                .padding(5)
                .background(R00BTTheme.gold)
                .clipShape(Circle())
                .padding(5),
            alignment: .topLeading
        )
    }
}
