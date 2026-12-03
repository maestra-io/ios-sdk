//
//  MaestraPersistentContainer.swift
//  Maestra
//
//  Created by Maksim Kazachkov on 29.03.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import CoreData

public class MaestraPersistentContainer: NSPersistentContainer, @unchecked Sendable {

    @Locked public static var applicationGroupIdentifier: String?

    override public class func defaultDirectoryURL() -> URL {
        guard let applicationGroupIdentifier = applicationGroupIdentifier else {
            return super.defaultDirectoryURL()
        }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: applicationGroupIdentifier) ?? super.defaultDirectoryURL()
    }
}
