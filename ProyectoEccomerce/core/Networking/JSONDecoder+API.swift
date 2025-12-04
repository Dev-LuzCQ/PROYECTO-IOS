// Core/Networking/JSONDecoder+API.swift
import Foundation

extension JSONDecoder {
    static var apiFlexible: JSONDecoder {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase   // created_at -> createdAt
        d.dateDecodingStrategy = .custom { dec in
            let s = try dec.singleValueContainer().decode(String.self)

            // A) ISO8601 con fracciones
            let f1 = ISO8601DateFormatter()
            f1.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let x = f1.date(from: s) { return x }

            // B) ISO8601 sin fracciones
            let f2 = ISO8601DateFormatter()
            f2.formatOptions = [.withInternetDateTime]
            if let x = f2.date(from: s) { return x }

            // C) yyyy-MM-dd HH:mm:ss (por si el backend usa esto)
            let f3 = DateFormatter()
            f3.locale = Locale(identifier: "en_US_POSIX")
            f3.timeZone = .init(secondsFromGMT: 0)
            for fmt in ["yyyy-MM-dd'T'HH:mm:ss.SSSSSS",
                        "yyyy-MM-dd'T'HH:mm:ss.SSS",
                        "yyyy-MM-dd'T'HH:mm:ss",
                        "yyyy-MM-dd HH:mm:ss"] {
                f3.dateFormat = fmt
                if let x = f3.date(from: s) { return x }
            }

            throw DecodingError.dataCorrupted(.init(
                codingPath: dec.codingPath,
                debugDescription: "Fecha inválida: \(s)"
            ))
        }
        return d
    }
}
