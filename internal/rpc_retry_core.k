namespace rpc_retry_core;
import std;

inline fn is_retryable_status(code: i64) -> bool {
    return code == 4 || code == 8 || code == 10 || code == 14;
}

inline fn exp_backoff(base_ms: i64, attempt: i64, max_delay_ms: i64) -> i64 {
    var d = base_ms;
    var k = attempt;
    while k > 0 && d < max_delay_ms {
        d = d * 2;
        if d > max_delay_ms { d = max_delay_ms; }
        k -= 1;
    }
    if d > max_delay_ms { d = max_delay_ms; }
    return d;
}
