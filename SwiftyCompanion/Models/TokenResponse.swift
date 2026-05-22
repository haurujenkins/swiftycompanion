import Foundation

struct TokenResponse: Codable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let createdAt: Int

    var expirationDate: Date {
        Date(timeIntervalSince1970: Double(createdAt + expiresIn))
    }

    var isExpired: Bool {
        Date() >= expirationDate
    }

    enum CodingKeys: String, CodingKey {
        case accessToken  = "access_token"
        case tokenType    = "token_type"
        case expiresIn    = "expires_in"
        case createdAt    = "created_at"
    }
}
