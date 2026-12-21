import std;
import id_cid from "..";
fn main() {
    let zero = "bafkreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku"; var out = str("");
    assert(id_cid::content_id("", 85, out) == 0 && out[..] == zero && id_cid::verify_content(zero, "") == 0);
    assert(id_cid::is_valid(zero) && !id_cid::is_valid("bad") && id_cid::codec_of(zero) == 85 && id_cid::codec_of("bad") == -1);
    var raw36: u8[36] = [0; 36];
    assert(id_cid::to_bytes(zero, raw36) == 0);
    var rebuilt = str("");
    assert(id_cid::from_bytes(raw36, rebuilt) == 0 && rebuilt[..] == zero);
    var from_d = str("");
    assert(id_cid::from_digest(raw36[4..36], 85, from_d) == 0 && from_d[..] == zero);
    assert(id_cid::from_digest(raw36[4..35], 85, from_d) == 3 && id_cid::from_digest(raw36[4..36], 0, from_d) == 1);
    var short_out: u8[35] = [0; 35];
    assert(id_cid::to_bytes(zero, short_out) == 3 && id_cid::from_bytes(raw36[0..35], rebuilt) == 3);
    var bad_raw: u8[36] = [0; 36]; for i in 36 { bad_raw[i] = raw36[i]; } bad_raw[1] = 0x70;
    assert(id_cid::from_bytes(bad_raw, rebuilt) == 3 && rebuilt[..] == zero);
    var hi = str(zero); hi[30] = 200; assert(!id_cid::is_valid(hi) && id_cid::to_bytes(hi, raw36) == 2);
    var tail_bits = str(zero); tail_bits[58] = 98; assert(!id_cid::is_valid(tail_bits) && id_cid::codec_of(tail_bits) == -1);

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
