//
//  MaestraDate.swift
//  Maestra
//
//  Created by Ihor Kandaurov on 19.05.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

public final class DateOnly: MaestraDate {
    override var dateFormat: String {
        "dd.MM.yyyy"
    }

    override func decodeWithFormat(_ rawString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.date(from: rawString)
    }
}

public final class DateTime: MaestraDate {
    override var dateFormat: String {
        "dd.MM.yyyy HH:mm:ss.FFF"
    }

    override func decodeWithFormat(_ rawString: String) -> Date? {
        return rawString.toDate(withFormat: .utc)
            ?? rawString.toDate(withFormat: .utcWithMillis)
    }
}

public class MaestraDate: Codable {
    public var string: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = dateFormat
        return dateFormatter.string(from: date)
    }

    public var date: Date

    var dateFormat: String {
        return ""
    }

    func decodeWithFormat(_ rawString: String) -> Date? {
        return nil
    }

    public init(_ date: Date) {
        self.date = date
    }

    public required init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let string = try container.decode(String.self)
        date = Date()
        guard let decodedDate = decodeWithFormat(string) else {
            let error = MaestraError.internalError(.init(errorKey: "Invalid date specified in JSON."))
            Logger.error(error.asLoggerError())
            throw error
        }
        date = decodedDate
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(string)
    }
}

extension Date {
    public var asDateOnly: DateOnly {
        return DateOnly(self)
    }

    public var asDateTime: DateTime {
        return DateTime(self)
    }

    public var asDateTimeWithSeconds: String {
        return DateTimeWithSeconds(self).string
    }
}

public final class DateTimeWithSeconds: MaestraDate {
    override var dateFormat: String {
        "yyyy-MM-dd HH:mm:ss"
    }

    override func decodeWithFormat(_ rawString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.date(from: rawString)
    }
}
