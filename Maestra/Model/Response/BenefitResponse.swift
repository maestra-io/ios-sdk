//
//  BenefitResponse.swift
//  Maestra
//
//  Created by Mikhail Plotnikov on 28.06.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation

open class BenefitResponse: Codable {
    public let amount: AmountBenefitsResponse?
    public let limit: LimitBenefitsResponse?
}
