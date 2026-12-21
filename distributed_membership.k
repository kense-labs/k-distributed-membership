namespace distributed_membership;

import std;
import .internal.distributed_membership_core;

struct ClusterConfig {
    members: i64 = 3,
    epoch:   i64 = 1,
}

struct MemberChange {
    ok:      bool = false,
    rc:      i64  = 0,
    members: i64  = 0,
    epoch:   i64  = 0,
}

inline fn membership_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "only single-member add/remove allowed per transition"; }
    return "lost majority quorum confirmation; config unchanged";
}

inline fn change_members(cfg: ClusterConfig&, target_members: i64, acks: i64) -> MemberChange {
    if cfg.members <= 0 || target_members <= 0 || abs(target_members - cfg.members) != 1 {
        return MemberChange { ok: false, rc: 1, members: cfg.members, epoch: cfg.epoch };
    }
    let q = distributed_membership_core::quorum_of(cfg.members);
    if acks < q {
        return MemberChange { ok: false, rc: 2, members: cfg.members, epoch: cfg.epoch };
    }
    cfg.members = target_members;
    cfg.epoch += 1;
    return MemberChange { ok: true, rc: 0, members: cfg.members, epoch: cfg.epoch };
}
