//
//  ConfettiView.swift
//  MOVIQ
//
//  Created by Mac Mini 5 on 11/23/25.
//



import SwiftUI
import Lottie

struct ConfettiView: UIViewRepresentable {
    let filename: String
    var speed: CGFloat = 1.0

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        let animationView = LottieAnimationView(name: filename)

        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = .playOnce          // Confetti should NEVER loop
        animationView.animationSpeed = speed

        animationView.play()

        animationView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(animationView)

        NSLayoutConstraint.activate([
            animationView.topAnchor.constraint(equalTo: container.topAnchor),
            animationView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            animationView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            animationView.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}
