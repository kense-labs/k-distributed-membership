import std;
import distributed_membership from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cur in 1..5 {
        for delta in 0..4 {
            let tgt = cur + delta - 1; // -1, 0, +1, +2
            for acks in 1..4 {
                var cfg = distributed_membership::ClusterConfig { members: cur, epoch: 1 };
                let q = (cur / 2) + 1;
                let exp = tgt >= 1 && abs(tgt - cur) == 1 && acks >= q;
                let r = distributed_membership::change_members(cfg, tgt, acks);
                let post = if exp {
                    r.rc == 0 && cfg.members == tgt && cfg.epoch == 2
                } else {
                    r.rc > 0 && cfg.members == cur && cfg.epoch == 1
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
