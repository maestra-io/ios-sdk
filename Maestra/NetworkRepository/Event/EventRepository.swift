//
//  EventRepository.swift
//  Maestra
//
//  Created by Maksim Kazachkov on 03.02.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

protocol EventRepository {
    func send(event: Event, completion: @escaping (Result<Void, MaestraError>) -> Void)
    func send<T>(type: T.Type, event: Event, completion: @escaping (Result<T, MaestraError>) -> Void) where T: Decodable

    func sendRaw(event: Event, completion: @escaping (Result<Data, MaestraError>) -> Void)

    func cancelAllRequests()
}
