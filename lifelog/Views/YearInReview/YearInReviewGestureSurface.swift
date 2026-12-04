import SwiftUI
import UIKit

/// Behind the slide content, so buttons own their touches and the scroll view keeps its vertical pan.
struct YearInReviewGestureSurface: UIViewRepresentable {
    let tap: (CGFloat, CGFloat) -> Void
    let swipe: (Int) -> Void
    let hold: (Bool) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIView {
        let surface = UIView()
        let handler = context.coordinator
        let longPress = UILongPressGestureRecognizer(target: handler, action: #selector(Coordinator.held))
        longPress.minimumPressDuration = 0.18
        longPress.allowableMovement = 12
        surface.addGestureRecognizer(longPress)

        let tap = UITapGestureRecognizer(target: handler, action: #selector(Coordinator.tapped))
        tap.delegate = handler
        tap.require(toFail: longPress)
        surface.addGestureRecognizer(tap)
        for direction in [UISwipeGestureRecognizer.Direction.left, .right] {
            let swipe = UISwipeGestureRecognizer(target: handler, action: #selector(Coordinator.swiped))
            swipe.direction = direction
            swipe.delegate = handler
            swipe.require(toFail: longPress)
            tap.require(toFail: swipe)
            surface.addGestureRecognizer(swipe)
        }
        return surface
    }

    func updateUIView(_ uiView: UIView, context: Context) { context.coordinator.parent = self }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var parent: YearInReviewGestureSurface
        private var tapAtTouchDown: ((CGFloat, CGFloat) -> Void)?
        private var swipeAtTouchDown: ((Int) -> Void)?

        init(_ parent: YearInReviewGestureSurface) { self.parent = parent }

        @objc func tapped(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view else { return }
            tapAtTouchDown?(gesture.location(in: view).x, view.bounds.width)
        }

        @objc func swiped(_ gesture: UISwipeGestureRecognizer) {
            swipeAtTouchDown?(gesture.direction == .left ? 1 : -1)
        }

        @objc func held(_ gesture: UILongPressGestureRecognizer) {
            switch gesture.state {
            case .began: parent.hold(true)
            case .ended, .cancelled, .failed: parent.hold(false)
            default: break
            }
        }

        func gestureRecognizer(_ gesture: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard touch.view === gesture.view else { return false }
            // A gesture can finish after a report arrives or the page advances.
            if gesture is UITapGestureRecognizer { tapAtTouchDown = parent.tap }
            if gesture is UISwipeGestureRecognizer { swipeAtTouchDown = parent.swipe }
            return true
        }

        func gestureRecognizer(_ gesture: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            other is UIPanGestureRecognizer
        }
    }
}
