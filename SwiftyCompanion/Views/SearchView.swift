import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 40) {
                    Spacer()

                    // Logo / Titre
                    VStack(spacing: 12) {
                        Image(systemName: "person.crop.circle.badge.magnifyingglass")
                            .font(.system(size: 72))
                            .foregroundStyle(.blue)
                        Text("Swifty Companion")
                            .font(.largeTitle.bold())
                        Text("Recherche un étudiant 42")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Champ de saisie + bouton
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(.secondary)
                            TextField("Login 42 (ex: lpr)", text: $viewModel.loginInput)
                                .autocorrectionDisabled()
                                .autocapitalization(.none)
                                .textInputAutocapitalization(.never)
                                .submitLabel(.search)
                                .onSubmit {
                                    Task { await viewModel.searchUser() }
                                }
                        }
                        .padding()
                        .background(.background)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                        .padding(.horizontal)

                        Button {
                            Task { await viewModel.searchUser() }
                        } label: {
                            Group {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Rechercher")
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.isLoading || viewModel.loginInput.trimmingCharacters(in: .whitespaces).isEmpty)
                        .padding(.horizontal)
                    }

                    // Message d'erreur
                    if let error = viewModel.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                            Text(error)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.orange.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .padding(.horizontal)
                    }

                    Spacer()
                }
            }
            .navigationDestination(isPresented: $viewModel.navigateToProfile) {
                if let user = viewModel.foundUser {
                    ProfileView(user: user)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    SearchView()
}
