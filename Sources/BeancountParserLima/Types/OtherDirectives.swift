// OtherDirectives.swift
// Swift types for other Beancount directives

import Foundation
import BeancountParserLimaBindings

/// Price directive
public struct Price {
    public let currency: String
    public let amount: Decimal
    public let amountCurrency: String

    init(from ffi: FfiPrice) {
        self.currency = ffi.currency
        self.amount = Decimal(string: ffi.amount) ?? 0
        self.amountCurrency = ffi.amountCurrency
    }
}

/// Balance directive
public struct Balance {
    public let account: String
    public let accountType: AccountType
    public let amount: Decimal
    public let currency: String
    public let tolerance: Decimal?

    init(from ffi: FfiBalance) {
        self.account = ffi.account
        self.accountType = AccountType(from: ffi.accountType)
        self.amount = Decimal(string: ffi.amount) ?? 0
        self.currency = ffi.currency
        self.tolerance = ffi.tolerance.flatMap { Decimal(string: $0) }
    }
}

/// Open directive
public struct Open {
    public let account: String
    public let accountType: AccountType
    public let currencies: [String]
    public let booking: Booking?

    init(from ffi: FfiOpen) {
        self.account = ffi.account
        self.accountType = AccountType(from: ffi.accountType)
        self.currencies = ffi.currencies
        self.booking = ffi.booking.map { Booking(from: $0) }
    }
}

/// Close directive
public struct Close {
    public let account: String
    public let accountType: AccountType

    init(from ffi: FfiClose) {
        self.account = ffi.account
        self.accountType = AccountType(from: ffi.accountType)
    }
}

/// Commodity directive
public struct Commodity {
    public let currency: String

    init(from ffi: FfiCommodity) {
        self.currency = ffi.currency
    }
}

/// Pad directive
public struct Pad {
    public let account: String
    public let accountType: AccountType
    public let sourceAccount: String
    public let sourceAccountType: AccountType

    init(from ffi: FfiPad) {
        self.account = ffi.account
        self.accountType = AccountType(from: ffi.accountType)
        self.sourceAccount = ffi.sourceAccount
        self.sourceAccountType = AccountType(from: ffi.sourceAccountType)
    }
}

/// Document directive
public struct Document {
    public let account: String
    public let accountType: AccountType
    public let path: String

    init(from ffi: FfiDocument) {
        self.account = ffi.account
        self.accountType = AccountType(from: ffi.accountType)
        self.path = ffi.path
    }
}

/// Note directive
public struct Note {
    public let account: String
    public let accountType: AccountType
    public let comment: String

    init(from ffi: FfiNote) {
        self.account = ffi.account
        self.accountType = AccountType(from: ffi.accountType)
        self.comment = ffi.comment
    }
}

/// Event directive
public struct Event {
    public let eventType: String
    public let description: String

    init(from ffi: FfiEvent) {
        self.eventType = ffi.eventType
        self.description = ffi.description
    }
}

/// Query directive
public struct Query {
    public let name: String
    public let content: String

    init(from ffi: FfiQuery) {
        self.name = ffi.name
        self.content = ffi.content
    }
}

/// Custom directive
public struct Custom {
    public let typeName: String
    public let values: [MetaValue]

    init(from ffi: FfiCustom) {
        self.typeName = ffi.typeName
        self.values = ffi.values.map { MetaValue(from: $0) }
    }
}

/// Plugin declaration
public struct Plugin {
    public let moduleName: String
    public let config: String?

    init(from ffi: FfiPlugin) {
        self.moduleName = ffi.moduleName
        self.config = ffi.config
    }
}

/// Options from the Beancount file
public struct Options {
    public let title: String?
    public let operatingCurrencies: [String]
    public let renderCommas: Bool?
    public let bookingMethod: Booking?
    public let documents: [String]

    init(from ffi: FfiOptions) {
        self.title = ffi.title
        self.operatingCurrencies = ffi.operatingCurrencies
        self.renderCommas = ffi.renderCommas
        self.bookingMethod = ffi.bookingMethod.map { Booking(from: $0) }
        self.documents = ffi.documents
    }
}
