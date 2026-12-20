import std;
import rpc_retry from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let codes = [14, 3];
    let rems = [50, 100, 101];
    for ci in 2 {
        for idem in 2 {
            for att in 3 {
                for ri in 3 {
                    let r = rpc_retry::schedule_retry(codes[ci], idem == 1, att, 3, 50, 100, rems[ri]);
                    let delay = if att == 0 { 50 } else { 100 };
                    let exp = ci == 0 && idem == 1 && att < 2 && delay < rems[ri];
                    let post = if exp {
                        r.rc == 0 && r.should_retry && r.delay_ms == delay && r.next_attempt == att + 1
                    } else {
                        r.rc != 0 && !r.should_retry
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
