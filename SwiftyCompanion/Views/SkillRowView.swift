import SwiftUI

struct SkillRowView: View {
    let skill: Skill

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(skill.name)
                    .font(.footnote.weight(.medium))
                Spacer()
                Text(String(format: "%.2f", skill.level))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(String(format: "(%.0f%%)", skill.percentage))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.blue.opacity(0.12))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.blue.gradient)
                        .frame(width: geo.size.width * (skill.percentage / 100), height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}
