import Foundation

/// The industries supported out of the box by the news widget.
///
/// Add or remap industries by registering custom feeds on `RSSFeedRegistry.shared`.
public enum Industry: String, CaseIterable, Codable, Sendable, Identifiable {
    case technology
    case finance
    case healthcare
    case energy
    case realEstate = "real_estate"
    case retail
    case manufacturing
    case automotive
    case media
    case sports
    case politics
    case science
    case education
    case agriculture
    case travel
    case general

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .technology:    return "Technology"
        case .finance:       return "Finance"
        case .healthcare:    return "Healthcare"
        case .energy:        return "Energy"
        case .realEstate:    return "Real Estate"
        case .retail:        return "Retail"
        case .manufacturing: return "Manufacturing"
        case .automotive:    return "Automotive"
        case .media:         return "Media"
        case .sports:        return "Sports"
        case .politics:      return "Politics"
        case .science:       return "Science"
        case .education:     return "Education"
        case .agriculture:   return "Agriculture"
        case .travel:        return "Travel"
        case .general:       return "General"
        }
    }

    /// SF Symbol used to badge the industry in the widget.
    public var systemIcon: String {
        switch self {
        case .technology:    return "cpu"
        case .finance:       return "chart.line.uptrend.xyaxis"
        case .healthcare:    return "cross.case"
        case .energy:        return "bolt"
        case .realEstate:    return "house"
        case .retail:        return "bag"
        case .manufacturing: return "gearshape.2"
        case .automotive:    return "car"
        case .media:         return "tv"
        case .sports:        return "sportscourt"
        case .politics:      return "building.columns"
        case .science:       return "atom"
        case .education:     return "graduationcap"
        case .agriculture:   return "leaf"
        case .travel:        return "airplane"
        case .general:       return "newspaper"
        }
    }
}
