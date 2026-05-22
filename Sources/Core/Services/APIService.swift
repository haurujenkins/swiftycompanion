import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum APIError: LocalizedError {
    case userNotFound
    case networkError(Error)
    case invalidResponse
    case serverError(Int)
    case decodingError(Error)

    public var errorDescription: String? {
        switch self {
        case .userNotFound:          return "Login introuvable."
        case .networkError(let e):   return "Erreur réseau : \(e.localizedDescription)"
        case .invalidResponse:       return "Réponse invalide reçue."
        case .serverError(let code): return "Erreur serveur (code \(code))."
        case .decodingError(let e):  return "Erreur de décodage : \(e.localizedDescription)"
        }
    }
}

public struct APIService {
    public static let shared = APIService()
    private let baseURL = "https://api.intra.42.fr/v2"
    private init() {}

    public func fetchUser(login: String) async throws -> User {
        let token = try await AuthService.shared.validToken()

        guard let url = URL(string: "\(baseURL)/users/\(login.lowercased())") else {
            throw APIError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch http.statusCode {
        case 200:
            break
        case 404:
            throw APIError.userNotFound
        default:
            throw APIError.serverError(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(User.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }
}
