//! FFI types for beancount-parser-lima
//!
//! These are owned versions of the original types, suitable for FFI.

/// Result of parsing a Beancount file
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiParseResult {
    pub directives: Vec<FfiDirective>,
    pub options: FfiOptions,
    pub plugins: Vec<FfiPlugin>,
    pub warnings: Vec<FfiWarning>,
}

/// A parsing error
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiError {
    pub message: String,
    pub reason: String,
    pub source_id: u32,
    pub start: u64,
    pub end: u64,
}

/// A parsing warning
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiWarning {
    pub message: String,
    pub reason: String,
    pub source_id: u32,
    pub start: u64,
    pub end: u64,
}

/// Span information for locating elements in source
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiSpan {
    pub source_id: u32,
    pub start: u64,
    pub end: u64,
}

/// A spanned item with its location information
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiSpannedString {
    pub value: String,
    pub span: FfiSpan,
}

/// A Beancount directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiDirective {
    pub date: FfiDate,
    pub metadata: FfiMetadata,
    pub variant: FfiDirectiveVariant,
    pub span: FfiSpan,
}

/// Date representation for FFI
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiDate {
    pub year: i32,
    pub month: u8,
    pub day: u8,
}

/// Account type enum
#[derive(Debug, Clone, Copy, PartialEq, Eq, uniffi::Enum)]
pub enum FfiAccountType {
    Assets,
    Liabilities,
    Equity,
    Income,
    Expenses,
}

/// Flag enum
#[derive(Debug, Clone, PartialEq, Eq, uniffi::Enum)]
pub enum FfiFlag {
    Asterisk,
    Exclamation,
    Ampersand,
    Hash,
    Question,
    Percent,
    Letter { char: String },
}

/// Booking method enum
#[derive(Debug, Clone, Copy, PartialEq, Eq, uniffi::Enum)]
pub enum FfiBooking {
    Strict,
    StrictWithSize,
    None,
    Average,
    Fifo,
    Lifo,
    Hifo,
}

/// Directive variant enum
#[derive(Debug, Clone, uniffi::Enum)]
pub enum FfiDirectiveVariant {
    Transaction { value: FfiTransaction },
    Price { value: FfiPrice },
    Balance { value: FfiBalance },
    Open { value: FfiOpen },
    Close { value: FfiClose },
    Commodity { value: FfiCommodity },
    Pad { value: FfiPad },
    Document { value: FfiDocument },
    Note { value: FfiNote },
    Event { value: FfiEvent },
    Query { value: FfiQuery },
    Custom { value: FfiCustom },
}

/// Transaction directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiTransaction {
    pub flag: FfiFlag,
    pub payee: Option<String>,
    pub narration: Option<String>,
    pub postings: Vec<FfiPosting>,
}

/// Posting within a transaction
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiPosting {
    pub flag: Option<FfiFlag>,
    pub account: String,
    pub account_type: FfiAccountType,
    pub amount: Option<String>,
    pub currency: Option<String>,
    pub cost_spec: Option<FfiCostSpec>,
    pub price_annotation: Option<FfiPriceSpec>,
    pub metadata: FfiMetadata,
    pub span: FfiSpan,
}

/// Cost specification
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiCostSpec {
    pub per_unit: Option<String>,
    pub total: Option<String>,
    pub currency: Option<String>,
    pub date: Option<FfiDate>,
    pub label: Option<String>,
    pub merge: bool,
}

/// Price specification
#[derive(Debug, Clone, uniffi::Enum)]
pub enum FfiPriceSpec {
    Unspecified,
    BareCurrency { currency: String },
    BareAmount { amount: String, is_total: bool },
    CurrencyAmount { amount: String, currency: String, is_total: bool },
}

/// Price directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiPrice {
    pub currency: String,
    pub amount: String,
    pub amount_currency: String,
}

/// Balance directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiBalance {
    pub account: String,
    pub account_type: FfiAccountType,
    pub amount: String,
    pub currency: String,
    pub tolerance: Option<String>,
}

/// Open directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiOpen {
    pub account: String,
    pub account_type: FfiAccountType,
    pub currencies: Vec<String>,
    pub booking: Option<FfiBooking>,
}

/// Close directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiClose {
    pub account: String,
    pub account_type: FfiAccountType,
}

/// Commodity directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiCommodity {
    pub currency: String,
}

/// Pad directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiPad {
    pub account: String,
    pub account_type: FfiAccountType,
    pub source_account: String,
    pub source_account_type: FfiAccountType,
}

/// Document directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiDocument {
    pub account: String,
    pub account_type: FfiAccountType,
    pub path: String,
}

/// Note directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiNote {
    pub account: String,
    pub account_type: FfiAccountType,
    pub comment: String,
}

/// Event directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiEvent {
    pub event_type: String,
    pub description: String,
}

/// Query directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiQuery {
    pub name: String,
    pub content: String,
}

/// Custom directive
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiCustom {
    pub type_name: String,
    pub values: Vec<FfiMetaValue>,
}

/// Metadata attached to directives and postings
#[derive(Debug, Clone, Default, uniffi::Record)]
pub struct FfiMetadata {
    pub key_values: Vec<FfiKeyValue>,
    pub tags: Vec<String>,
    pub links: Vec<String>,
}

/// Key-value pair in metadata
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiKeyValue {
    pub key: String,
    pub value: FfiMetaValue,
}

/// Metadata value types
#[derive(Debug, Clone, uniffi::Enum)]
pub enum FfiMetaValue {
    String { value: String },
    Currency { value: String },
    Account { value: String },
    Tag { value: String },
    Link { value: String },
    Date { value: FfiDate },
    Bool { value: bool },
    Null,
    Number { value: String },
    Amount { number: String, currency: String },
}

/// Plugin declaration
#[derive(Debug, Clone, uniffi::Record)]
pub struct FfiPlugin {
    pub module_name: String,
    pub config: Option<String>,
}

/// Parsing options
#[derive(Debug, Clone, Default, uniffi::Record)]
pub struct FfiOptions {
    pub title: Option<String>,
    pub operating_currencies: Vec<String>,
    pub render_commas: Option<bool>,
    pub booking_method: Option<FfiBooking>,
    pub documents: Vec<String>,
}
