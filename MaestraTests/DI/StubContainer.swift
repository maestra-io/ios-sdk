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
        MaestraInject.buildTestContainer = {
            let container = MaestraContainer()
            return container
                .registerCore()
                .registerUtilitiesServices()
                .registerABTestUtilities()
                .registerInappTools()
                .registerInappPresentation()
                .registerEmbeddedBlocks()
                .registerMocks()
        }

        MaestraInject.mode = .test
    }
}
