// Date+FFI.swift
// Date extension for FFI conversion

import Foundation
import BeancountParserLimaBindings

extension Date {
    init(from ffi: FfiDate) {
        var components = DateComponents()
        components.year = Int(ffi.year)
        components.month = Int(ffi.month)
        components.day = Int(ffi.day)
        components.calendar = Calendar(identifier: .gregorian)
        components.timeZone = TimeZone(identifier: "UTC")

        self = components.date ?? Foundation.Date.distantPast
    }
}
