//
//  AmountBenefitsResponse.swift
//  Maestra
//
//  Created by Mikhail Plotnikov on 01.07.2021.
//

import Foundation
import MaestraLogger

open class AmountBenefitsResponse: Codable {
    public let type: AmountBenefitsTypeResponse?
    public let value: Double?
}
