//
//  MainViewModel.swift
//  Example
//
//  Created by Dmitry Erofeev on 29.03.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation
import Maestra
import Observation

@Observable final class MainViewModel {
    
    var SDKVersion: String = ""
    var deviceUUID: String = ""
    var APNSToken: String = ""
    
    // https://developers.maestra.io/docs/ios-sdk-methods
    func setupData() {
        self.SDKVersion = Maestra.shared.sdkVersion
        Maestra.shared.getDeviceUUID { deviceUUID in
            DispatchQueue.main.async {
                self.deviceUUID = deviceUUID
            }
        }
        Maestra.shared.getAPNSToken { APNSToken in
            DispatchQueue.main.async {
                self.APNSToken = APNSToken
            }
        }
        ChooseInAppMessagesDelegate.shared.select(chooseInappMessageDelegate: .InAppMessagesDelegate)
    }
    
    // https://help.maestra.io/mobile-app-personalization/how-to-display-an-in-app-anywhere-in-the-app
    func showInAppWithExecuteSyncOperation () {
        let json = """
        { "viewProduct":
            { "product":
                { "ids":
                    { "website": "1" }
                }
            }
        }
        """
        Maestra.shared.executeSyncOperation(operationSystemName: "APIMethodForReleaseExampleIos", json: json) { result in
            switch result {
            case .success(let success):
                Maestra.logger.log(level: .info, message: "\(success)")
            case .failure(let error):
                Maestra.logger.log(level: .error, message: "\(error)")
            }
        }
    }
    
    // https://help.maestra.io/mobile-app-personalization/how-to-display-an-in-app-anywhere-in-the-app
    func showInAppWithExecuteAsyncOperation () {
        let json = """
        { "viewProduct":
            { "product":
                { "ids":
                    { "website": "2" }
                }
            }
        }
        """
        Maestra.shared.executeAsyncOperation(operationSystemName: "APIMethodForReleaseExampleIos", json: json)
    }
}
