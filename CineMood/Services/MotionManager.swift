import Foundation
import CoreMotion
import Combine

@MainActor
final class MotionManager: ObservableObject {
    private let motionManager = CMMotionManager()
    @Published var isShaken: Bool = false
    @Published var sensorAvailable: Bool = false
    @Published var currentAcceleration: Double = 0.0

    private var lastShakeDate: Date = .distantPast

    func startMonitoring() {
        sensorAvailable = motionManager.isAccelerometerAvailable
        guard sensorAvailable, !motionManager.isAccelerometerActive else { return }

        motionManager.accelerometerUpdateInterval = 0.1
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self = self, let acceleration = data?.acceleration else { return }

            // Magnitud total de la aceleración (en reposo sobre una mesa vale ~1.0 G)
            let magnitude = sqrt(
                pow(acceleration.x, 2) +
                pow(acceleration.y, 2) +
                pow(acceleration.z, 2)
            )
            self.currentAcceleration = magnitude

            // Umbral de sacudida: > 2.2 G con pausa de 1.2s para evitar disparos dobles
            if magnitude > 2.2 && Date().timeIntervalSince(self.lastShakeDate) > 1.2 {
                self.lastShakeDate = Date()
                self.isShaken = true
            }
        }
    }

    func stopMonitoring() {
        motionManager.stopAccelerometerUpdates()
    }
}
