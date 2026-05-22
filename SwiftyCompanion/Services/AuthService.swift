import Foundation

enum AuthError: LocalizedError {
    case missingCredentials
    case invalidResponse
    case serverError(Int)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .missingCredentials: return "Identifiants API manquants dans la configuration."
        case .invalidResponse:   return "Réponse invalide du serveur d'authentification."
        case .serverError(let code): return "Erreur serveur OAuth2 (code \(code))."
        case .decodingError:     return "Impossible de décoder la réponse du token."
        }
    }
}

actor AuthService {
    static let shared = AuthService()

    private let tokenURL = URL(string: "https://api.intra.42.fr/oauth/token")!
    private var cachedToken: TokenResponse?

    private var clientID: String {
        Bundle.main.infoDictionary?["API_CLIENT_ID"] as? String ?? ""
    }

    private var clientSecret: String {
        Bundle.main.infoDictionary?["API_CLIENT_SECRET"] as? String ?? ""
    }

    private init() {}

    func validToken() async throws -> String {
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
