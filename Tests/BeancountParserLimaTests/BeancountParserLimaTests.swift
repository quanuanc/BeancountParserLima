// BeancountParserLimaTests.swift
// Tests for BeancountParserLima

import XCTest
@testable import BeancountParserLima

final class BeancountParserLimaTests: XCTestCase {

    let parser = BeancountParser()

    func testParseSimpleTransaction() throws {
        let source = """
        2024-01-01 open Assets:Bank:Checking USD
        2024-01-01 open Expenses:Food USD

        2024-01-15 * "Grocery Store" "Weekly groceries"
            Expenses:Food     50.00 USD
            Assets:Bank:Checking

        """

        let result = try parser.parse(source: source)

        XCTAssertEqual(result.directives.count, 3)
        XCTAssertTrue(result.warnings.isEmpty)

        // Check the transaction
        guard case .transaction(let txn) = result.directives[2].variant else {
            XCTFail("Expected transaction")
            return
        }

        XCTAssertEqual(txn.payee, "Grocery Store")
        XCTAssertEqual(txn.narration, "Weekly groceries")
        XCTAssertEqual(txn.postings.count, 2)
        XCTAssertEqual(txn.postings[0].account, "Expenses:Food")
        XCTAssertEqual(txn.postings[0].amount, Decimal(string: "50.00"))
    }

    func testParseOpenDirective() throws {
        let source = """
        2024-01-01 open Assets:Bank:Savings USD, EUR "STRICT"

        """

        let result = try parser.parse(source: source)

        XCTAssertEqual(result.directives.count, 1)

        guard case .open(let open) = result.directives[0].variant else {
            XCTFail("Expected open directive")
            return
        }

        XCTAssertEqual(open.account, "Assets:Bank:Savings")
        XCTAssertEqual(open.accountType, .assets)
        XCTAssertTrue(open.currencies.contains("USD"))
        XCTAssertTrue(open.currencies.contains("EUR"))
    }

    func testParseBalanceDirective() throws {
        let source = """
        2024-01-01 open Assets:Bank:Checking USD
        2024-01-31 balance Assets:Bank:Checking 1000.00 USD

        """

        let result = try parser.parse(source: source)

        XCTAssertEqual(result.directives.count, 2)

        guard let balance = result.directives.compactMap({ directive -> Balance? in
            if case .balance(let value) = directive.variant {
                return value
            }
            return nil
        }).first else {
            XCTFail("Expected balance directive")
            return
        }

        XCTAssertEqual(balance.account, "Assets:Bank:Checking")
        XCTAssertEqual(balance.amount, Decimal(string: "1000.00"))
        XCTAssertEqual(balance.currency, "USD")
    }

    func testParseWithMetadata() throws {
        let source = """
        2024-01-01 open Assets:Bank:Checking USD
            description: "Main checking account"
            bank: "Example Bank"

        2024-01-15 * "Coffee Shop" "Morning coffee" #coffee ^receipt-001
            Expenses:Food     5.50 USD
            Assets:Bank:Checking

        """

        let result = try parser.parse(source: source)

        XCTAssertEqual(result.directives.count, 2)

        // Check open directive metadata
        guard let open = result.directives.compactMap({ directive -> Open? in
            if case .open(let value) = directive.variant {
                return value
            }
            return nil
        }).first else {
            XCTFail("Expected open directive")
            return
        }
        XCTAssertEqual(open.account, "Assets:Bank:Checking")

        // Check transaction metadata
        guard let txnDirective = result.directives.first(where: {
            if case .transaction = $0.variant { return true }
            return false
        }) else {
            XCTFail("Expected transaction directive")
            return
        }
        XCTAssertTrue(txnDirective.metadata.tags.contains("coffee"))
        XCTAssertTrue(txnDirective.metadata.links.contains("receipt-001"))
    }

    func testParsePriceDirective() throws {
        let source = """
        2024-01-15 price EUR 1.0856 USD

        """

        let result = try parser.parse(source: source)

        XCTAssertEqual(result.directives.count, 1)

        guard case .price(let price) = result.directives[0].variant else {
            XCTFail("Expected price directive")
            return
        }

        XCTAssertEqual(price.currency, "EUR")
        XCTAssertEqual(price.amount, Decimal(string: "1.0856"))
        XCTAssertEqual(price.amountCurrency, "USD")
    }

    func testParseEventDirective() throws {
        let source = """
        2024-01-01 event "location" "New York"

        """

        let result = try parser.parse(source: source)

        XCTAssertEqual(result.directives.count, 1)

        guard case .event(let event) = result.directives[0].variant else {
            XCTFail("Expected event directive")
            return
        }

        XCTAssertEqual(event.eventType, "location")
        XCTAssertEqual(event.description, "New York")
    }

    func testParseFromFile() throws {
        let source = """
        2024-01-01 open Assets:Bank:Checking USD

        """

        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("beancount-\(UUID().uuidString).bean")
        try source.write(to: fileURL, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try parser.parse(contentsOf: fileURL)

        XCTAssertEqual(result.directives.count, 1)
        guard case .open(let open) = result.directives[0].variant else {
            XCTFail("Expected open directive")
            return
        }
        XCTAssertEqual(open.account, "Assets:Bank:Checking")
    }

    func testParseOptions() throws {
        let source = """
        option "title" "My Ledger"
        option "operating_currency" "USD"
        option "operating_currency" "EUR"

        2024-01-01 open Assets:Bank USD

        """

        let result = try parser.parse(source: source)

        XCTAssertEqual(result.options.title, "My Ledger")
        XCTAssertTrue(result.options.operatingCurrencies.contains("USD"))
        XCTAssertTrue(result.options.operatingCurrencies.contains("EUR"))
    }

    func testParseError() {
        let source = """
        2024-01-01 invalid directive

        """

        XCTAssertThrowsError(try parser.parse(source: source)) { error in
            XCTAssertTrue(error is BeancountParseError)
        }
    }

    func testAccountTypes() {
        XCTAssertTrue(AccountType.assets.isBalanceSheet)
        XCTAssertTrue(AccountType.liabilities.isBalanceSheet)
        XCTAssertTrue(AccountType.equity.isBalanceSheet)
        XCTAssertFalse(AccountType.income.isBalanceSheet)
        XCTAssertFalse(AccountType.expenses.isBalanceSheet)

        XCTAssertFalse(AccountType.assets.isIncomeStatement)
        XCTAssertTrue(AccountType.income.isIncomeStatement)
        XCTAssertTrue(AccountType.expenses.isIncomeStatement)
    }

    func testFlagSymbols() {
        XCTAssertEqual(Flag.asterisk.symbol, "*")
        XCTAssertEqual(Flag.exclamation.symbol, "!")
        XCTAssertEqual(Flag.letter("P").symbol, "'P")
    }
}
