//
//  MaestraPushNotificationTests.swift
//  MaestraNotificationsTests
//
//  Created by Sergei Semko on 6/16/26.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
@testable import MaestraNotifications

@Suite("MaestraPushNotification public API", .tags(.notifications, .pushParsing))
struct MaestraPushNotificationTests {

    let service = MaestraNotificationService()

    // MARK: - isMaestraPush

    @Test("isMaestraPush is true for a current-format Maestra push")
    func isMaestraPushTrueForCurrent() {
        #expect(service.isMaestraPush(userInfo: NotificationTestFixtures.currentFormatUserInfo()))
    }

    @Test("isMaestraPush is true for a legacy-format Maestra push")
    func isMaestraPushTrueForLegacy() {
        #expect(service.isMaestraPush(userInfo: NotificationTestFixtures.legacyFormatUserInfo()))
    }

    @Test("isMaestraPush is false for a non-Maestra push")
    func isMaestraPushFalseForPlain() {
        #expect(!service.isMaestraPush(userInfo: ["aps": ["alert": ["body": "plain"]]]))
    }

    @Test("isMaestraPush is false when no validator is configured")
    func isMaestraPushFalseWithoutValidator() {
        service.pushValidator = nil
        #expect(!service.isMaestraPush(userInfo: NotificationTestFixtures.currentFormatUserInfo()))
    }

    // MARK: - getMaestraPushData

    @Test("getMaestraPushData returns parsed data for a Maestra push")
    func getMaestraPushDataReturnsModel() throws {
        let data = try #require(service.getMaestraPushData(userInfo: NotificationTestFixtures.currentFormatUserInfo()))
        #expect(data.clickUrl == NotificationTestFixtures.clickUrl)
        #expect(data.uniqueKey == NotificationTestFixtures.uniqueKey)
        #expect(data.aps?.alert?.body == "Test description")
    }

    @Test("getMaestraPushData returns nil for a non-Maestra push")
    func getMaestraPushDataNilForPlain() {
        #expect(service.getMaestraPushData(userInfo: ["aps": ["alert": ["body": "plain"]]]) == nil)
    }

    // MARK: - MaestraPushNotification Codable

    @Test("MaestraPushNotification decodes nested aps keys with custom coding keys")
    func maestraPushNotificationDecodes() throws {
        let json = """
        {
          "aps": {
            "alert": { "title": "T", "body": "B" },
            "sound": "default",
            "mutable-content": 1,
            "content-available": 1
          },
          "clickUrl": "https://example.com",
          "imageUrl": "https://img",
          "payload": "p",
          "uniqueKey": "uk",
          "buttons": [ { "text": "ok", "url": "https://a", "uniqueKey": "bk" } ]
        }
        """
        let model = try JSONDecoder().decode(MaestraPushNotification.self, from: Data(json.utf8))
        #expect(model.clickUrl == "https://example.com")
        #expect(model.imageUrl == "https://img")
        #expect(model.payload == "p")
        #expect(model.uniqueKey == "uk")
        #expect(model.aps?.alert?.title == "T")
        #expect(model.aps?.alert?.body == "B")
        #expect(model.aps?.sound == "default")
        #expect(model.aps?.mutableContent == 1)
        #expect(model.aps?.contentAvailable == 1)
        #expect(model.buttons?.count == 1)
        #expect(model.buttons?.first?.text == "ok")
        #expect(model.buttons?.first?.url == "https://a")
        #expect(model.buttons?.first?.uniqueKey == "bk")
    }

    @Test("MaestraPushNotification tolerates absent optional fields")
    func maestraPushNotificationDecodesMinimal() throws {
        let model = try JSONDecoder().decode(MaestraPushNotification.self, from: Data("{}".utf8))
        #expect(model.aps == nil)
        #expect(model.clickUrl == nil)
        #expect(model.buttons == nil)
    }
}
