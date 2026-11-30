//
//  ContentElementSize.swift
//  Maestra
//
//  Created by vailence on 04.08.2023.
//  Copyright © 2023 Maestra. All rights reserved.
//

import Foundation

struct ContentElementSizeDTO: Decodable, Equatable {
    let kind: ContentElementSizeKind
    let width: Double?
    let height: Double?
}

struct ContentElementSize: Decodable, Equatable {
    let kind: ContentElementSizeKind
    let width: Double
    let height: Double
}
