//
//  Promocode.swift
//  Maestra
//
//  Created by Mikhail Plotnikov on 06.05.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation

open class PromoCodeRequest: Encodable {
    public var availableFromDateTimeUtc: DateTime?
    public var availableTillDateTimeUtc: DateTime?
    public var ids: IDS?

    public init(
        availableFromDateTimeUtc: DateTime? = nil,
        availableTillDateTimeUtc: DateTime? = nil,
        ids: IDS? = nil
    ) {
        self.availableFromDateTimeUtc = availableFromDateTimeUtc
        self.availableTillDateTimeUtc = availableTillDateTimeUtc
        self.ids = ids
    }
}
