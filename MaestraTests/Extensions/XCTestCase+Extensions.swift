//
//  XCTestCase+Extensions.swift
//  MaestraTests
//
//  Created by vailence on 21.06.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation
import XCTest
@testable import Maestra

extension XCTestCase {
    override open func setUp() {
        super.setUp()
        TestConfiguration.configure()
    }
}
