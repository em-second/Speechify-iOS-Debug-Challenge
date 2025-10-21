import Combine
import UIKit
import SwiftUI

class LoaderView: UIView {
    var animated: Bool = false {
        didSet {
            if animated {
                startTimer()
            } else {
                stopTimer()
            }
        }
    }

    private(set) var progressSubject = CurrentValueSubject<Float, Never>(0.0)

    private var timer: Timer?
    private let progressLayer = CAShapeLayer()
    private let trackLayer = CAShapeLayer()

    @MainActor deinit {
        timer?.invalidate()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLayers() {
        let lineWidth: CGFloat = 8.0
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.lightGray.cgColor
        trackLayer.lineWidth = lineWidth
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)

        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = UIColor.blue.cgColor
        progressLayer.lineWidth = lineWidth
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 0.0
        layer.addSublayer(progressLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let lineWidth: CGFloat = 8.0
        let radius = min(bounds.width, bounds.height) / 2 - lineWidth
        let centerPoint = CGPoint(x: bounds.midX, y: bounds.midY)
        let circularPath = UIBezierPath(arcCenter: centerPoint, radius: radius, startAngle: -CGFloat.pi / 2, endAngle: 1.5 * CGFloat.pi, clockwise: true)
        trackLayer.path = circularPath.cgPath
        progressLayer.path = circularPath.cgPath
    }

    private func startTimer() {
        // Avoid creating multiple timers
        guard timer == nil else { return }
        // Schedule on the main run loop; selector avoids Sendable closure capture of @MainActor state
        timer = Timer.scheduledTimer(timeInterval: 0.2, target: self, selector: #selector(handleTimerTick(_:)), userInfo: nil, repeats: true)
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    @objc private func handleTimerTick(_ timer: Timer) {
        progressSubject.value += 0.1
        if progressSubject.value > 1.0 {
            progressSubject.value = 0.0
        }
        progressLayer.strokeEnd = CGFloat(progressSubject.value)
    }
}

struct Loader: UIViewRepresentable {
    @Binding var progress: Float
    var animated: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(progress: $progress)
    }

    func makeUIView(context: Context) -> LoaderView {
        let view = LoaderView(frame: .zero)
        view.progressSubject
            .sink { [weak coordinator = context.coordinator] value in
                coordinator?.updateProgress(value)
            }
            .store(in: &context.coordinator.subscriptions)
        view.animated = animated
        return view
    }

    func updateUIView(_ uiView: LoaderView, context: Context) {
        uiView.animated = animated
    }

    class Coordinator: NSObject {
        var progress: Binding<Float>
        var subscriptions = Set<AnyCancellable>()

        init(progress: Binding<Float>) {
            self.progress = progress
        }

        func updateProgress(_ newProgress: Float) {
            self.progress.wrappedValue = newProgress
        }
    }
}
