import XCTest
@testable import Core

final class UserTests: XCTestCase {

    // MARK: - TokenResponse

    func testTokenResponseDecoding() throws {
        let json = """
        {
            "access_token": "abc123",
            "token_type": "bearer",
            "expires_in": 7200,
            "created_at": 9999999999
        }
        """.data(using: .utf8)!

        let token = try JSONDecoder().decode(TokenResponse.self, from: json)
        XCTAssertEqual(token.accessToken, "abc123")
        XCTAssertEqual(token.tokenType, "bearer")
        XCTAssertEqual(token.expiresIn, 7200)
        XCTAssertFalse(token.isExpired)
    }

    func testTokenResponseExpired() throws {
        let json = """
        {
            "access_token": "old",
            "token_type": "bearer",
            "expires_in": 1,
            "created_at": 0
        }
        """.data(using: .utf8)!

        let token = try JSONDecoder().decode(TokenResponse.self, from: json)
        XCTAssertTrue(token.isExpired)
    }

    // MARK: - User

    func testUserDecoding() throws {
        let json = """
        {
            "id": 42,
            "login": "jdoe",
            "email": "jdoe@student.42.fr",
            "phone": null,
            "displayname": "John Doe",
            "image": {"link": "https://cdn.intra.42.fr/jdoe.jpg"},
            "wallet": 100,
            "correction_point": 7,
            "location": "z1r1s1",
            "cursus_users": [
                {
                    "grade": "Member",
                    "level": 5.42,
                    "skills": [
                        {"id": 1, "name": "Algorithms", "level": 8.0},
                        {"id": 2, "name": "Unix", "level": 6.0}
                    ],
                    "cursus": {"id": 21, "name": "42cursus", "slug": "42cursus"}
                }
            ],
            "projects_users": [
                {
                    "id": 1,
                    "final_mark": 100,
                    "status": "finished",
                    "validated?": true,
                    "project": {"id": 10, "name": "libft", "slug": "libft"}
                }
            ]
        }
        """.data(using: .utf8)!

        let user = try JSONDecoder().decode(User.self, from: json)
        XCTAssertEqual(user.login, "jdoe")
        XCTAssertEqual(user.displayName, "John Doe")
        XCTAssertEqual(user.wallet, 100)
        XCTAssertEqual(user.correctionPoint, 7)
        XCTAssertEqual(user.location, "z1r1s1")
        XCTAssertNotNil(user.profileImageURL)

        let cursus = try XCTUnwrap(user.mainCursus)
        XCTAssertEqual(cursus.cursus.slug, "42cursus")
        XCTAssertEqual(cursus.level, 5.42, accuracy: 0.001)
        XCTAssertEqual(cursus.skills.count, 2)

        let project = try XCTUnwrap(user.projectsUsers.first)
        XCTAssertTrue(project.isFinished)
        XCTAssertEqual(project.finalMark, 100)
        XCTAssertEqual(project.validated, true)
    }

    func testSkillPercentageCap() {
        let overLevel = Skill(id: 1, name: "Test", level: 25.0)
        XCTAssertEqual(overLevel.percentage, 100.0)

        let normal = Skill(id: 2, name: "Test", level: 10.0)
        XCTAssertEqual(normal.percentage, 50.0, accuracy: 0.001)
    }
}
