//
//  InAppTagsGating.swift
//  Maestra
//
//  Created by Akylbek Utekeshev on 01.07.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Foundation

enum InAppTagsGating {
    /// Tags to attach to in-app operations: the in-app's tags when non-empty, otherwise `nil`
    /// (so the encoder omits the `tags` key).
    static func gatedTags(_ tags: [String: String]?) -> [String: String]? {
        guard let tags, !tags.isEmpty else { return nil }
        return tags
    }
}
