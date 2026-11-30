//
//  CustomerSegmentsAPI.swift
//  Maestra
//
//  Created by Maksim Kazakov on 13.09.2022.
//  Copyright © 2022 Mikhail Barilov. All rights reserved.
//

import Foundation

struct CustomerSegmentsAPI {
    var fetchSegments: (_ segmentationCheckRequest: SegmentationCheckRequest, _ completion: @escaping (Result<SegmentationCheckResponse, MaestraError>) -> Void) -> Void
    var fetchProductSegments: (_ segmentationCheckRequest: InAppProductSegmentRequest, _ completion: @escaping (Result<InAppProductSegmentResponse, MaestraError>) -> Void) -> Void
}

extension CustomerSegmentsAPI {
    static let live = CustomerSegmentsAPI(
        fetchSegments: { segmentationCheckRequest, completion in
            Maestra.shared.executeSyncOperation(
                operationSystemName: "Tracker.CheckCustomerSegments",
                operationBody: segmentationCheckRequest,
                customResponseType: SegmentationCheckResponse.self,
                completion: { result in
                    completion(result)
                }
            )
        }, fetchProductSegments: { segmentationCheckRequest, completion in
            Maestra.shared.executeSyncOperation(
                operationSystemName: "Tracker.CheckProductSegments",
                operationBody: segmentationCheckRequest,
                customResponseType: InAppProductSegmentResponse.self,
                completion: { result in
                    completion(result)
                }
            )
        }
    )
}
