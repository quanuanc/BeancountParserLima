// Transaction.swift
// Swift types for Beancount transactions

import Foundation
import BeancountParserLimaBindings

/// A Beancount transaction
public struct Transaction {
    /// Transaction flag (*, !, etc.)
    public let flag: Flag

    /// Payee (optional)
    public let payee: String?

    /// Narration/description (optional)
    public let narration: String?

    /// Postings in this transaction
    public let postings: [Posting]

    init(from ffi: FfiTransaction) {
        self.flag = Flag(from: ffi.flag)
        self.payee = ffi.payee
        self.narration = ffi.narration
        self.postings = ffi.postings.map { Posting(from: $0) }
    }
}

/// A posting within a transaction
public struct Posting {
    /// Posting flag (optional)
    public let flag: Flag?

    /// Account name
    public let account: String

    /// Account type
    public let accountType: AccountType

    /// Amount (optional, can be inferred)
    public let amount: Decimal?

    /// Currency (optional)
    public let currency: String?

    /// Cost specification (optional)
    public let costSpec: CostSpec?

    /// Price annotation (optional)
    public let priceAnnotation: PriceSpec?

    /// Metadata attached to this posting
    public let metadata: Metadata

    /// Source span
    public let span: Span

    init(from ffi: FfiPosting) {
        self.flag = ffi.flag.map { Flag(from: $0) }
        self.account = ffi.account
        self.accountType = AccountType(from: ffi.accountType)
        self.amount = ffi.amount.flatMap { Decimal(string: $0) }
        self.currency = ffi.currency
        self.costSpec = ffi.costSpec.map { CostSpec(from: $0) }
        self.priceAnnotation = ffi.priceAnnotation.map { PriceSpec(from: $0) }
        self.metadata = Metadata(from: ffi.metadata)
        self.span = Span(from: ffi.span)
    }
}

/// Cost specification for a posting
public struct CostSpec {
    public let perUnit: Decimal?
    public let total: Decimal?
    public let currency: String?
    public let date: Date?
    public let label: String?
    public let merge: Bool

    init(from ffi: FfiCostSpec) {
        self.perUnit = ffi.perUnit.flatMap { Decimal(string: $0) }
        self.total = ffi.total.flatMap { Decimal(string: $0) }
        self.currency = ffi.currency
        self.date = ffi.date.map { Date(from: $0) }
        self.label = ffi.label
        self.merge = ffi.merge
    }
}

/// Price specification for a posting
public enum PriceSpec {
    case unspecified
    case bareCurrency(String)
    case bareAmount(amount: Decimal, isTotal: Bool)
    case currencyAmount(amount: Decimal, currency: String, isTotal: Bool)

    init(from ffi: FfiPriceSpec) {
        switch ffi {
        case .unspecified:
            self = .unspecified
        case .bareCurrency(let currency):
            self = .bareCurrency(currency)
        case .bareAmount(let amount, let isTotal):
            self = .bareAmount(amount: Decimal(string: amount) ?? 0, isTotal: isTotal)
        case .currencyAmount(let amount, let currency, let isTotal):
            self = .currencyAmount(
                amount: Decimal(string: amount) ?? 0,
                currency: currency,
                isTotal: isTotal
            )
        }
    }
}

/// Transaction/posting flag
public enum Flag {
    case asterisk
    case exclamation
    case ampersand
    case hash
    case question
    case percent
    case letter(Character)

    init(from ffi: FfiFlag) {
        switch ffi {
        case .asterisk:
            self = .asterisk
        case .exclamation:
            self = .exclamation
        case .ampersand:
            self = .ampersand
        case .hash:
            self = .hash
        case .question:
            self = .question
        case .percent:
            self = .percent
        case .letter(let char):
            self = .letter(char.first ?? "A")
        }
    }

    /// String representation of the flag
    public var symbol: String {
        switch self {
        case .asterisk: return "*"
        case .exclamation: return "!"
        case .ampersand: return "&"
        case .hash: return "#"
        case .question: return "?"
        case .percent: return "%"
        case .letter(let c): return "'\(c)"
        }
    }
}
