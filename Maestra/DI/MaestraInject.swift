//
//  MaestraInject.swift
//  Maestra
//
//  Created by vailence on 21.06.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

protocol ModuleInjecting {
    func inject<Dependency>(_ serviceType: Dependency.Type) -> Dependency?
    func injectOrFail<Dependency>(_ serviceType: Dependency.Type) -> Dependency
}

extension MaestraContainer: ModuleInjecting {
    func inject<Dependency>(_ serviceType: Dependency.Type) -> Dependency? {
        return self.resolve(serviceType)
    }

    func injectOrFail<Dependency>(_ serviceType: Dependency.Type) -> Dependency {
        return self.resolveOrFail(serviceType)
    }
}

enum MaestraInject {
    enum InjectionMode {
        case standard
        case test
    }

    @Locked static var container: MaestraContainer = MaestraInject.buildDefaulContainer()

    @Locked static var mode: InjectionMode = .standard {
        didSet {
            switch mode {
                case .standard:
                    container = MaestraInject.buildDefaulContainer()
                case .test:
                    container = MaestraInject.buildTestContainer()
            }
        }
    }

    fileprivate static func buildDefaulContainer() -> MaestraContainer {
        let container = MaestraContainer()
        return container
            .registerCore()
            .registerUtilitiesServices()
            .registerABTestUtilities()
            .registerReplaceableUtilities()
            .registerInappTools()
            .registerInappPresentation()
            .registerEmbeddedBlocks()
    }

    public static var buildTestContainer: () -> MaestraContainer = {
        let container = MaestraContainer()
        return container
    }
}

var DI: ModuleInjecting {
    return MaestraInject.container
}
