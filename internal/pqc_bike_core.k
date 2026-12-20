namespace pqc_bike_core;

import std;

// Ring F_2[X]/(X^59 - 1) packed in lower 59 bits of u64
let R_BITS: i64 = 59;
let MASK59: u64 = 0x07FFFFFFFFFFFFFF;

fn rot59(a: u64, i: i64) -> u64 {
    if i == 0 { return a & MASK59; }
    return ((a << i) | (a >> (59 - i))) & MASK59;
}

fn cyclic_mul59(a_in: u64, b_in: u64) -> u64 {
    let a = a_in & MASK59;
    let b = b_in & MASK59;
    var r: u64 = 0;
    for i in 0..59 {
        if ((b >> i) & 1) != 0 {
            r ^= rot59(a, i);
        }
    }
    return r & MASK59;
}

fn popcount59(v_in: u64) -> i64 {
    var v = v_in & MASK59;
    var c: i64 = 0;
    while v != 0 { v &= v - 1; c += 1; }
    return c;
}

// Compute unsatisfied parity checks (UPC) for bit position pos under sparse key h
fn upc_at(syn: u64, h: u64, pos: i64) -> i64 {
    return popcount59(syn & rot59(h, pos));
}

// Disjoint Sidon sparse keys of odd weight d=5 in F_2[X]/(X^59-1) with max auto/cross overlap == 1:
// h0 support: {0, 13, 28, 39, 51}, h1 support: {0, 10, 50, 52, 53}
fn bike_h0() -> u64 {
    return 0x0008008010002001;
}

fn bike_h1() -> u64 {
    return 0x0034000000000401;
}
