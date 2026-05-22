import SwiftUI

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var loginInput: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var foundUser: User? = nil
    @Published var navigateToProfile: Bool = false

    func searchUser() async {
        let login = loginInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !login.isEmpty else {
            errorMessage = "Veuillez entrer un login."
            return
        }

        isLoading = true
        errorMessage = nil
        foundUser = nil

        do {
            let user = try await APIService.shared.fetchUser(login: login)
            foundUser = user
            navigateToProfile = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
