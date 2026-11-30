//
//  StubDatabaseLoader.swift
//  Maestra
//
//  Created by Sergei Semko on 9/29/25.
//  Copyright © 2025 Maestra. All rights reserved.
//

import Foundation
import CoreData

final class StubDatabaseLoader: DatabaseLoaderProtocol {
    func loadPersistentContainer() throws -> NSPersistentContainer { throw MBDatabaseError.unableCreateDatabaseModel }
    func makeInMemoryContainer() throws -> NSPersistentContainer { throw MBDatabaseError.unableCreateDatabaseModel }
    func destroy() throws {}
}
