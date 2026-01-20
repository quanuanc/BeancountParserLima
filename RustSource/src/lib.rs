//! FFI bindings for beancount-parser-lima
//!
//! This crate provides UniFFI-based FFI bindings for the beancount-parser-lima library,
//! allowing it to be used from Swift and other languages.

use std::path::PathBuf;

use beancount_parser_lima::{BeancountParser, BeancountSources, ParseError, ParseSuccess};

mod ffi;
pub use ffi::types::*;
use ffi::conversions::*;

uniffi::setup_scaffolding!();

/// Parse error that can be sent across FFI boundary
#[derive(Debug, thiserror::Error, uniffi::Error)]
pub enum FfiParseError {
    #[error("IO error: {message}")]
    IoError { message: String },

    #[error("Parse error: {errors:?}")]
    ParseErrors { errors: Vec<FfiError>, warnings: Vec<FfiWarning> },
}

/// Parse a Beancount file from a file path.
///
/// This function reads the file at the given path and parses it as a Beancount file.
/// It also handles any `include` directives in the file.
#[uniffi::export]
pub fn parse_file(path: String) -> Result<FfiParseResult, FfiParseError> {
    let source_path = PathBuf::from(&path);

    let sources = BeancountSources::try_from(source_path).map_err(|e| FfiParseError::IoError {
        message: e.to_string(),
    })?;

    parse_sources(sources)
}

/// Parse a Beancount string directly.
///
/// This function parses the given string as Beancount content.
/// Note that `include` directives won't work since there's no base path.
#[uniffi::export]
pub fn parse_string(source: String) -> Result<FfiParseResult, FfiParseError> {
    let sources = BeancountSources::from(source);
    parse_sources(sources)
}

fn parse_sources(sources: BeancountSources) -> Result<FfiParseResult, FfiParseError> {
    let parser = BeancountParser::new(&sources);

    match parser.parse() {
        Ok(ParseSuccess {
            directives,
            options,
            plugins,
            warnings,
        }) => {
            let ffi_directives: Vec<FfiDirective> =
                directives.iter().map(convert_directive).collect();
            let ffi_options = convert_options(&options);
            let ffi_plugins: Vec<FfiPlugin> = plugins.iter().map(convert_plugin).collect();
            let ffi_warnings: Vec<FfiWarning> = warnings.iter().map(convert_warning).collect();

            Ok(FfiParseResult {
                directives: ffi_directives,
                options: ffi_options,
                plugins: ffi_plugins,
                warnings: ffi_warnings,
            })
        }
        Err(ParseError { errors, warnings }) => {
            let ffi_errors: Vec<FfiError> = errors.iter().map(convert_error).collect();
            let ffi_warnings: Vec<FfiWarning> = warnings.iter().map(convert_warning).collect();

            Err(FfiParseError::ParseErrors {
                errors: ffi_errors,
                warnings: ffi_warnings,
            })
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_parse_string_simple() {
        let source = r#"
2024-01-01 open Assets:Bank:Checking USD
2024-01-01 open Expenses:Food USD

2024-01-15 * "Grocery Store" "Weekly groceries"
    Expenses:Food     50.00 USD
    Assets:Bank:Checking
"#;

        let result = parse_string(source.to_string());
        assert!(result.is_ok());

        let parsed = result.unwrap();
        assert_eq!(parsed.directives.len(), 3);
    }

    #[test]
    fn test_parse_string_with_metadata() {
        let source = r#"
2024-01-01 open Assets:Bank:Checking USD
    description: "Main checking account"

2024-01-15 * "Coffee Shop" "Morning coffee" #coffee ^receipt-001
    Expenses:Food     5.50 USD
    Assets:Bank:Checking
"#;

        let result = parse_string(source.to_string());
        assert!(result.is_ok());

        let parsed = result.unwrap();
        assert_eq!(parsed.directives.len(), 2);

        // Check the transaction has tags and links
        if let FfiDirectiveVariant::Transaction { value: txn } = &parsed.directives[1].variant {
            assert!(!parsed.directives[1].metadata.tags.is_empty());
            assert!(!parsed.directives[1].metadata.links.is_empty());
            assert!(txn.payee.is_some());
            assert!(txn.narration.is_some());
        } else {
            panic!("Expected transaction");
        }
    }
}
