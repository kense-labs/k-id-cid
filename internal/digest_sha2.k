namespace digest_sha2;

import std;

let SHA256_K: u32[64] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

struct Sha256 {
    h: u32[8] = [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    ],
    buf:         u8[64] = [0; 64],
    buf_len:     i64    = 0,
    total_bytes: u64    = 0,
}

fn sha256_init() -> Sha256 {
    return Sha256 { .. };
}

inline fn load_be32(b: const u8[:], o: i64) -> u32 {
    return ((b[o] as u32) << 24) | ((b[o + 1] as u32) << 16) | ((b[o + 2] as u32) << 8) | b[o + 3];
}

inline fn sha256_compress(hs: u32[8]&, blk: const u8[:]) {
    let b0 = blk[0..64];
    var w0:  u32 = load_be32(b0, 0);  var w1: u32 = load_be32(b0, 4);
    var w2:  u32 = load_be32(b0, 8);  var w3: u32 = load_be32(b0, 12);
    var w4:  u32 = load_be32(b0, 16); var w5: u32 = load_be32(b0, 20);
    var w6:  u32 = load_be32(b0, 24); var w7: u32 = load_be32(b0, 28);
    var w8:  u32 = load_be32(b0, 32); var w9: u32 = load_be32(b0, 36);
    var w10: u32 = load_be32(b0, 40); var w11: u32 = load_be32(b0, 44);
    var w12: u32 = load_be32(b0, 48); var w13: u32 = load_be32(b0, 52);
    var w14: u32 = load_be32(b0, 56); var w15: u32 = load_be32(b0, 60);
    var a:   u32 = hs[0]; var b: u32 = hs[1]; var c: u32 = hs[2]; var d: u32 = hs[3];
    var e:   u32 = hs[4]; var f: u32 = hs[5]; var g: u32 = hs[6]; var h: u32 = hs[7];
    var t1:  u32 = 0;
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0x428a2f98 + w0; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0x71374491 + w1; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0xb5c0fbcf + w2; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0xe9b5dba5 + w3; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0x3956c25b + w4; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0x59f111f1 + w5; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0x923f82a4 + w6; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0xab1c5ed5 + w7; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0xd807aa98 + w8; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0x12835b01 + w9; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0x243185be + w10; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0x550c7dc3 + w11; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0x72be5d74 + w12; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0x80deb1fe + w13; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0x9bdc06a7 + w14; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0xc19bf174 + w15; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    w0 += (rotr(w1, 7) ^ rotr(w1, 18) ^ (w1 >> 3)) + w9 + (rotr(w14, 17) ^ rotr(w14, 19) ^ (w14 >> 10));
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0xe49b69c1 + w0; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    w1 += (rotr(w2, 7) ^ rotr(w2, 18) ^ (w2 >> 3)) + w10 + (rotr(w15, 17) ^ rotr(w15, 19) ^ (w15 >> 10));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0xefbe4786 + w1; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    w2 += (rotr(w3, 7) ^ rotr(w3, 18) ^ (w3 >> 3)) + w11 + (rotr(w0, 17) ^ rotr(w0, 19) ^ (w0 >> 10));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0x0fc19dc6 + w2; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    w3 += (rotr(w4, 7) ^ rotr(w4, 18) ^ (w4 >> 3)) + w12 + (rotr(w1, 17) ^ rotr(w1, 19) ^ (w1 >> 10));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0x240ca1cc + w3; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    w4 += (rotr(w5, 7) ^ rotr(w5, 18) ^ (w5 >> 3)) + w13 + (rotr(w2, 17) ^ rotr(w2, 19) ^ (w2 >> 10));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0x2de92c6f + w4; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    w5 += (rotr(w6, 7) ^ rotr(w6, 18) ^ (w6 >> 3)) + w14 + (rotr(w3, 17) ^ rotr(w3, 19) ^ (w3 >> 10));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0x4a7484aa + w5; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    w6 += (rotr(w7, 7) ^ rotr(w7, 18) ^ (w7 >> 3)) + w15 + (rotr(w4, 17) ^ rotr(w4, 19) ^ (w4 >> 10));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0x5cb0a9dc + w6; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    w7 += (rotr(w8, 7) ^ rotr(w8, 18) ^ (w8 >> 3)) + w0 + (rotr(w5, 17) ^ rotr(w5, 19) ^ (w5 >> 10));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0x76f988da + w7; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    w8 += (rotr(w9, 7) ^ rotr(w9, 18) ^ (w9 >> 3)) + w1 + (rotr(w6, 17) ^ rotr(w6, 19) ^ (w6 >> 10));
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0x983e5152 + w8; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    w9 += (rotr(w10, 7) ^ rotr(w10, 18) ^ (w10 >> 3)) + w2 + (rotr(w7, 17) ^ rotr(w7, 19) ^ (w7 >> 10));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0xa831c66d + w9; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    w10 += (rotr(w11, 7) ^ rotr(w11, 18) ^ (w11 >> 3)) + w3 + (rotr(w8, 17) ^ rotr(w8, 19) ^ (w8 >> 10));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0xb00327c8 + w10; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    w11 += (rotr(w12, 7) ^ rotr(w12, 18) ^ (w12 >> 3)) + w4 + (rotr(w9, 17) ^ rotr(w9, 19) ^ (w9 >> 10));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0xbf597fc7 + w11; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    w12 += (rotr(w13, 7) ^ rotr(w13, 18) ^ (w13 >> 3)) + w5 + (rotr(w10, 17) ^ rotr(w10, 19) ^ (w10 >> 10));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0xc6e00bf3 + w12; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    w13 += (rotr(w14, 7) ^ rotr(w14, 18) ^ (w14 >> 3)) + w6 + (rotr(w11, 17) ^ rotr(w11, 19) ^ (w11 >> 10));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0xd5a79147 + w13; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    w14 += (rotr(w15, 7) ^ rotr(w15, 18) ^ (w15 >> 3)) + w7 + (rotr(w12, 17) ^ rotr(w12, 19) ^ (w12 >> 10));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0x06ca6351 + w14; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    w15 += (rotr(w0, 7) ^ rotr(w0, 18) ^ (w0 >> 3)) + w8 + (rotr(w13, 17) ^ rotr(w13, 19) ^ (w13 >> 10));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0x14292967 + w15; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    w0 += (rotr(w1, 7) ^ rotr(w1, 18) ^ (w1 >> 3)) + w9 + (rotr(w14, 17) ^ rotr(w14, 19) ^ (w14 >> 10));
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0x27b70a85 + w0; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    w1 += (rotr(w2, 7) ^ rotr(w2, 18) ^ (w2 >> 3)) + w10 + (rotr(w15, 17) ^ rotr(w15, 19) ^ (w15 >> 10));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0x2e1b2138 + w1; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    w2 += (rotr(w3, 7) ^ rotr(w3, 18) ^ (w3 >> 3)) + w11 + (rotr(w0, 17) ^ rotr(w0, 19) ^ (w0 >> 10));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0x4d2c6dfc + w2; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    w3 += (rotr(w4, 7) ^ rotr(w4, 18) ^ (w4 >> 3)) + w12 + (rotr(w1, 17) ^ rotr(w1, 19) ^ (w1 >> 10));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0x53380d13 + w3; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    w4 += (rotr(w5, 7) ^ rotr(w5, 18) ^ (w5 >> 3)) + w13 + (rotr(w2, 17) ^ rotr(w2, 19) ^ (w2 >> 10));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0x650a7354 + w4; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    w5 += (rotr(w6, 7) ^ rotr(w6, 18) ^ (w6 >> 3)) + w14 + (rotr(w3, 17) ^ rotr(w3, 19) ^ (w3 >> 10));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0x766a0abb + w5; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    w6 += (rotr(w7, 7) ^ rotr(w7, 18) ^ (w7 >> 3)) + w15 + (rotr(w4, 17) ^ rotr(w4, 19) ^ (w4 >> 10));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0x81c2c92e + w6; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    w7 += (rotr(w8, 7) ^ rotr(w8, 18) ^ (w8 >> 3)) + w0 + (rotr(w5, 17) ^ rotr(w5, 19) ^ (w5 >> 10));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0x92722c85 + w7; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    w8 += (rotr(w9, 7) ^ rotr(w9, 18) ^ (w9 >> 3)) + w1 + (rotr(w6, 17) ^ rotr(w6, 19) ^ (w6 >> 10));
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0xa2bfe8a1 + w8; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    w9 += (rotr(w10, 7) ^ rotr(w10, 18) ^ (w10 >> 3)) + w2 + (rotr(w7, 17) ^ rotr(w7, 19) ^ (w7 >> 10));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0xa81a664b + w9; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    w10 += (rotr(w11, 7) ^ rotr(w11, 18) ^ (w11 >> 3)) + w3 + (rotr(w8, 17) ^ rotr(w8, 19) ^ (w8 >> 10));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0xc24b8b70 + w10; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    w11 += (rotr(w12, 7) ^ rotr(w12, 18) ^ (w12 >> 3)) + w4 + (rotr(w9, 17) ^ rotr(w9, 19) ^ (w9 >> 10));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0xc76c51a3 + w11; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    w12 += (rotr(w13, 7) ^ rotr(w13, 18) ^ (w13 >> 3)) + w5 + (rotr(w10, 17) ^ rotr(w10, 19) ^ (w10 >> 10));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0xd192e819 + w12; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    w13 += (rotr(w14, 7) ^ rotr(w14, 18) ^ (w14 >> 3)) + w6 + (rotr(w11, 17) ^ rotr(w11, 19) ^ (w11 >> 10));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0xd6990624 + w13; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    w14 += (rotr(w15, 7) ^ rotr(w15, 18) ^ (w15 >> 3)) + w7 + (rotr(w12, 17) ^ rotr(w12, 19) ^ (w12 >> 10));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0xf40e3585 + w14; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    w15 += (rotr(w0, 7) ^ rotr(w0, 18) ^ (w0 >> 3)) + w8 + (rotr(w13, 17) ^ rotr(w13, 19) ^ (w13 >> 10));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0x106aa070 + w15; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    w0 += (rotr(w1, 7) ^ rotr(w1, 18) ^ (w1 >> 3)) + w9 + (rotr(w14, 17) ^ rotr(w14, 19) ^ (w14 >> 10));
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0x19a4c116 + w0; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    w1 += (rotr(w2, 7) ^ rotr(w2, 18) ^ (w2 >> 3)) + w10 + (rotr(w15, 17) ^ rotr(w15, 19) ^ (w15 >> 10));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0x1e376c08 + w1; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    w2 += (rotr(w3, 7) ^ rotr(w3, 18) ^ (w3 >> 3)) + w11 + (rotr(w0, 17) ^ rotr(w0, 19) ^ (w0 >> 10));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0x2748774c + w2; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    w3 += (rotr(w4, 7) ^ rotr(w4, 18) ^ (w4 >> 3)) + w12 + (rotr(w1, 17) ^ rotr(w1, 19) ^ (w1 >> 10));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0x34b0bcb5 + w3; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    w4 += (rotr(w5, 7) ^ rotr(w5, 18) ^ (w5 >> 3)) + w13 + (rotr(w2, 17) ^ rotr(w2, 19) ^ (w2 >> 10));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0x391c0cb3 + w4; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    w5 += (rotr(w6, 7) ^ rotr(w6, 18) ^ (w6 >> 3)) + w14 + (rotr(w3, 17) ^ rotr(w3, 19) ^ (w3 >> 10));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0x4ed8aa4a + w5; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    w6 += (rotr(w7, 7) ^ rotr(w7, 18) ^ (w7 >> 3)) + w15 + (rotr(w4, 17) ^ rotr(w4, 19) ^ (w4 >> 10));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0x5b9cca4f + w6; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    w7 += (rotr(w8, 7) ^ rotr(w8, 18) ^ (w8 >> 3)) + w0 + (rotr(w5, 17) ^ rotr(w5, 19) ^ (w5 >> 10));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0x682e6ff3 + w7; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    w8 += (rotr(w9, 7) ^ rotr(w9, 18) ^ (w9 >> 3)) + w1 + (rotr(w6, 17) ^ rotr(w6, 19) ^ (w6 >> 10));
    t1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ ((~e) & g)) + 0x748f82ee + w8; d += t1; h = t1 + (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    w9 += (rotr(w10, 7) ^ rotr(w10, 18) ^ (w10 >> 3)) + w2 + (rotr(w7, 17) ^ rotr(w7, 19) ^ (w7 >> 10));
    t1 = g + (rotr(d, 6) ^ rotr(d, 11) ^ rotr(d, 25)) + ((d & e) ^ ((~d) & f)) + 0x78a5636f + w9; c += t1; g = t1 + (rotr(h, 2) ^ rotr(h, 13) ^ rotr(h, 22)) + ((h & a) ^ (h & b) ^ (a & b));
    w10 += (rotr(w11, 7) ^ rotr(w11, 18) ^ (w11 >> 3)) + w3 + (rotr(w8, 17) ^ rotr(w8, 19) ^ (w8 >> 10));
    t1 = f + (rotr(c, 6) ^ rotr(c, 11) ^ rotr(c, 25)) + ((c & d) ^ ((~c) & e)) + 0x84c87814 + w10; b += t1; f = t1 + (rotr(g, 2) ^ rotr(g, 13) ^ rotr(g, 22)) + ((g & h) ^ (g & a) ^ (h & a));
    w11 += (rotr(w12, 7) ^ rotr(w12, 18) ^ (w12 >> 3)) + w4 + (rotr(w9, 17) ^ rotr(w9, 19) ^ (w9 >> 10));
    t1 = e + (rotr(b, 6) ^ rotr(b, 11) ^ rotr(b, 25)) + ((b & c) ^ ((~b) & d)) + 0x8cc70208 + w11; a += t1; e = t1 + (rotr(f, 2) ^ rotr(f, 13) ^ rotr(f, 22)) + ((f & g) ^ (f & h) ^ (g & h));
    w12 += (rotr(w13, 7) ^ rotr(w13, 18) ^ (w13 >> 3)) + w5 + (rotr(w10, 17) ^ rotr(w10, 19) ^ (w10 >> 10));
    t1 = d + (rotr(a, 6) ^ rotr(a, 11) ^ rotr(a, 25)) + ((a & b) ^ ((~a) & c)) + 0x90befffa + w12; h += t1; d = t1 + (rotr(e, 2) ^ rotr(e, 13) ^ rotr(e, 22)) + ((e & f) ^ (e & g) ^ (f & g));
    w13 += (rotr(w14, 7) ^ rotr(w14, 18) ^ (w14 >> 3)) + w6 + (rotr(w11, 17) ^ rotr(w11, 19) ^ (w11 >> 10));
    t1 = c + (rotr(h, 6) ^ rotr(h, 11) ^ rotr(h, 25)) + ((h & a) ^ ((~h) & b)) + 0xa4506ceb + w13; g += t1; c = t1 + (rotr(d, 2) ^ rotr(d, 13) ^ rotr(d, 22)) + ((d & e) ^ (d & f) ^ (e & f));
    w14 += (rotr(w15, 7) ^ rotr(w15, 18) ^ (w15 >> 3)) + w7 + (rotr(w12, 17) ^ rotr(w12, 19) ^ (w12 >> 10));
    t1 = b + (rotr(g, 6) ^ rotr(g, 11) ^ rotr(g, 25)) + ((g & h) ^ ((~g) & a)) + 0xbef9a3f7 + w14; f += t1; b = t1 + (rotr(c, 2) ^ rotr(c, 13) ^ rotr(c, 22)) + ((c & d) ^ (c & e) ^ (d & e));
    w15 += (rotr(w0, 7) ^ rotr(w0, 18) ^ (w0 >> 3)) + w8 + (rotr(w13, 17) ^ rotr(w13, 19) ^ (w13 >> 10));
    t1 = a + (rotr(f, 6) ^ rotr(f, 11) ^ rotr(f, 25)) + ((f & g) ^ ((~f) & h)) + 0xc67178f2 + w15; e += t1; a = t1 + (rotr(b, 2) ^ rotr(b, 13) ^ rotr(b, 22)) + ((b & c) ^ (b & d) ^ (c & d));
    hs[0] += a; hs[1] += b; hs[2] += c; hs[3] += d;
    hs[4] += e; hs[5] += f; hs[6] += g; hs[7] += h;
}

fn sha256_block(st: Sha256&, blk: const u8[:]) {
    sha256_compress(st.h, blk);
}

fn sha256_update(st: Sha256&, data: const u8[:]) {
    var pos: i64 = 0;
    st.total_bytes = st.total_bytes + (data.len as u64);
    while pos + 64 <= data.len {
        sha256_block(st, data[pos..pos + 64]);
        pos += 64;
    }
    while pos < data.len {
        st.buf[st.buf_len] = data[pos];
        st.buf_len += 1;
        pos += 1;
    }
}

fn sha256_final(st: Sha256&) -> u8[32] {
    let bits = st.total_bytes * 8;
    st.buf[st.buf_len] = 0x80;
    st.buf_len += 1;
    if st.buf_len > 56 {
        while st.buf_len < 64 {
            st.buf[st.buf_len] = 0;
            st.buf_len += 1;
        }
        sha256_block(st, st.buf[..]);
        st.buf_len = 0;
    }
    while st.buf_len < 56 {
        st.buf[st.buf_len] = 0;
        st.buf_len += 1;
    }
    for i in 8 {
        let shift = (7 - i) * 8;
        st.buf[56 + i] = ((bits >> (shift as u64)) & 0xFF) as! u8;
    }
    sha256_block(st, st.buf[..]);
    var out: u8[32] = [0; 32];
    for i in 8 {
        let v = st.h[i];
        out[i * 4] = ((v >> 24) & 0xFF) as! u8;
        out[i * 4 + 1] = ((v >> 16) & 0xFF) as! u8;
        out[i * 4 + 2] = ((v >> 8) & 0xFF) as! u8;
        out[i * 4 + 3] = (v & 0xFF) as! u8;
    }
    return out;
}

inline fn sha256(data: const u8[:]) -> u8[32] {
    var h: u32[8] = [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    ];
    let n = data.len;
    let full = n - (n & 63);
    var off: i64 = 0;
    while off < full {
        sha256_compress(h, data[off..off + 64]);
        off += 64;
    }
    let rem = n - full;
    var tail: u8[128] = [0; 128];
    for i in rem { tail[i] = data[full + i]; }
    tail[rem] = 0x80;
    let tlen = if rem < 56 { 64 } else { 128 };
    let bits = (n as u64) * 8;
    for i in 8 {
        tail[tlen - 1 - i] = ((bits >> ((i * 8) as u64)) & 0xFF) as! u8;
    }
    sha256_compress(h, tail[0..64]);
    if tlen == 128 { sha256_compress(h, tail[64..128]); }
    var out: u8[32] = [0; 32];
    for i in 8 {
        let v = h[i];
        out[i * 4] = ((v >> 24) & 0xFF) as! u8;
        out[i * 4 + 1] = ((v >> 16) & 0xFF) as! u8;
        out[i * 4 + 2] = ((v >> 8) & 0xFF) as! u8;
        out[i * 4 + 3] = (v & 0xFF) as! u8;
    }
    return out;
}

fn hex_encode(data: const u8[:], out: u8[>..]&) {
    let digits = "0123456789abcdef";
    for b in data {
        out.push(digits[(b >> 4) as i64]);
        out.push(digits[(b & 15) as i64]);
    }
}

fn sha256_hex(data: const u8[:]) -> u8[>..] {
    let digest = sha256(data);
    var out: u8[>..] = [];
    hex_encode(digest[..], out);
    return out;
}
