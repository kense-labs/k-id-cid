namespace id_cid;
import std;
import .internal.digest_sha2;
const ALPH: u8[32] = [
    'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p',
    'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z', '2', '3', '4', '5', '6', '7',
];
const DEC_B32: i64[128] = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, 26, 27, 28, 29, 30, 31, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, -1, -1, -1, -1, -1,
];
inline fn cid_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported codec"; } if rc == 2 { return "invalid text"; } if rc == 3 { return "unsupported CID or multihash"; } return "content mismatch"; }
// CIDv1, raw content, SHA2-256, lowercase unpadded Base32.
inline fn content_id(data: const u8[:], codec: i64, out: u8[>..]&) -> i64 {
    if codec != 85 { return 1; }
    let hash = digest_sha2::sha256(data); let bytes = str("\x01\x55\x12\x20", hash[..]);
    var buf: u8[59] = [0; 59]; buf[0] = 98; var pos = 1; var acc = 0; var bits = 0;
    for b in bytes {
        acc = (acc << 8) | b; bits += 8;
        while bits >= 5 { bits -= 5; let p0 = pos; if p0 >= 0 && p0 < 59 { buf[p0] = ALPH[(acc >> bits) & 31]; } pos += 1; }
        acc &= (1 << bits) - 1;
    }
    let p1 = pos;
    if bits != 0 && p1 >= 0 && p1 < 59 { buf[p1] = ALPH[(acc << (5 - bits)) & 31]; pos += 1; }
    let end = if pos < 0 { 0 } else if pos > 59 { 59 } else { pos };
    out.append(buf[0..end]); return 0;
}
inline fn decode(src: const u8[:], out: u8[>..]&) -> i64 {
    if src.len != 59 || src[0] != 98 { return 2; }
    var bytes: u8[36] = [0; 36]; var bpos = 0; var acc = 0; var bits = 0;
    for c in src[1..] {
        let v = if c < 128 { DEC_B32[(c as i64) & 127] } else { -1 };
        if v < 0 { return 2; }
        acc = (acc << 5) | v; bits += 5;
        if bits >= 8 { bits -= 8; if bpos < 36 { bytes[bpos] = (acc >> bits) as u8; } bpos += 1; acc &= (1 << bits) - 1; }
    }
    if acc != 0 { return 2; }
    if bytes[0] != 1 || bytes[1] != 85 || bytes[2] != 18 || bytes[3] != 32 { return 3; }
    out.append(bytes[4..36]); return 0;
}
inline fn verify_content(src: const u8[:], data: const u8[:]) -> i64 {
    var bytes = str(""); let rc = decode(src, bytes); if rc != 0 { return rc; }
    let hash = digest_sha2::sha256(data); return if hash[..] == bytes[..] { 0 } else { 4 };
}
