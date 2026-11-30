//
//  MockSessionManager.swift
//  MaestraTests
//
//  Created by Egor Kitseliuk on 22.03.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation
@testable import Maestra

class MockSessionManager: SessionManager {

    public var _isActiveNow: Bool = false
    var isActiveNow: Bool { return _isActiveNow }

    var sessionHandler: ((Bool) -> Void)? = { _ in }

    func trackDirect() {}

    func trackForeground() { }
}
