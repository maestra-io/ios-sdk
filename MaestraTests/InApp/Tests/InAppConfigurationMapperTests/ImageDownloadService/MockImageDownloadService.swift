//
//  MockImageDownloadService.swift
//  MaestraTests
//
//  Created by vailence on 16.06.2023.
//  Copyright © 2023 Maestra. All rights reserved.
//

import UIKit
@testable import Maestra

class MockImageDownloadService: ImageDownloadServiceProtocol {
    func downloadImage(withUrl url: String, completion: @escaping (Result<UIImage, MaestraError>) -> Void) {
        if url == "https://example.com/image.jpg" {
            completion(.success(UIImage()))
        } else {
            completion(
                .failure(
                    MaestraError.protocolError(
                        ProtocolError(
                            status: Status.protocolError,
                            errorMessage: "Mock image download failed",
                            httpStatusCode: 404
                        )
                    )
                )
            )
        }
    }
}
