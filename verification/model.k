import std;
import pqc_bike from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let lvls: i64[4] = [0, 1, 3, 5];
    var idx: i64 = 0;
    for li in 0..4 {
        let lvl = lvls[li];
        let valid_l = lvl == 1 || lvl == 3 || lvl == 5;
        for wt_mode in 0..2 {
            for max_it in 0..3 {
                for pos in 0..2 {
                    let e0: u64 = if wt_mode == 0 { (1 << (pos * 7 + 1)) } else { (1 << (pos * 5 + 2)) | (1 << (pos * 5 + 16)) };
                    let e1: u64 = if wt_mode == 0 { (1 << (pos * 6 + 3)) } else { 0 };
                    let res = pqc_bike::qc_decode(lvl, e0, e1, max_it);
                    let exp = valid_l && max_it >= 1;
                    let post = if exp {
                        res.rc == 0 && res.residual_weight == 0 && res.recovered_e0 == e0 && res.recovered_e1 == e1
                    } else if !valid_l {
                        res.rc == 1
                    } else {
                        res.rc == 2 && res.residual_weight > 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
