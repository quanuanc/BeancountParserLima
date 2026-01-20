// Directive.swift
// Swift types for Beancount directives

import Foundation
import BeancountParserLimaBindings

/// A Beancount directive with date, metadata, and specific variant
public struct Directive {
    /// The date of the directive
    public let date: Date

    /// Metadata attached to the directive
    public let metadata: Metadata

    /// The specific variant of this directive
    public let variant: DirectiveVariant

    /// Source span information
    public let span: Span

    init(from ffi: FfiDirective) {
        self.date = Date(from: ffi.date)
        self.metadata = Metadata(from: ffi.metadata)
        self.variant = DirectiveVariant(from: ffi.variant)
        self.span = Span(from: ffi.span)
    }
}

/// The different types of Beancount directives
public enum DirectiveVariant {
    case transaction(Transaction)
    case price(Price)
    case balance(Balance)
    case open(Open)
    case close(Close)
    case commodity(Commodity)
    case pad(Pad)
    case document(Document)
    case note(Note)
    case event(Event)
    case query(Query)
    case custom(Custom)

    init(from ffi: FfiDirectiveVariant) {
        switch ffi {
        case .transaction(let v):
            self = .transaction(Transaction(from: v))
        case .price(let v):
            self = .price(Price(from: v))
        case .balance(let v):
            self = .balance(Balance(from: v))
        case .open(let v):
            self = .open(Open(from: v))
        case .close(let v):
            self = .close(Close(from: v))
        case .commodity(let v):
            self = .commodity(Commodity(from: v))
        case .pad(let v):
            self = .pad(Pad(from: v))
        case .document(let v):
            self = .document(Document(from: v))
        case .note(let v):
            self = .note(Note(from: v))
        case .event(let v):
            self = .event(Event(from: v))
        case .query(let v):
            self = .query(Query(from: v))
        case .custom(let v):
            self = .custom(Custom(from: v))
        }
    }
}

/// Source span for locating elements in source
public struct Span {
    public let sourceId: UInt32
    public let start: UInt64
    public let end: UInt64

    init(from ffi: FfiSpan) {
        self.sourceId = ffi.sourceId
        self.start = ffi.start
        self.end = ffi.end
    }
}
