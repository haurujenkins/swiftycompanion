import Foundation

public struct User: Codable {
    public let id: Int
    public let login: String
    public let email: String
    public let phone: String?
    public let displayName: String
    public let image: UserImage?
    public let wallet: Int
    public let correctionPoint: Int
    public let location: String?
    public let cursusUsers: [CursusUser]
    public let projectsUsers: [ProjectUser]

    public var profileImageURL: URL? {
        guard let link = image?.link else { return nil }
        return URL(string: link)
    }

    public var mainCursus: CursusUser? {
        cursusUsers.first { $0.cursus.slug == "42cursus" } ?? cursusUsers.last
    }

    public enum CodingKeys: String, CodingKey {
        case id, login, email, phone, wallet, location, image
        case displayName      = "displayname"
        case correctionPoint  = "correction_point"
        case cursusUsers      = "cursus_users"
        case projectsUsers    = "projects_users"
    }
}

public struct UserImage: Codable {
    public let link: String?
}

public struct CursusUser: Codable {
    public let grade: String?
    public let level: Double
    public let skills: [Skill]
    public let cursus: Cursus
}

public struct Cursus: Codable {
    public let id: Int
    public let name: String
    public let slug: String
}

public struct Skill: Codable, Identifiable {
    public let id: Int
    public let name: String
    public let level: Double

    public var percentage: Double {
        min((level / 20.0) * 100.0, 100.0)
    }
}

public struct ProjectUser: Codable, Identifiable {
    public let id: Int
    public let finalMark: Int?
    public let status: String
    public let validated: Bool?
    public let project: Project

    public var isFinished: Bool { status == "finished" }

    public enum CodingKeys: String, CodingKey {
        case id, status, project
        case finalMark  = "final_mark"
        case validated  = "validated?"
    }
}

public struct Project: Codable {
    public let id: Int
    public let name: String
    public let slug: String
}
