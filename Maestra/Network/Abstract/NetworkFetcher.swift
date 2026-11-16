//
//  NetworkFetcher.swift
//  Maestra
//
//  Created by Maksim Kazachkov on 01.02.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

protocol NetworkFetcher {
    func request<T>(
        type: T.Type,
        route: Route,
        needBaseResponse: Bool,
        completion: @escaping ((Result<T, MaestraError>) -> Void)
    ) where T: Decodable

    func request(
        route: Route,
        completion: @escaping ((Result<Void, MaestraError>) -> Void)
    )

    func requestRaw(
        route: Route,
        completion: @escaping ((Result<Data, MaestraError>) -> Void)
    )

    func cancelAllTasks()
}

extension NetworkFetcher {
    func request<T>(
        type: T.Type,
        route: Route,
        completion: @escaping ((Result<T, MaestraError>) -> Void)
    ) where T: Decodable {
        request(type: type, route: route, needBaseResponse: true, completion: completion)
    }
}
