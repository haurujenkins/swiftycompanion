import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum AuthError: LocalizedError {
    case missingCredentials
    case invalidResponse
    case serverError(Int)
    case decodingError

    public var errorDescription: String? {
        switch self {
        case .missingCredentials: return "Credentials manquants. Définissez CLIENT_ID et CLIENT_SECRET en variables d'environnement."
        case .invalidResponse:   return "Réponse invalide du serveur d'authentification."
        case .serverError(let code): return "Erreur serveur OAuth2 (code \(code))."
        case .decodingError:     return "Impossible de décoder la réponse du token."
        }
    }
}

public actor AuthService {
    public static let shared = AuthService()

    private let tokenURL = URL(string: "https://api.intra.42.fr/oauth/token")!
    private var cachedToken: TokenResponse?

    // Lit CLIENT_ID / CLIENT_SECRET depuis les variables d'environnement
    // (compatibles Linux, Docker et iOS via xcconfig)
    private var clientID: String {
        ProcessInfo.processInfo.environment["CLIENT_ID"] ?? ""
    }

    private var clientSecret: String {
        ProcessInfo.processInfo.environment["CLIENT_SECRET"] ?? ""
    }

    private init() {}

    public func validToken() async throws -> String {
        if let token = cachedToken, !token.isExpired {
            return token.accessToken
        }
        let token = try await fetchNewToken()
        cachedToken = token
        return token.accessToken
    }

    private func fetchNewToken() async throws -> TokenResponse {
        guard !clientID.isEmpty, !clientSecret.isEmpty else {
            throw AuthError.missingCredentials
        }

        var request = URLRequest(url: tokenURL)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = "grant_type=client_credentials&client_id=\(clientID)&client_secret=\(clientSecret)"
        request.httpBody = body.data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw AuthError.invalidResponse
        }
        guard http.statusCode == 200 else {
            throw AuthError.serverError(http.statusCode)
        }

        let decoder = JSONDecoder()
        guard let token = try? decoder.decode(TokenResponse.self, from: data) else {
            throw AuthError.decodingError
        }
        return token
    }
}
