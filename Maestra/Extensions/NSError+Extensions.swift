//
//  NSError+Extensions.swift
//  Maestra
//
//  Created by Akylbek Utekeshev on 03.03.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Foundation

extension NSError {
    var isNetworkOrTimeoutError: Bool {
        domain == NSURLErrorDomain && [
            NSURLErrorTimedOut,
            NSURLErrorNotConnectedToInternet,
            NSURLErrorNetworkConnectionLost,
            NSURLErrorDataNotAllowed,
            NSURLErrorCannotConnectToHost,
            NSURLErrorDNSLookupFailed
        ].contains(code)
    }
}
