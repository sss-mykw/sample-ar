import SwiftUI
import RealityKit
import ARKit

struct ContentView: View {
    var body: some View {
        ARViewContainer()
            .edgesIgnoringSafeArea(.all)
    }
}

struct ARViewContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        // AR セッション設定
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)

        // 立方体の作成
        let box = ModelEntity(
            mesh: MeshResource.generateBox(size: 0.1, cornerRadius: 0.005),
            materials: [SimpleMaterial(color: .gray, roughness: 0.15, isMetallic: true)]
        )
        box.generateCollisionShapes(recursive: true) // ←タップ判定用

        let anchor = AnchorEntity(plane: .horizontal)
        anchor.addChild(box)
        arView.scene.addAnchor(anchor)

        // タップジェスチャーの追加
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tapGesture)

        context.coordinator.box = box
        context.coordinator.arView = arView

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject {
        var box: ModelEntity?
        weak var arView: ARView?

        @objc func handleTap(_ sender: UITapGestureRecognizer) {
            guard let arView = arView, let box = box else { return }
            let location = sender.location(in: arView)
            if let entity = arView.entity(at: location), entity == box {
                // ランダム色に変更
                let randomColor = UIColor(
                    red: CGFloat.random(in: 0.2...1),
                    green: CGFloat.random(in: 0.2...1),
                    blue: CGFloat.random(in: 0.2...1),
                    alpha: 1
                )
                var model = box.model!
                model.materials = [SimpleMaterial(color: randomColor, roughness: 0.15, isMetallic: true)]
                box.model = model
            }
        }
    }
}
