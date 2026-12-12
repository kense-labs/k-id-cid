namespace id_cid;
import std;
import .internal.digest_sha2;
let alphabet = "abcdefghijklmnopqrstuvwxyz234567";
fn cid_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported codec"; } if rc == 2 { return "invalid text"; } if rc == 3 { return "unsupported CID or multihash"; } return "content mismatch"; }
// CIDv1, raw content, SHA2-256, lowercase unpadded Base32.
fn content_id(data: const u8[:], codec: i64, out: u8[>..]&) -> i64 {
    if codec != 85 { return 1; }
    let hash = digest_sha2::sha256(data); let bytes = str("\x01\x55\x12\x20", hash[..]);
    out.push(98); var acc = 0; var bits = 0;
    for b in bytes {
        acc = (acc << 8) | b; bits += 8; while bits >= 5 { bits -= 5; out.push(alphabet[(acc >> bits) & 31]); } acc &= (1 << bits) - 1;
    }
    if bits != 0 { out.push(alphabet[acc << (5 - bits)]); } return 0;
}
fn decode(src: const u8[:], out: u8[>..]&) -> i64 {
    if src.len != 59 || src[0] != 98 { return 2; }
    var bytes = str(""); var acc = 0; var bits = 0;
    for c in src[1..] {
        var v = -1; for j in 32 { if c == alphabet[j] { v = j; break; } } if v < 0 { return 2; }
        acc = (acc << 5) | v; bits += 5;
        if bits >= 8 { bits -= 8; bytes.push((acc >> bits) as u8); acc &= (1 << bits) - 1; }
    }
    if acc != 0 { return 2; }
    if bytes[0..4] != "\x01\x55\x12\x20" { return 3; }
    out.append(bytes[4..]); return 0;
}
fn verify_content(src: const u8[:], data: const u8[:]) -> i64 {
    var bytes = str(""); let rc = decode(src, bytes); if rc != 0 { return rc; }
    let hash = digest_sha2::sha256(data); return if hash[..] == bytes[..] { 0 } else { 4 };
}
