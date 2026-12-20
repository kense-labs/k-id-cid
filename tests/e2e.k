import std;
import id_cid from "..";
fn main() {
    let zero = "bafkreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku"; var out = str("");
    assert(id_cid::content_id("", 85, out) == 0 && out[..] == zero && id_cid::verify_content(zero, "") == 0);
    assert(id_cid::cid_diagnostic(id_cid::verify_content(zero, "x")) == "content mismatch");
    assert(id_cid::content_id("x", 0, out) == 1 && out[..] == zero);
    var raw = str("!"); assert(id_cid::decode("bad", raw) == 2 && raw[..] == "!");
    var altered = str(zero); altered[1] = 99; assert(id_cid::decode(altered, raw) == 3 && raw[..] == "!");
    altered[1] = 97; altered[58] = 118; assert(id_cid::decode(altered, raw) == 2 && raw[..] == "!");
    var b = str(""); assert(id_cid::content_id("中\x00", 85, b) == 0 && id_cid::verify_content(b, "中\x00") == 0 && out[..] == zero);
    var long_data = str(""); for i in 120 { long_data.push(97); }
    var c120 = str(""); assert(id_cid::content_id(long_data, 85, c120) == 0 && id_cid::verify_content(c120, long_data) == 0);
    print("E2E OK");
}
