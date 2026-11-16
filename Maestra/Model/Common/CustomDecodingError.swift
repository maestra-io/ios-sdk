//
//  CustomDecodingError.swift
//  Maestra
//
//  Created by vailence on 10.08.2023.
//  Copyright © 2023 Maestra. All rights reserved.
//

import Foundation

enum CustomDecodingError: Error {
    case decodingError(String)
    case unknownType(String)
}
