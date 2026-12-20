import std;
import distributed_membership from "..";

fn main() {
    var cfg = distributed_membership::ClusterConfig { members: 3, epoch: 1 };
    let r = distributed_membership::change_members(cfg, 4, 2);
    assert(r.ok && cfg.members == 4 && cfg.epoch == 2);

    let no_q = distributed_membership::change_members(cfg, 5, 2); // quorum of 4 is 3
    assert(!no_q.ok && no_q.rc == 2 && cfg.members == 4 && cfg.epoch == 2);
    assert(distributed_membership::membership_diagnostic(no_q.rc) == "lost majority quorum confirmation; config unchanged");
    // edge coverage
    let inv = distributed_membership::change_members(cfg, 6, 4);
    assert(!inv.ok && inv.rc == 1 && distributed_membership::membership_diagnostic(inv.rc) == "only single-member add/remove allowed per transition");
    print("E2E OK");
}
