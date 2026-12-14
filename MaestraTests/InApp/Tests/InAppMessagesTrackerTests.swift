//
//  InAppMessagesTrackerTests.swift
//  MaestraTests
//
//  Created by Akylbek Utekeshev on 01.07.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
@testable import Maestra

@Suite("InAppMessagesTracker tags tests")
final class InAppMessagesTrackerTests {
    private struct DecodedBody: Decodable {
        let inappId: String
        let timeToDisplay: String?
        let tags: [String: String]?
    }

    private let databaseRepository = InAppMessagesTrackerDatabaseRepositoryMock()
    private lazy var tracker = InAppMessagesTracker(databaseRepository: databaseRepository)

    private func decodedBody() -> DecodedBody? {
        guard let event = databaseRepository.createdEvents.first else { return nil }
        return BodyDecoder<DecodedBody>(decodable: event.body)?.body
    }

    private func bodyKeys() -> Set<String>? {
        guard let event = databaseRepository.createdEvents.first,
              let data = event.body.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return Set(object.keys)
    }

    @Test("trackView includes tags", .tags(.inAppTags))
    func trackViewIncludesTags() throws {
        try tracker.trackView(id: "inapp-1", timeToDisplay: "150", tags: ["templateType": "Popup"])
        #expect(decodedBody()?.tags == ["templateType": "Popup"])
    }

    @Test("trackClick includes tags", .tags(.inAppTags))
    func trackClickIncludesTags() throws {
        try tracker.trackClick(id: "inapp-2", tags: ["templateType": "Snackbar"])
        #expect(decodedBody()?.tags == ["templateType": "Snackbar"])
    }

    @Test("trackTargeting includes tags", .tags(.inAppTags))
    func trackTargetingIncludesTags() throws {
        try tracker.trackTargeting(id: "inapp-3", tags: ["templateType": "Modal"])
        #expect(decodedBody()?.tags == ["templateType": "Modal"])
    }

    @Test("trackClick omits tags when nil tags are passed", .tags(.inAppTags))
    func trackClickOmitsNilTags() throws {
        try tracker.trackClick(id: "inapp-4", tags: nil)
        #expect(bodyKeys()?.contains("tags") == false)
    }

}

private final class InAppMessagesTrackerDatabaseRepositoryMock: DatabaseRepositoryProtocol {
    var limit: Int = 0
    var lifeLimitDate: Date?
    var deprecatedLimit: Int = 0
    var onObjectsDidChange: (() -> Void)?
    private(set) var createdEvents: [Event] = []

    func create(event: Event) throws {
        createdEvents.append(event)
    }

    func readEvent(by transactionId: String) throws -> Event? {
        createdEvents.first(where: { $0.transactionId == transactionId })
    }

    func update(event: Event) throws {}
    func delete(event: Event) throws {}
    func query(fetchLimit: Int, retryDeadline: TimeInterval) throws -> [Event] { [] }
    func removeDeprecatedEventsIfNeeded() throws {}
    func countDeprecatedEvents() throws -> Int { 0 }
    func erase() throws { createdEvents.removeAll() }
    func countEvents() throws -> Int { createdEvents.count }
}
