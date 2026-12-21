namespace pqc_bike;

import std;
import .internal.pqc_bike_core;

struct BikeParams {
    level:    i64  = 0,
    r_full:   i64  = 0,
    d_weight: i64  = 0,
    t_errors: i64  = 0,
    valid:    bool = false,
}

struct BikeDecodeResult {
    ok:              bool = false,
    rc:              i64  = 0,
    iterations:      i64  = 0,
    residual_weight: i64  = 0,
    recovered_e0:    u64  = 0,
    recovered_e1:    u64  = 0,
}

fn bike_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported BIKE security level (must be 1, 3, or 5)"; }
    if rc == 2 { return "BIKE bit-flipping decoder failed to converge within max_iters"; }
    return "unknown bike error";
}

inline fn params_for(level: i64) -> BikeParams {
    if level == 1 { return BikeParams { level: 1, r_full: 12323, d_weight: 71, t_errors: 134, valid: true }; }
    if level == 3 { return BikeParams { level: 3, r_full: 24659, d_weight: 103, t_errors: 199, valid: true }; }
    if level == 5 { return BikeParams { level: 5, r_full: 40973, d_weight: 137, t_errors: 264, valid: true }; }
    return BikeParams { .. };
}

// Quasi-cyclic syndrome computation s = e0*h0 + e1*h1 and bit-sliced parallel Bit-Flipping decoder
inline fn qc_decode(level: i64, orig_e0: u64, orig_e1: u64, max_iters: i64) -> BikeDecodeResult {
    let prm = params_for(level);
    if !prm.valid {
        return BikeDecodeResult { ok: false, rc: 1, .. };
    }
    let h0 = pqc_bike_core::bike_h0();
    let h1 = pqc_bike_core::bike_h1();
    let mut_e0 = orig_e0 & pqc_bike_core::MASK59;
    let mut_e1 = orig_e1 & pqc_bike_core::MASK59;
    var syn = pqc_bike_core::cyclic_mul59(mut_e0, h0) ^ pqc_bike_core::cyclic_mul59(mut_e1, h1);

    var e0:    u64 = 0;
    var e1:    u64 = 0;
    var iters: i64 = 0;

    while iters < max_iters && syn != 0 {
        let flip0 = pqc_bike_core::flip_mask_h0(syn);
        let flip1 = pqc_bike_core::flip_mask_h1(syn);
        e0 ^= flip0;
        e1 ^= flip1;
        syn ^= pqc_bike_core::cyclic_mul59(flip0, h0) ^ pqc_bike_core::cyclic_mul59(flip1, h1);
        iters += 1;
    }

    let res_wt = pqc_bike_core::popcount59(syn);
    if syn != 0 || e0 != mut_e0 || e1 != mut_e1 {
        return BikeDecodeResult { ok: false, rc: 2, iterations: iters, residual_weight: res_wt, recovered_e0: e0, recovered_e1: e1 };
    }
    return BikeDecodeResult { ok: true, rc: 0, iterations: iters, residual_weight: 0, recovered_e0: e0, recovered_e1: e1 };
}
