//
//  EmbeddedBlockState.swift
//  Maestra
//
//  Created by vailence on 03.08.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

enum EmbeddedBlockState: Equatable {

    case loading

    case ready

    case failed(MaestraEmbeddedBlockFailReason)

    case empty

    case uncheckable

    var isFailed: Bool {
        if case .failed = self { return true }
        return false
    }
}
