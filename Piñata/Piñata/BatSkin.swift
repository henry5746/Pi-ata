import SwiftUI

enum BatSkin: String, CaseIterable, Identifiable {
    case classic
    case neon
    case candy
    case galaxy
    case metal

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classic: return "Classic"
        case .neon: return "Neon"
        case .candy: return "Candy"
        case .galaxy: return "Galaxy"
        case .metal: return "Metal"
        }
    }
}
