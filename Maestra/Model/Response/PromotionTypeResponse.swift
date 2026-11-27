//
//  PromotionTypeResponse.swift
//  Maestra
//
//  Created by lbr on 08.06.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

public enum PromotionTypeResponse: String, UnknownCodable {
    case `internal`, external, unknown

    // The backend still sends the former brand name for some projects; "maestra" is a defensive alias.
    public init(from decoder: Decoder) throws {
        let rawValue = try? decoder.singleValueContainer().decode(String.self)
        switch rawValue {
        case "mindbox", "maestra":
            self = .internal
        default:
            self = rawValue.flatMap(Self.init(rawValue:)) ?? .unknown
        }
    }
}
