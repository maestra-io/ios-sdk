//
//  MaestraEmbeddedBlockViewDelegate.swift
//  Maestra
//
//  Created by vailence on 03.08.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Foundation

/// Receives the outcomes of a ``MaestraEmbeddedBlockView``.
///
/// Calls arrive on the main thread once the block shows the outcome at its new height. The outcome can
/// change during the block's life, so each method can be called more than once. Every method has an
/// empty default implementation.
public protocol MaestraEmbeddedBlockViewDelegate: AnyObject {

    /// The content is shown.
    func maestraEmbeddedBlockViewDidLoad(_ blockView: MaestraEmbeddedBlockView)

    /// The block collapses: the place has nothing to show, or the data its targeting needs could not be
    /// fetched.
    func maestraEmbeddedBlockViewDidBecomeEmpty(_ blockView: MaestraEmbeddedBlockView)

    /// The block failed; it collapses or shows ``MaestraEmbeddedBlockView/errorView``.
    func maestraEmbeddedBlockViewDidFail(_ blockView: MaestraEmbeddedBlockView,
                                         reason: MaestraEmbeddedBlockFailReason)
}

public extension MaestraEmbeddedBlockViewDelegate {

    func maestraEmbeddedBlockViewDidLoad(_ blockView: MaestraEmbeddedBlockView) {}

    func maestraEmbeddedBlockViewDidBecomeEmpty(_ blockView: MaestraEmbeddedBlockView) {}

    func maestraEmbeddedBlockViewDidFail(_ blockView: MaestraEmbeddedBlockView,
                                         reason: MaestraEmbeddedBlockFailReason) {}
}
