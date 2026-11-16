//
//  TransparentViewTests.swift
//  MaestraTests
//
//  Created by Akylbek Utekeshev on 05.03.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
@testable import Maestra

@Suite("TransparentView timeout configuration tests")
struct TransparentViewTests {

    @Test("WebView timeout constant equals 7 seconds", .tags(.webView))
    func webViewTimeoutIsSevenSeconds() {
        #expect(Constants.WebView.timeoutSeconds == 7)
    }
}
