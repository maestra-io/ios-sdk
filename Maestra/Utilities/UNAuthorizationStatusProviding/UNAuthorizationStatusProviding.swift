//
//  UNAuthorizationStatusProviding.swift
//  Maestra
//
//  Created by Maksim Kazachkov on 09.02.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation

protocol UNAuthorizationStatusProviding {
    func getStatus(result: @escaping (Bool) -> Void)
}
