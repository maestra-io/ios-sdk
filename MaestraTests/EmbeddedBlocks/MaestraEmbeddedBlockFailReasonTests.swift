//
//  MaestraEmbeddedBlockFailReasonTests.swift
//  MaestraTests
//
//  Created by vailence on 21.09.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
@testable import Maestra

@Suite("Embedded block fail reason", .tags(.embeddedBlocks))
struct MaestraEmbeddedBlockFailReasonTests {

    @Test("Every analytics code maps to exactly one host-facing reason",
          arguments: [(InAppShowFailureReason.waitBudgetExceeded, MaestraEmbeddedBlockFailReason.networkError),
                      (.webviewLoadFailed, .networkError),
                      (.presentationFailed, .internalError),
                      (.webviewPresentationFailed, .internalError),
                      (.unknownError, .internalError),
                      (.customerSegmentRequestFailed, .internalError),
                      (.geoRequestFailed, .internalError),
                      (.productSegmentRequestFailed, .internalError),
                      (.imageDownloadFailed, .internalError)])
    func everyCodeHasAReason(code: InAppShowFailureReason, reason: MaestraEmbeddedBlockFailReason) {
        #expect(MaestraEmbeddedBlockFailReason(code) == reason)
    }

    @Test("The two reasons are distinct and spelled as Android spells them")
    func reasonsAreDistinct() {
        let reasons: [MaestraEmbeddedBlockFailReason] = [.networkError, .internalError]

        #expect(Set(reasons).count == 2)
        #expect(reasons.map(\.rawValue) == ["networkError", "internalError"])
    }

    @Test("description is the raw value")
    func descriptionIsTheRawValue() {
        for reason in [MaestraEmbeddedBlockFailReason.networkError, .internalError] {
            #expect(reason.description == reason.rawValue)
        }
    }

    @Test("An unknown reason round-trips through its raw value")
    func unknownReasonRoundTrips() {
        let future = MaestraEmbeddedBlockFailReason(rawValue: "somethingNew")

        #expect(future.rawValue == "somethingNew")
        #expect(future != .internalError)
    }
}
