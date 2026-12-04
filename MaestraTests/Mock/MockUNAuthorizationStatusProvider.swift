//
//  MockUNAuthorizationStatusProvider.swift
//  MaestraTests
//
//  Created by Maksim Kazachkov on 09.02.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import UserNotifications
@testable import Maestra

final class MockUNAuthorizationStatusProvider: UNAuthorizationStatusProviding {

    func getStatus(result: @escaping (Bool) -> Void) {
        result(status.rawValue == UNAuthorizationStatus.authorized.rawValue)
    }

    private let status: UNAuthorizationStatus

    init(status: UNAuthorizationStatus) {
        self.status = status
    }
}

final class CyclicUNAuthorizationStatusProvider: UNAuthorizationStatusProviding {
    private let sequence: [UNAuthorizationStatus]
    private var index = 0

    init(sequence: [UNAuthorizationStatus]) {
        precondition(!sequence.isEmpty, "Sequence must not be empty")
        self.sequence = sequence
    }

    func getStatus(result: @escaping (Bool) -> Void) {
        let current = sequence[index % sequence.count]
        index += 1

        var granted: [UNAuthorizationStatus] = [.authorized]
        if #available(iOS 12.0, *) { granted.append(.provisional) }
        result(granted.contains(current))
    }
}

// The real provider asks the system for camera, microphone, photo and location status synchronously on main,
// and the first ask in a process waits for those services to answer. On CI that wait reached a minute and timed
// out the first test whose page reported ready, so tests answer without the system.
final class MockPermissionProvider: PermissionProvider {

    private let notificationStatus: UNAuthorizationStatusProviding

    init(notificationStatus: UNAuthorizationStatusProviding) {
        self.notificationStatus = notificationStatus
    }

    func getCameraPermissionStatus() -> PermissionStatus {
        PermissionStatus(status: .notDetermined)
    }

    func getMicrophonePermissionStatus() -> PermissionStatus {
        PermissionStatus(status: .notDetermined)
    }

    func getPhotoLibraryPermissionStatus() -> PermissionStatus {
        PermissionStatus(status: .notDetermined)
    }

    func getLocationPermissionStatus() -> PermissionStatus {
        PermissionStatus(status: .notDetermined)
    }

    func getGrantedPermissions(_ completion: @escaping ([String: PermissionStatus]) -> Void) {
        notificationStatus.getStatus { isGranted in
            let granted = isGranted ? ["notifications": PermissionStatus(status: .granted)] : [:]
            DispatchQueue.main.async { completion(granted) }
        }
    }
}
