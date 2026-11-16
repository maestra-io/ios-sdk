//
//  StubContainer.swift
//  MaestraTests
//
//  Created by vailence on 21.06.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation
@testable import Maestra

enum TestConfiguration {
    static func configure() {
        MBInject.buildTestContainer = {
            let container = MBContainer()
            return container
                .registerCore()
                .registerUtilitiesServices()
                .registerABTestUtilities()
                .registerInappTools()
                .registerInappPresentation()
                .registerEmbeddedBlocks()
                .registerMocks()
        }

        MBInject.mode = .test
    }
}
