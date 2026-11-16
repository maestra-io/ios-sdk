//
//  EventRepositoryMock.swift
//  MaestraTests
//
//  Created by Akylbek Utekeshev on 16.02.2023.
//  Copyright © 2023 Mikhail Barilov. All rights reserved.
//

import Foundation
@testable import Maestra

class EventRepositoryMock: EventRepository {

    var lastBody: SDKLogsRequest?
    var requests: [SDKLogsRequest] = []

    func send(event: Event, completion: @escaping (Result<Void, MaestraError>) -> Void) {
        guard let body = BodyDecoder<SDKLogsRequest>(decodable: event.body)?.body else {
            return
        }

        lastBody = body
        requests.append(body)
        return
    }

    func send<T>(type: T.Type, event: Event, completion: @escaping (Result<T, MaestraError>) -> Void) where T: Decodable {
        return
    }

    func sendRaw(event: Event, completion: @escaping (Result<Data, MaestraError>) -> Void) {
        return
    }

    func cancelAllRequests() {}
}
