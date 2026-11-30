//
//  AmountBenefisTypeResponse.swift
//  Maestra
//
//  Created by Mikhail Plotnikov on 01.07.2021.
//

import Foundation
import MaestraLogger

public enum AmountBenefitsTypeResponse: String, UnknownCodable {
    case price = "Price"
    case percent = "Percent"
    case absolute = "Absolute"
    case unknown
}
