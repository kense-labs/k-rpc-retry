namespace rpc_retry;
import std;
import .internal.rpc_retry_core;

struct RetryPlan {
    ok:           bool = false,
    rc:           i64  = 0,
    should_retry: bool = false,
    delay_ms:     i64  = 0,
    next_attempt: i64  = 0,
}

inline fn retry_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_retry_config"; }
    if rc == 2 { return "non_idempotent_call_not_retryable"; }
    if rc == 3 { return "non_retryable_status_code"; }
    if rc == 4 { return "retry_attempts_exhausted"; }
    if rc == 5 { return "retry_exceeds_deadline_budget"; }
    return "unknown_retry_error";
}

inline fn schedule_retry(
    status_code:  i64,
    idempotent:   bool,
    attempt:      i64,
    max_attempts: i64,
    base_ms:      i64,
    max_delay_ms: i64,
    remaining_ms: i64,
) -> RetryPlan {
    if max_attempts < 1 || base_ms < 1 || max_delay_ms < base_ms || attempt < 0 {
        return RetryPlan { ok: false, rc: 1, .. };
    }
    if !idempotent {
        return RetryPlan { ok: false, rc: 2, .. };
    }
    if !rpc_retry_core::is_retryable_status(status_code) {
        return RetryPlan { ok: false, rc: 3, .. };
    }
    if attempt + 1 >= max_attempts {
        return RetryPlan { ok: false, rc: 4, .. };
    }
    let delay = rpc_retry_core::exp_backoff(base_ms, attempt, max_delay_ms);
    if delay >= remaining_ms {
        return RetryPlan { ok: false, rc: 5, delay_ms: delay, .. };
    }
    return RetryPlan {
        ok:           true,
        rc:           0,
        should_retry: true,
        delay_ms:     delay,
        next_attempt: attempt + 1,
    };
}
