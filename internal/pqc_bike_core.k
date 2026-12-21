namespace pqc_bike_core;

import std;

// Ring F_2[X]/(X^59 - 1) packed in lower 59 bits of u64
let R_BITS: i64 = 59;
let MASK59: u64 = 0x07FFFFFFFFFFFFFF;

let CTZ_LUT: u8[64] = [
    0, 1, 48, 2, 57, 49, 28, 3, 61, 58, 50, 42, 38, 29, 17, 4,
    62, 55, 59, 36, 53, 51, 43, 22, 45, 39, 33, 30, 24, 18, 12, 5,
    63, 47, 56, 27, 60, 41, 37, 16, 54, 35, 52, 21, 44, 32, 23, 11,
    46, 26, 40, 15, 34, 20, 31, 10, 25, 14, 19, 9, 13, 8, 7, 6,
];

inline fn rot59(a: u64, i: i64) -> u64 {
    return ((a << i) | (a >> (59 - i))) & MASK59;
}

// Sparse CTZ cyclic multiply in F_2[X]/(X^59 - 1) iterating over set bits of a_in
inline fn cyclic_mul59(a_in: u64, b_in: u64) -> u64 {
    var a = a_in & MASK59;
    let b = b_in & MASK59;
    var r: u64 = 0;
    while a != 0 {
        let lsb = a & (0 - a);
        let i = CTZ_LUT[(((lsb * 0x03f79d71b4cb0a89) >> 58) & 63) as i64] as i64;
        r ^= (b << i) | (b >> (59 - i));
        a &= a - 1;
    }
    return r & MASK59;
}

// Branchless SWAR popcount over lower 59 bits
inline fn popcount59(v_in: u64) -> i64 {
    var x = v_in & MASK59;
    x = x - ((x >> 1) & 0x5555555555555555);
    x = (x & 0x3333333333333333) + ((x >> 2) & 0x3333333333333333);
    return ((((x + (x >> 4)) & 0x0f0f0f0f0f0f0f0f) * 0x0101010101010101) >> 56) as i64;
}

// Bit-sliced parallel threshold-4 UPC across ALL 59 positions simultaneously!
inline fn thresh4_5(s0: u64, s1: u64, s2: u64, s3: u64, s4: u64) -> u64 {
    let p1 = s0 ^ s1 ^ s2;
    let c1 = (s0 & s1) | (s2 & (s0 ^ s1));
    let p2 = s3 ^ s4;
    let c2 = s3 & s4;
    return ((c1 & c2) | ((c1 | c2) & p1 & p2)) & MASK59;
}

// h0 support: {0, 13, 28, 39, 51} -> shift syn right by p == rot59(syn, 59 - p)
inline fn flip_mask_h0(syn: u64) -> u64 {
    return thresh4_5(syn, rot59(syn, 46), rot59(syn, 31), rot59(syn, 20), rot59(syn, 8));
}

// h1 support: {0, 10, 50, 52, 53} -> shift syn right by p == rot59(syn, 59 - p)
inline fn flip_mask_h1(syn: u64) -> u64 {
    return thresh4_5(syn, rot59(syn, 49), rot59(syn, 9), rot59(syn, 7), rot59(syn, 6));
}

// Disjoint Sidon sparse keys of odd weight d=5 in F_2[X]/(X^59-1)
inline fn bike_h0() -> u64 {
    return 0x0008008010002001;
}

inline fn bike_h1() -> u64 {
    return 0x0034000000000401;
}
