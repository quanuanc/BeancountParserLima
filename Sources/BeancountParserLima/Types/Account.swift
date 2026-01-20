// Account.swift
// Swift types for Beancount accounts

import Foundation
import BeancountParserLimaBindings

/// Account type (top-level category)
public enum AccountType: String, CaseIterable {
    case assets = "Assets"
    case liabilities = "Liabilities"
    case equity = "Equity"
    case income = "Income"
    case expenses = "Expenses"

    init(from ffi: FfiAccountType) {
        switch ffi {
        case .assets:
            self = .assets
        case .liabilities:
            self = .liabilities
        case .equity:
            self = .equity
        case .income:
            self = .income
        case .expenses:
            self = .expenses
        }
    }

    /// Whether this is an income-statement account (Income or Expenses)
    public var isIncomeStatement: Bool {
        self == .income || self == .expenses
    }

    /// Whether this is a balance-sheet account (Assets, Liabilities, or Equity)
    public var isBalanceSheet: Bool {
        self == .assets || self == .liabilities || self == .equity
    }
}

/// Booking method for an account
public enum Booking: String, CaseIterable {
    case strict = "STRICT"
    case strictWithSize = "STRICT_WITH_SIZE"
    case none = "NONE"
    case average = "AVERAGE"
    case fifo = "FIFO"
    case lifo = "LIFO"
    case hifo = "HIFO"

    init(from ffi: FfiBooking) {
        switch ffi {
        case .strict:
            self = .strict
        case .strictWithSize:
            self = .strictWithSize
        case .none:
            self = .none
        case .average:
            self = .average
        case .fifo:
            self = .fifo
        case .lifo:
            self = .lifo
        case .hifo:
            self = .hifo
        }
    }
}
