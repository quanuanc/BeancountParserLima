// BeancountParser.swift
// High-level Swift API for beancount-parser-lima

import Foundation
import BeancountParserLimaBindings

/// Main parser interface for Beancount files
public struct BeancountParser {
    public init() {}

    /// Parse a Beancount file from a file path
    /// - Parameter path: The path to the Beancount file
    /// - Returns: A ParseResult containing directives, options, plugins, and warnings
    /// - Throws: BeancountParseError if parsing fails
    public func parse(contentsOfFile path: String) throws -> ParseResult {
        do {
            let ffiResult = try parseFile(path: path)
            return ParseResult(from: ffiResult)
        } catch let error as FfiParseError {
            throw BeancountParseError(from: error)
        }
    }

    /// Parse a Beancount file from a URL
    /// - Parameter url: The URL to the Beancount file
    /// - Returns: A ParseResult containing directives, options, plugins, and warnings
    /// - Throws: BeancountParseError if parsing fails
    public func parse(contentsOf url: URL) throws -> ParseResult {
        try parse(contentsOfFile: url.path)
    }

    /// Parse Beancount content from a string
    /// - Parameter source: The Beancount source string
    /// - Returns: A ParseResult containing directives, options, plugins, and warnings
    /// - Throws: BeancountParseError if parsing fails
    public func parse(source: String) throws -> ParseResult {
        do {
            let ffiResult = try parseString(source: source)
            return ParseResult(from: ffiResult)
        } catch let error as FfiParseError {
            throw BeancountParseError(from: error)
        }
    }
}

/// Result of parsing a Beancount file
public struct ParseResult {
    /// All directives in the file, sorted by date
    public let directives: [Directive]

    /// Options parsed from the file
    public let options: Options

    /// Plugins declared in the file
    public let plugins: [Plugin]

    /// Warnings generated during parsing
    public let warnings: [ParseWarning]

    init(from ffi: FfiParseResult) {
        self.directives = ffi.directives.map { Directive(from: $0) }
        self.options = Options(from: ffi.options)
        self.plugins = ffi.plugins.map { Plugin(from: $0) }
        self.warnings = ffi.warnings.map { ParseWarning(from: $0) }
    }
}

/// Parse error with details about what went wrong
public struct BeancountParseError: Error, LocalizedError {
    public let errors: [ParseError]
    public let warnings: [ParseWarning]

    public var errorDescription: String? {
        if errors.isEmpty {
            return "Unknown parse error"
        }
        return errors.map { $0.message }.joined(separator: "\n")
    }

    init(from error: FfiParseError) {
        switch error {
        case .IoError(let message):
            self.errors = [ParseError(message: message, reason: "", sourceId: 0, start: 0, end: 0)]
            self.warnings = []
        case .ParseErrors(let errors, let warnings):
            self.errors = errors.map { ParseError(from: $0) }
            self.warnings = warnings.map { ParseWarning(from: $0) }
        }
    }
}

/// A single parse error
public struct ParseError {
    public let message: String
    public let reason: String
    public let sourceId: UInt32
    public let start: UInt64
    public let end: UInt64

    init(message: String, reason: String, sourceId: UInt32, start: UInt64, end: UInt64) {
        self.message = message
        self.reason = reason
        self.sourceId = sourceId
        self.start = start
        self.end = end
    }

    init(from ffi: FfiError) {
        self.message = ffi.message
        self.reason = ffi.reason
        self.sourceId = ffi.sourceId
        self.start = ffi.start
        self.end = ffi.end
    }
}

/// A parse warning
public struct ParseWarning {
    public let message: String
    public let reason: String
    public let sourceId: UInt32
    public let start: UInt64
    public let end: UInt64

    init(from ffi: FfiWarning) {
        self.message = ffi.message
        self.reason = ffi.reason
        self.sourceId = ffi.sourceId
        self.start = ffi.start
        self.end = ffi.end
    }
}
