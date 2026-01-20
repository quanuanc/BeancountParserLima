// Metadata.swift
// Swift types for Beancount metadata

import Foundation
import BeancountParserLimaBindings

/// Metadata attached to directives and postings
public struct Metadata {
    /// Key-value pairs
    public let keyValues: [String: MetaValue]

    /// Tags (without # prefix)
    public let tags: Set<String>

    /// Links (without ^ prefix)
    public let links: Set<String>

    /// Whether the metadata is empty
    public var isEmpty: Bool {
        keyValues.isEmpty && tags.isEmpty && links.isEmpty
    }

    init(from ffi: FfiMetadata) {
        var kv: [String: MetaValue] = [:]
        for item in ffi.keyValues {
            kv[item.key] = MetaValue(from: item.value)
        }
        self.keyValues = kv
        self.tags = Set(ffi.tags)
        self.links = Set(ffi.links)
    }
}

/// A metadata value
public enum MetaValue {
    case string(String)
    case currency(String)
    case account(String)
    case tag(String)
    case link(String)
    case date(Date)
    case bool(Bool)
    case null
    case number(Decimal)
    case amount(number: Decimal, currency: String)

    init(from ffi: FfiMetaValue) {
        switch ffi {
        case .string(let value):
            self = .string(value)
        case .currency(let value):
            self = .currency(value)
        case .account(let value):
            self = .account(value)
        case .tag(let value):
            self = .tag(value)
        case .link(let value):
            self = .link(value)
        case .date(let value):
            self = .date(Date(from: value))
        case .bool(let value):
            self = .bool(value)
        case .null:
            self = .null
        case .number(let value):
            self = .number(Decimal(string: value) ?? 0)
        case .amount(let number, let currency):
            self = .amount(number: Decimal(string: number) ?? 0, currency: currency)
        }
    }

    /// Get as string if this is a string value
    public var stringValue: String? {
        if case .string(let value) = self {
            return value
        }
        return nil
    }

    /// Get as number if this is a numeric value
    public var numberValue: Decimal? {
        switch self {
        case .number(let value):
            return value
        case .amount(let number, _):
            return number
        default:
            return nil
        }
    }
}
