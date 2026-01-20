//! Conversions from beancount-parser-lima types to FFI types

use beancount_parser_lima::{
    self as parser, AccountType, Booking, DirectiveVariant, Flag, MetaValue, PriceSpec,
    ScopedExprValue, SimpleValue, Spanned,
};
use chumsky::span::Span as ChumskySpan;

use super::types::*;

impl From<parser::AccountType> for FfiAccountType {
    fn from(value: parser::AccountType) -> Self {
        match value {
            AccountType::Assets => FfiAccountType::Assets,
            AccountType::Liabilities => FfiAccountType::Liabilities,
            AccountType::Equity => FfiAccountType::Equity,
            AccountType::Income => FfiAccountType::Income,
            AccountType::Expenses => FfiAccountType::Expenses,
        }
    }
}

impl From<parser::Flag> for FfiFlag {
    fn from(value: parser::Flag) -> Self {
        match value {
            Flag::Asterisk => FfiFlag::Asterisk,
            Flag::Exclamation => FfiFlag::Exclamation,
            Flag::Ampersand => FfiFlag::Ampersand,
            Flag::Hash => FfiFlag::Hash,
            Flag::Question => FfiFlag::Question,
            Flag::Percent => FfiFlag::Percent,
            Flag::Letter(l) => FfiFlag::Letter {
                char: l.char().to_string(),
            },
        }
    }
}

impl From<parser::Booking> for FfiBooking {
    fn from(value: parser::Booking) -> Self {
        match value {
            Booking::Strict => FfiBooking::Strict,
            Booking::StrictWithSize => FfiBooking::StrictWithSize,
            Booking::None => FfiBooking::None,
            Booking::Average => FfiBooking::Average,
            Booking::Fifo => FfiBooking::Fifo,
            Booking::Lifo => FfiBooking::Lifo,
            Booking::Hifo => FfiBooking::Hifo,
        }
    }
}

impl From<time::Date> for FfiDate {
    fn from(value: time::Date) -> Self {
        FfiDate {
            year: value.year(),
            month: value.month() as u8,
            day: value.day(),
        }
    }
}

pub fn convert_span(span: &parser::Span) -> FfiSpan {
    let source_id: usize = ChumskySpan::context(span).into();
    FfiSpan {
        source_id: source_id as u32,
        start: ChumskySpan::start(span) as u64,
        end: ChumskySpan::end(span) as u64,
    }
}

pub fn convert_metadata<'a>(metadata: &parser::Metadata<'a>) -> FfiMetadata {
    FfiMetadata {
        key_values: metadata
            .key_values()
            .map(|(k, v)| FfiKeyValue {
                key: k.item().as_ref().to_string(),
                value: convert_meta_value(v.item()),
            })
            .collect(),
        tags: metadata.tags().map(|t| t.item().as_ref().to_string()).collect(),
        links: metadata.links().map(|l| l.item().as_ref().to_string()).collect(),
    }
}

pub fn convert_meta_value<'a>(value: &parser::MetaValue<'a>) -> FfiMetaValue {
    match value {
        MetaValue::Simple(simple) => convert_simple_value(simple),
        MetaValue::Amount(amount) => FfiMetaValue::Amount {
            number: amount.number().item().value().to_string(),
            currency: amount.currency().item().as_ref().to_string(),
        },
    }
}

pub fn convert_simple_value<'a>(value: &parser::SimpleValue<'a>) -> FfiMetaValue {
    match value {
        SimpleValue::String(s) => FfiMetaValue::String { value: s.to_string() },
        SimpleValue::Currency(c) => FfiMetaValue::Currency {
            value: c.as_ref().to_string(),
        },
        SimpleValue::Account(a) => FfiMetaValue::Account {
            value: a.as_ref().to_string(),
        },
        SimpleValue::Tag(t) => FfiMetaValue::Tag {
            value: t.as_ref().to_string(),
        },
        SimpleValue::Link(l) => FfiMetaValue::Link {
            value: l.as_ref().to_string(),
        },
        SimpleValue::Date(d) => FfiMetaValue::Date { value: (*d).into() },
        SimpleValue::Bool(b) => FfiMetaValue::Bool { value: *b },
        SimpleValue::Null => FfiMetaValue::Null,
        SimpleValue::Expr(e) => FfiMetaValue::Number {
            value: e.value().to_string(),
        },
    }
}

pub fn convert_directive<'a>(directive: &Spanned<parser::Directive<'a>>) -> FfiDirective {
    let span = convert_span(directive.span());
    let d = directive.item();

    FfiDirective {
        date: (*d.date().item()).into(),
        metadata: convert_metadata(d.metadata()),
        variant: convert_directive_variant(d.variant()),
        span,
    }
}

pub fn convert_directive_variant<'a>(variant: &DirectiveVariant<'a>) -> FfiDirectiveVariant {
    match variant {
        DirectiveVariant::Transaction(t) => FfiDirectiveVariant::Transaction {
            value: convert_transaction(t),
        },
        DirectiveVariant::Price(p) => FfiDirectiveVariant::Price {
            value: convert_price(p),
        },
        DirectiveVariant::Balance(b) => FfiDirectiveVariant::Balance {
            value: convert_balance(b),
        },
        DirectiveVariant::Open(o) => FfiDirectiveVariant::Open {
            value: convert_open(o),
        },
        DirectiveVariant::Close(c) => FfiDirectiveVariant::Close {
            value: convert_close(c),
        },
        DirectiveVariant::Commodity(c) => FfiDirectiveVariant::Commodity {
            value: convert_commodity(c),
        },
        DirectiveVariant::Pad(p) => FfiDirectiveVariant::Pad {
            value: convert_pad(p),
        },
        DirectiveVariant::Document(d) => FfiDirectiveVariant::Document {
            value: convert_document(d),
        },
        DirectiveVariant::Note(n) => FfiDirectiveVariant::Note {
            value: convert_note(n),
        },
        DirectiveVariant::Event(e) => FfiDirectiveVariant::Event {
            value: convert_event(e),
        },
        DirectiveVariant::Query(q) => FfiDirectiveVariant::Query {
            value: convert_query(q),
        },
        DirectiveVariant::Custom(c) => FfiDirectiveVariant::Custom {
            value: convert_custom(c),
        },
    }
}

pub fn convert_transaction<'a>(t: &parser::Transaction<'a>) -> FfiTransaction {
    FfiTransaction {
        flag: (*t.flag().item()).into(),
        payee: t.payee().map(|p| p.item().to_string()),
        narration: t.narration().map(|n| n.item().to_string()),
        postings: t.postings().map(convert_posting).collect(),
    }
}

pub fn convert_posting<'a>(posting: &Spanned<parser::Posting<'a>>) -> FfiPosting {
    let p = posting.item();
    FfiPosting {
        flag: p.flag().map(|f| (*f.item()).into()),
        account: p.account().item().as_ref().to_string(),
        account_type: p.account().item().account_type().into(),
        amount: p.amount().map(|a| a.item().value().to_string()),
        currency: p.currency().map(|c| c.item().as_ref().to_string()),
        cost_spec: p.cost_spec().map(|cs| convert_cost_spec(cs.item())),
        price_annotation: p.price_annotation().map(|pa| convert_price_spec(pa.item())),
        metadata: convert_metadata(p.metadata()),
        span: convert_span(posting.span()),
    }
}

pub fn convert_cost_spec<'a>(cs: &parser::CostSpec<'a>) -> FfiCostSpec {
    FfiCostSpec {
        per_unit: cs.per_unit().map(|p| p.item().value().to_string()),
        total: cs.total().map(|t| t.item().value().to_string()),
        currency: cs.currency().map(|c| c.item().as_ref().to_string()),
        date: cs.date().map(|d| (*d.item()).into()),
        label: cs.label().map(|l| l.item().to_string()),
        merge: cs.merge(),
    }
}

pub fn convert_price_spec<'a>(ps: &PriceSpec<'a>) -> FfiPriceSpec {
    match ps {
        PriceSpec::Unspecified => FfiPriceSpec::Unspecified,
        PriceSpec::BareCurrency(c) => FfiPriceSpec::BareCurrency {
            currency: c.as_ref().to_string(),
        },
        PriceSpec::BareAmount(a) => {
            let (value, is_total) = match a {
                ScopedExprValue::PerUnit(v) => (v.value().to_string(), false),
                ScopedExprValue::Total(v) => (v.value().to_string(), true),
            };
            FfiPriceSpec::BareAmount {
                amount: value,
                is_total,
            }
        }
        PriceSpec::CurrencyAmount(a, c) => {
            let (value, is_total) = match a {
                ScopedExprValue::PerUnit(v) => (v.value().to_string(), false),
                ScopedExprValue::Total(v) => (v.value().to_string(), true),
            };
            FfiPriceSpec::CurrencyAmount {
                amount: value,
                currency: c.as_ref().to_string(),
                is_total,
            }
        }
    }
}

pub fn convert_price<'a>(p: &parser::Price<'a>) -> FfiPrice {
    FfiPrice {
        currency: p.currency().item().as_ref().to_string(),
        amount: p.amount().item().number().item().value().to_string(),
        amount_currency: p.amount().item().currency().item().as_ref().to_string(),
    }
}

pub fn convert_balance<'a>(b: &parser::Balance<'a>) -> FfiBalance {
    let atol = b.atol().item();
    let amount = atol.amount().item();
    FfiBalance {
        account: b.account().item().as_ref().to_string(),
        account_type: b.account().item().account_type().into(),
        amount: amount.number().item().value().to_string(),
        currency: amount.currency().item().as_ref().to_string(),
        tolerance: atol.tolerance().map(|t| t.item().to_string()),
    }
}

pub fn convert_open<'a>(o: &parser::Open<'a>) -> FfiOpen {
    FfiOpen {
        account: o.account().item().as_ref().to_string(),
        account_type: o.account().item().account_type().into(),
        currencies: o.currencies().map(|c| c.item().as_ref().to_string()).collect(),
        booking: o.booking().map(|b| (*b.item()).into()),
    }
}

pub fn convert_close<'a>(c: &parser::Close<'a>) -> FfiClose {
    FfiClose {
        account: c.account().item().as_ref().to_string(),
        account_type: c.account().item().account_type().into(),
    }
}

pub fn convert_commodity<'a>(c: &parser::Commodity<'a>) -> FfiCommodity {
    FfiCommodity {
        currency: c.currency().item().as_ref().to_string(),
    }
}

pub fn convert_pad<'a>(p: &parser::Pad<'a>) -> FfiPad {
    FfiPad {
        account: p.account().item().as_ref().to_string(),
        account_type: p.account().item().account_type().into(),
        source_account: p.source().item().as_ref().to_string(),
        source_account_type: p.source().item().account_type().into(),
    }
}

pub fn convert_document<'a>(d: &parser::Document<'a>) -> FfiDocument {
    FfiDocument {
        account: d.account().item().as_ref().to_string(),
        account_type: d.account().item().account_type().into(),
        path: d.path().item().to_string(),
    }
}

pub fn convert_note<'a>(n: &parser::Note<'a>) -> FfiNote {
    FfiNote {
        account: n.account().item().as_ref().to_string(),
        account_type: n.account().item().account_type().into(),
        comment: n.comment().item().to_string(),
    }
}

pub fn convert_event<'a>(e: &parser::Event<'a>) -> FfiEvent {
    FfiEvent {
        event_type: e.event_type().item().to_string(),
        description: e.description().item().to_string(),
    }
}

pub fn convert_query<'a>(q: &parser::Query<'a>) -> FfiQuery {
    FfiQuery {
        name: q.name().item().to_string(),
        content: q.content().item().to_string(),
    }
}

pub fn convert_custom<'a>(c: &parser::Custom<'a>) -> FfiCustom {
    FfiCustom {
        type_name: c.type_().item().to_string(),
        values: c.values().map(|v| convert_meta_value(v.item())).collect(),
    }
}

pub fn convert_plugin<'a>(p: &parser::Plugin<'a>) -> FfiPlugin {
    FfiPlugin {
        module_name: p.module_name().item().to_string(),
        config: p.config().map(|c| c.item().to_string()),
    }
}

pub fn convert_options<'a>(o: &parser::Options<'a>) -> FfiOptions {
    FfiOptions {
        title: o.title().map(|t| t.item().to_string()),
        operating_currencies: o.operating_currency().map(|c| c.as_ref().to_string()).collect(),
        render_commas: o.render_commas().map(|r| *r.item()),
        booking_method: o.booking_method().map(|b| (*b.item()).into()),
        documents: o.documents().map(|d| d.to_string_lossy().to_string()).collect(),
    }
}

pub fn convert_warning(w: &parser::Warning) -> FfiWarning {
    FfiWarning {
        message: w.message().to_string(),
        reason: String::new(), // Warning doesn't expose reason publicly
        source_id: 0,
        start: 0,
        end: 0,
    }
}

pub fn convert_error(e: &parser::Error) -> FfiError {
    FfiError {
        message: e.message().to_string(),
        reason: String::new(), // Error doesn't expose reason publicly
        source_id: 0,
        start: 0,
        end: 0,
    }
}
