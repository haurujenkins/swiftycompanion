import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Core

// --- Login depuis l'argument CLI ou stdin ---
let login: String
if CommandLine.arguments.count > 1 {
    login = CommandLine.arguments[1]
} else {
    print("Entrez un login 42 : ", terminator: "")
    fflush(stdout)
    login = readLine()?.trimmingCharacters(in: .whitespaces) ?? ""
}

guard !login.isEmpty else {
    fputs("Erreur : login vide.\n", stderr)
    exit(1)
}

// --- Exécution asynchrone ---
let semaphore = DispatchSemaphore(value: 0)
var exitCode: Int32 = 0

Task {
    do {
        print("Recherche de « \(login) »…")
        let user = try await APIService.shared.fetchUser(login: login)
        printUser(user)
    } catch {
        fputs("Erreur : \(error.localizedDescription)\n", stderr)
        exitCode = 1
    }
    semaphore.signal()
}

semaphore.wait()
exit(exitCode)

// --- Affichage ---
func printUser(_ user: User) {
    let sep = String(repeating: "─", count: 50)
    print("\n\(sep)")
    print("  \(user.displayName)  (@\(user.login))")
    print(sep)
    print("  Email       : \(user.email)")
    if let phone = user.phone, !phone.isEmpty, phone != "hidden" {
        print("  Téléphone   : \(phone)")
    }
    print("  Wallet      : \(user.wallet) ₳")
    print("  Corrections : \(user.correctionPoint)")
    if let loc = user.location {
        print("  Localisation: \(loc)")
    }

    if let cursus = user.mainCursus {
        print("\n  [\(cursus.cursus.name)]")
        print(String(format: "  Niveau : %.2f", cursus.level))
        if let grade = cursus.grade {
            print("  Grade  : \(grade)")
        }

        if !cursus.skills.isEmpty {
            print("\n  Compétences :")
            let sorted = cursus.skills.sorted { $0.level > $1.level }
            for skill in sorted.prefix(10) {
                let name = skill.name.padding(toLength: 28, withPad: " ", startingAt: 0)
                let bar  = String(repeating: "█", count: max(1, Int(skill.level)))
                print(String(format: "    %@ %5.2f  %@", name, skill.level, bar))
            }
        }
    }

    let finished = user.projectsUsers.filter { $0.isFinished }
    if !finished.isEmpty {
        print("\n  Projets terminés (\(finished.count)) :")
        let sorted = finished.sorted { ($0.finalMark ?? 0) > ($1.finalMark ?? 0) }
        for proj in sorted.prefix(15) {
            let mark      = proj.finalMark.map { "\($0)" } ?? "—"
            let validated = proj.validated == true ? "✓" : "✗"
            let name      = proj.project.name.padding(toLength: 32, withPad: " ", startingAt: 0)
            print("    \(validated) \(name) \(mark)")
        }
    }
    print(sep)
}
