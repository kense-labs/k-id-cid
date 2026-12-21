namespace id_cid;
import std;
import .internal.digest_sha2;

const CODEC_RAW: i64 = 85;
let ALPH: u8[32] = [
    'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p',
    'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z', '2', '3', '4', '5', '6', '7',
];
let DEC_B32: i64[128] = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, 26, 27, 28, 29, 30, 31, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, -1, -1, -1, -1, -1,
];

inline fn cid_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported codec"; }
    if rc == 2 { return "invalid text"; }
    if rc == 3 { return "unsupported CID or multihash"; }
    return "content mismatch";
}

inline fn encode_raw36(bytes: const u8[:], out: u8[>..]&) {
    var buf: u8[59] = [0; 59];
    buf[0] = 98;
    for g in 7 {
        let o = g * 5;
        let v: u64 = ((bytes[o] as u64) << 32) | ((bytes[o + 1] as u64) << 24) |
                     ((bytes[o + 2] as u64) << 16) | ((bytes[o + 3] as u64) << 8) | bytes[o + 4];
        let p = 1 + g * 8;
        buf[p] = ALPH[((v >> 35) & 31) as! i64];
        buf[p + 1] = ALPH[((v >> 30) & 31) as! i64];
        buf[p + 2] = ALPH[((v >> 25) & 31) as! i64];
        buf[p + 3] = ALPH[((v >> 20) & 31) as! i64];
        buf[p + 4] = ALPH[((v >> 15) & 31) as! i64];
        buf[p + 5] = ALPH[((v >> 10) & 31) as! i64];
        buf[p + 6] = ALPH[((v >> 5) & 31) as! i64];
        buf[p + 7] = ALPH[(v & 31) as! i64];
    }
    let last = bytes[35];
    buf[57] = ALPH[(last >> 3) as i64];
    buf[58] = ALPH[((last & 7) << 2) as i64];
    out.append(buf[..]);
}

inline fn dec_b32(c: u8) -> i64 {
    return if c < 128 { DEC_B32[(c as i64) & 127] } else { -1 };
}

inline fn from_digest(digest: const u8[:], codec: i64, out: u8[>..]&) -> i64 {
    if codec != CODEC_RAW { return 1; }
    if digest.len != 32 { return 3; }
    var bytes: u8[36] = [0; 36];
    bytes[0] = 1;
    bytes[1] = 85;
    bytes[2] = 18;
    bytes[3] = 32;
    for i in 32 { bytes[4 + i] = digest[i]; }
    encode_raw36(bytes[..], out);
    return 0;
}

// CIDv1, raw content, SHA2-256, lowercase unpadded Base32.
inline fn content_id(data: const u8[:], codec: i64, out: u8[>..]&) -> i64 {
    if codec != CODEC_RAW { return 1; }
    let hash = digest_sha2::sha256(data);
    return from_digest(hash[..], codec, out);
}

inline fn to_bytes(src: const u8[:], out: u8[:]) -> i64 {
    if src.len != 59 || src[0] != 98 { return 2; }
    if out.len != 36 { return 3; }
    var bytes: u8[36] = [0; 36];
    var bad: i64 = 0;
    for g in 7 {
        let p = 1 + g * 8;
        let d0 = dec_b32(src[p]);
        let d1 = dec_b32(src[p + 1]);
        let d2 = dec_b32(src[p + 2]);
        let d3 = dec_b32(src[p + 3]);
        let d4 = dec_b32(src[p + 4]);
        let d5 = dec_b32(src[p + 5]);
        let d6 = dec_b32(src[p + 6]);
        let d7 = dec_b32(src[p + 7]);
        bad |= d0 | d1 | d2 | d3 | d4 | d5 | d6 | d7;
        let v = (d0 << 35) | (d1 << 30) | (d2 << 25) | (d3 << 20) | (d4 << 15) | (d5 << 10) | (d6 << 5) | d7;
        let o = g * 5;
        bytes[o] = ((v >> 32) & 255) as! u8;
        bytes[o + 1] = ((v >> 24) & 255) as! u8;
        bytes[o + 2] = ((v >> 16) & 255) as! u8;
        bytes[o + 3] = ((v >> 8) & 255) as! u8;
        bytes[o + 4] = (v & 255) as! u8;
    }
    let e0 = dec_b32(src[57]);
    let e1 = dec_b32(src[58]);
    bad |= e0 | e1;
    if bad < 0 || (e1 & 3) != 0 { return 2; }
    bytes[35] = (((e0 << 3) | (e1 >> 2)) & 255) as! u8;
    if bytes[0] != 1 || bytes[1] != 85 || bytes[2] != 18 || bytes[3] != 32 { return 3; }
    for i in 36 { out[i] = bytes[i]; }
    return 0;
}

inline fn from_bytes(raw: const u8[:], out: u8[>..]&) -> i64 {
    if raw.len != 36 || raw[0] != 1 || raw[1] != 85 || raw[2] != 18 || raw[3] != 32 { return 3; }
    encode_raw36(raw, out);
    return 0;
}

inline fn decode(src: const u8[:], out: u8[>..]&) -> i64 {
    var bytes: u8[36] = [0; 36];
    let rc = to_bytes(src, bytes[..]);
    if rc != 0 { return rc; }
    out.append(bytes[4..36]);
    return 0;
}

inline fn is_valid(src: const u8[:]) -> bool {
    var bytes: u8[36] = [0; 36];
    return to_bytes(src, bytes[..]) == 0;
}

inline fn codec_of(src: const u8[:]) -> i64 {
    var bytes: u8[36] = [0; 36];
    if to_bytes(src, bytes[..]) != 0 { return -1; }
    return bytes[1] as i64;
}

inline fn verify_content(src: const u8[:], data: const u8[:]) -> i64 {
    var bytes: u8[36] = [0; 36];
    let rc = to_bytes(src, bytes[..]);
    if rc != 0 { return rc; }
    let hash = digest_sha2::sha256(data);
    for i in 32 {
        if hash[i] != bytes[4 + i] { return 4; }
    }
    return 0;
}
