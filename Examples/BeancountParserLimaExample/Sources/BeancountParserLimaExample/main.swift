import Foundation
import BeancountParserLima

let source = """
2024-01-01 open Assets:Bank:Checking USD
2024-01-01 open Expenses:Food USD

2024-01-15 * "Grocery Store" "Weekly groceries"
    Expenses:Food     50.00 USD
    Assets:Bank:Checking
"""

let parser = BeancountParser()

do {
    let result = try parser.parse(source: source)
    print("Parsed directives: \(result.directives.count)")
    if let first = result.directives.first {
        print("First directive date: \(first.date)")
    }
} catch {
    print("Parse failed: \(error)")
    exit(1)
}
