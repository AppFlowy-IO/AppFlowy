use crate::parser::parse_to_html_text::utils::{assert_document_html_eq, assert_document_text_eq};
use flowy_document::parser::parser_entities::InsertDelta;
use serde_json::json;

macro_rules! generate_test_cases {
    ($($block_ty:ident),*) => {
        [
            $(
                (
                    include_str!(concat!("../../assets/json/", stringify!($block_ty), ".json")),
                    include_str!(concat!("../../assets/html/", stringify!($block_ty), ".html")),
                    include_str!(concat!("../../assets/text/", stringify!($block_ty), ".txt")),
                )
            ),*
        ]
    };
}

#[tokio::test]
async fn block_tests() {
  let test_cases = generate_test_cases!(
    heading,
    callout,
    paragraph,
    divider,
    image,
    math_equation,
    code,
    bulleted_list,
    numbered_list,
    todo_list,
    toggle_list,
    quote
  );
  for (json_data, expect_html, expect_text) in test_cases.iter() {
    assert_document_html_eq(json_data, expect_html);
    assert_document_text_eq(json_data, expect_text);
  }
}

fn insert_delta(insert: &str, attributes: Option<serde_json::Value>) -> InsertDelta {
  InsertDelta {
    insert: insert.to_string(),
    attributes: attributes.map(|attrs| serde_json::from_value(attrs).unwrap()),
  }
}

#[test]
fn insert_delta_to_html_escapes_html_special_characters() {
  let delta = insert_delta("5 < 6 & 7 > 3 <script>alert('x')</script>", None);
  assert_eq!(
    delta.to_html(),
    "5 &lt; 6 &amp; 7 &gt; 3 &lt;script&gt;alert('x')&lt;/script&gt;"
  );
}

#[test]
fn insert_delta_to_html_closes_code_tag_only_when_opened() {
  let code_false = insert_delta("plain", Some(json!({ "code": false })));
  assert_eq!(code_false.to_html(), "plain");

  let code_non_bool = insert_delta("plain", Some(json!({ "code": "false" })));
  assert_eq!(code_non_bool.to_html(), "plain");

  let code_true = insert_delta("x < y", Some(json!({ "code": true })));
  assert_eq!(code_true.to_html(), "<code>x &lt; y</code>");

  let bold_with_code_false = insert_delta("text", Some(json!({ "bold": true, "code": false })));
  assert_eq!(
    bold_with_code_false.to_html(),
    "<span style=\"font-weight: bold;\">text</span>"
  );
}

#[test]
fn insert_delta_to_html_keeps_plain_text_unchanged() {
  let delta = insert_delta("plain text 123", None);
  assert_eq!(delta.to_html(), "plain text 123");
}

#[test]
fn insert_delta_to_html_escapes_href_attributes() {
  let href = "https://example.com/?a=1&b=\"quoted\"<x>";
  let delta = insert_delta("link", Some(json!({ "href": href })));
  assert_eq!(
    delta.to_html(),
    "<a href=\"https://example.com/?a=1&amp;b=&quot;quoted&quot;&lt;x&gt;\">link</a>"
  );

  let relative = insert_delta("relative", Some(json!({ "href": "/docs?x=1&y=2#top" })));
  assert_eq!(
    relative.to_html(),
    "<a href=\"/docs?x=1&amp;y=2#top\">relative</a>"
  );
}

#[test]
fn insert_delta_to_html_skips_unsafe_href_schemes() {
  for href in [
    "javascript:alert(1)",
    "JaVaScRiPt:alert(1)",
    "java\nscript:alert(1)",
    "data:text/html,<script>alert(1)</script>",
    "vbscript:msgbox(1)",
  ] {
    let delta = insert_delta("click", Some(json!({ "href": href })));
    assert_eq!(
      delta.to_html(),
      "click",
      "href should be rejected: {href:?}"
    );
  }
}

#[test]
fn insert_delta_to_html_allows_safe_href_schemes() {
  for href in [
    "https://example.com",
    "http://example.com",
    "mailto:user@example.com",
    "tel:+123456",
    "/relative/path",
    "#anchor",
    "?q=1",
  ] {
    let delta = insert_delta("link", Some(json!({ "href": href })));
    assert!(
      delta.to_html().starts_with("<a href=\"") && delta.to_html().ends_with("</a>"),
      "href should be allowed: {href:?}"
    );
  }
}

#[test]
fn document_html_escapes_delta_text_and_respects_code_attribute() {
  let json = r#"{
    "type": "page",
    "data": {},
    "children": [{
      "type": "paragraph",
      "data": {
        "delta": [
          { "insert": "1 < 2 & 3 > 2 " },
          { "attributes": { "code": false }, "insert": "<script>alert('x')</script>" },
          { "attributes": { "code": true }, "insert": "x < y" }
        ]
      }
    }]
  }"#;
  assert_document_html_eq(
    json,
    "<meta charset=\"UTF-8\"><p>1 &lt; 2 &amp; 3 &gt; 2 &lt;script&gt;alert('x')&lt;/script&gt;<code>x &lt; y</code></p>",
  );
  assert_document_text_eq(json, "1 < 2 & 3 > 2 <script>alert('x')</script>x < y\n");
}
