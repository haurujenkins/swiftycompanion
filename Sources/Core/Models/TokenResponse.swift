import Foundation

public struct TokenResponse: Codable {
    public let accessToken: String
    public let tokenType: String
    public let expiresIn: Int
    public let createdAt: Int

    public var expirationDate: Date {
        Date(timeIntervalSince1970: Double(createdAt + expiresIn))
    }

    public var isExpired: Bool {
        Date() >= expirationDate
    }

    public enum CodingKeys: String, CodingKey {
        case accessToken  = "access_token"
        case tokenType    = "token_type"
        case expiresIn    = "expires_in"
        case createdAt    = "created_at"
    }
}
