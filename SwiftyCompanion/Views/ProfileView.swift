import SwiftUI

struct ProfileView: View {
    let user: User
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                profileHeader
                infoCards
                if let cursus = user.mainCursus {
                    levelSection(cursus: cursus)
                    skillsSection(skills: cursus.skills)
                }
                projectsSection
            }
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(user.login)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
    }

    // MARK: - Header

    private var profileHeader: some View {
        VStack(spacing: 12) {
            AsyncImage(url: user.profileImageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .foregroundStyle(.secondary)
                default:
                    ProgressView()
                }
            }
            .frame(width: 110, height: 110)
            .clipShape(Circle())
            .overlay(Circle().stroke(.blue.opacity(0.4), lineWidth: 3))
            .shadow(radius: 6)

            Text(user.displayName)
                .font(.title2.bold())
            Text(user.login)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let grade = user.mainCursus?.grade {
                Text(grade)
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .clipShape(Capsule())
            }
        }
        .padding(.top, 20)
    }

    // MARK: - Infos

    private var infoCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            infoCell(icon: "envelope.fill",   label: "Email",       value: user.email)
            infoCell(icon: "phone.fill",       label: "Mobile",      value: user.phone ?? "N/A")
            infoCell(icon: "mappin.circle.fill",label: "Location",   value: user.location ?? "Offline")
            infoCell(icon: "creditcard.fill",  label: "Wallet",      value: "\(user.wallet) ₳")
            infoCell(icon: "checkmark.seal.fill", label: "Corrections", value: "\(user.correctionPoint)")
            if let cursus = user.mainCursus {
                infoCell(icon: "chart.bar.fill", label: "Level",     value: String(format: "%.2f", cursus.level))
            }
        }
        .padding(.horizontal)
    }

    private func infoCell(icon: String, label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.footnote.weight(.medium))
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 3, y: 1)
    }

    // MARK: - Level bar

    private func levelSection(cursus: CursusUser) -> some View {
        sectionCard(title: "Niveau — \(cursus.cursus.name)") {
            VStack(spacing: 6) {
                HStack {
                    Text(String(format: "%.2f", cursus.level))
                        .font(.headline)
                    Spacer()
                    Text("\(Int((cursus.level.truncatingRemainder(dividingBy: 1)) * 100))%")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(.blue.opacity(0.15))
                            .frame(height: 12)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(.blue)
                            .frame(width: geo.size.width * (cursus.level.truncatingRemainder(dividingBy: 1)), height: 12)
                    }
                }
                .frame(height: 12)
            }
        }
    }

    // MARK: - Skills

    private func skillsSection(skills: [Skill]) -> some View {
        sectionCard(title: "Compétences") {
            if skills.isEmpty {
                Text("Aucune compétence enregistrée.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 10) {
                    ForEach(skills.sorted { $0.level > $1.level }) { skill in
                        SkillRowView(skill: skill)
                    }
                }
            }
        }
    }

    // MARK: - Projects

    private var projectsSection: some View {
        let finished = user.projectsUsers.filter { $0.isFinished }
        return sectionCard(title: "Projets (\(finished.count))") {
            if finished.isEmpty {
                Text("Aucun projet terminé.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(finished.sorted { ($0.finalMark ?? 0) > ($1.finalMark ?? 0) }) { proj in
                        ProjectRowView(projectUser: proj)
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        .padding(.horizontal)
    }
}
