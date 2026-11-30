//
//  LoggerStaticAPITests.swift
//  MaestraLoggerTests
//
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
@testable import MaestraLogger

@Suite("Logger static API smoke tests: every input shape dispatches without trapping", .tags(.loggingAPI))
struct LoggerStaticAPITests {

    @Test("error(LoggerErrorModel) traverses the optional description/status/statusCode branches")
    func errorLoggerModel() {
        Logger.error(LoggerErrorModel(errorType: .server, description: "desc", status: "Failed", statusCode: 500))
        Logger.error(LoggerErrorModel(errorType: .validation))
        Logger.error(LoggerErrorModel(errorType: .connection, status: "x"))
        Logger.error(LoggerErrorModel(errorType: .unknown, statusCode: 1))
    }

    @Test("network(request:) renders method, headers and a UTF-8 body")
    func network() {
        var request = URLRequest(url: URL(string: "https://api.maestra.io/v3/operations?endpoint=test&device=1")!)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = ["Authorization": "secret", "Accept": "application/json"]
        request.httpBody = #"{"hello":"world"}"#.data(using: .utf8)
        Logger.network(request: request, httpAdditionalHeaders: ["X-Extra": "1"])

        Logger.network(request: URLRequest(url: URL(string: "https://api.maestra.io")!))
    }

    @Test("network(request:) tolerates a non-UTF8 body")
    func networkNonUTF8Body() {
        var request = URLRequest(url: URL(string: "https://api.maestra.io/x")!)
        request.httpMethod = "PUT"
        request.httpBody = Data([0xFF, 0xFE, 0xFA])
        Logger.network(request: request)
    }

    @Test("response(data:response:error:) renders success, error and empty variants")
    func response() {
        let url = URL(string: "https://api.maestra.io/v3/operations?x=1")!
        let http = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!

        Logger.response(data: #"{"status":"Success"}"#.data(using: .utf8), response: http, error: nil)
        Logger.response(data: nil, response: http, error: NSError(domain: "net", code: -1))
        Logger.response(data: nil, response: nil, error: nil)
        Logger.response(data: Data([0x00, 0x01]), response: http, error: nil)
    }

    @Test("common(message:) logs with and without an explicit subsystem")
    func common() {
        Logger.common(message: "plain message")
        Logger.common(message: "with subsystem", level: .info, category: .database, subsystem: "io.maestra.Test")
    }

    @Test("deprecated error(MaestraError) traverses every MaestraError case")
    @available(*, deprecated, message: "Intentionally exercises the deprecated Logger.error(_:MaestraError) overload")
    func deprecatedErrorMaestraError() {
        let proto = ProtocolError(status: .protocolError, errorMessage: "m", httpStatusCode: 500, errorId: "id")
        let url = URL(string: "https://api.maestra.io")!

        Logger.error(MaestraError.validationError(ValidationError(status: .validationError, validationMessages: [])))
        Logger.error(MaestraError.protocolError(proto))
        Logger.error(MaestraError.serverError(proto))
        Logger.error(MaestraError.internalError(InternalError(errorKey: .general, rawError: NSError(domain: "d", code: 1))))
        Logger.error(MaestraError.internalError(InternalError(errorKey: "no-raw-error")))
        Logger.error(MaestraError.invalidResponse(HTTPURLResponse(url: url, statusCode: 500, httpVersion: nil, headerFields: nil)!))
        Logger.error(MaestraError.invalidResponse(nil))
        Logger.error(MaestraError.connectionError)
        Logger.error(MaestraError.unknown(NSError(domain: "d", code: 2)))
    }
}
