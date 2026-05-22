import SwiftUI

struct ProjectRowView: View {
    let projectUser: ProjectUser

    private var isValidated: Bool { projectUser.validated == true }
    private var mark: String {
        if let m = projectUser.finalMark { return "\(m)/100" }
        return "—"
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isValidated ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(isValidated ? .green : .red)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(projectUser.project.name)
                    .font(.footnote.weight(.medium))
                    .lineLimit(1)
                Text(isValidated ? "Validé" : "Échoué")
                    .font(.caption)
                    .foregroundStyle(isValidated ? .green : .red)
            }

            Spacer()

            Text(mark)
                .font(.footnote.bold())
                .foregroundStyle(isValidated ? .green : .red)
        }
        .padding(.vertical, 4)
    }
}
