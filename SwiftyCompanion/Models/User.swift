import Foundation

struct User: Codable {
    let id: Int
    let login: String
    let email: String
    let phone: String?
    let displayName: String
    let image: UserImage?
    let wallet: Int
    let correctionPoint: Int
    let location: String?
    let cursusUsers: [CursusUser]
    let projectsUsers: [ProjectUser]

    var profileImageURL: URL? {
        guard let link = image?.link else { return nil }
        return URL(string: link)
    }

    var mainCursus: CursusUser? {
        cursusUsers.first { $0.cursus.slug == "42cursus" } ?? cursusUsers.last
    }

    enum CodingKeys: String, CodingKey {
        case id, login, email, phone, wallet, location, image
        case displayName      = "displayname"
        case correctionPoint  = "correction_point"
        case cursusUsers      = "cursus_users"
        case projectsUsers    = "projects_users"
    }
}

struct UserImage: Codable {
    let link: String?
}

struct CursusUser: Codable {
    let grade: String?
    let level: Double
    let skills: [Skill]
    let cursus: Cursus
}

struct Cursus: Codable {
    let id: Int
    let name: String
    let slug: String
}

struct Skill: Codable, Identifiable {
    let id: Int
    let name: String
    let level: Double

    var percentage: Double {
        min((level / 20.0) * 100.0, 100.0)
    }
}

struct ProjectUser: Codable, Identifiable {
    let id: Int
    let finalMark: Int?
    let status: String
    let validated: Bool?
    let project: Project

    var isFinished: Bool { status == "finished" }

    enum CodingKeys: String, CodingKey {
        case id, status, project
        case finalMark  = "final_mark"
        case validated  = "validated?"
    }
}

struct Project: Codable {
    let id: Int
    let name: String
    let slug: String
}
