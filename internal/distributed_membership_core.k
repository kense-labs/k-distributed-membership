namespace distributed_membership_core;

import std;

inline fn quorum_of(n: i64) -> i64 {
    return (n / 2) + 1;
}
