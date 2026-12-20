import std;
import pqc_bike from "..";

fn main() {
    // 01. Valid BIKE L1/L3/L5 quasi-cyclic bit-flipping recovery of sparse (e0, e1)
    let e0: u64 = (1 << 2) | (1 << 17);
    let e1: u64 = 0;
    let r1 = pqc_bike::qc_decode(1, e0, e1, 3);
    assert(r1.ok && r1.rc == 0 && r1.residual_weight == 0 && r1.recovered_e0 == e0 && r1.recovered_e1 == e1 && r1.iterations >= 1);

    let r5 = pqc_bike::qc_decode(5, 1 << 5, 1 << 20, 2);
    assert(r5.ok && r5.recovered_e0 == (1 << 5) && r5.recovered_e1 == (1 << 20));

    // 02. Zero iteration budget fails to converge with diagnostic
    let fail = pqc_bike::qc_decode(1, e0, e1, 0);
    assert(!fail.ok && fail.rc == 2 && fail.residual_weight > 0);
    assert(pqc_bike::bike_diagnostic(fail.rc) == "BIKE bit-flipping decoder failed to converge within max_iters");

    // 03. Unsupported BIKE level rejected
    let bad = pqc_bike::qc_decode(2, e0, e1, 3);
    assert(!bad.ok && bad.rc == 1);
    assert(pqc_bike::bike_diagnostic(99) == "unknown bike error");
    print("E2E OK");
}
