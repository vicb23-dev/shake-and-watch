import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case morado = "Morado"
    case cian = "Cian"
    case dorado = "Dorado"
    case esmeralda = "Esmeralda"
    case rojo = "Rojo"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .morado: return .purple
        case .cian: return .cyan
        case .dorado: return .orange
        case .esmeralda: return .mint
        case .rojo: return .red
        }
    }

    static func current(from rawValue: String) -> Color {
        (AppTheme(rawValue: rawValue) ?? .morado).color
    }
}
