//
//  InjectABTestUtilities.swift
//  Maestra
//
//  Created by vailence on 21.06.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation

extension MaestraContainer {
    func registerABTestUtilities() -> Self {
        register(ABTestDeviceMixer.self, scope: .transient) {
            ABTestDeviceMixer()
        }

        register(ABTestVariantsValidator.self, scope: .transient) {
            ABTestVariantsValidator()
        }

        register(ABTestValidator.self, scope: .transient) {
            let sdkVersionValidator = DI.injectOrFail(SDKVersionValidator.self)
            let abTestVariantValidator = DI.injectOrFail(ABTestVariantsValidator.self)
            return ABTestValidator(sdkVersionValidator: sdkVersionValidator, variantsValidator: abTestVariantValidator)
        }

        return self
    }
}
