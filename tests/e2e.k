import std;
import rpc_retry from "..";

fn main() {
    // 01: exponential backoff 50 -> 100 -> 200 capped at 150
    let r0 = rpc_retry::schedule_retry(14, true, 0, 4, 50, 150, 500);
    assert(r0.ok && r0.should_retry && r0.delay_ms == 50 && r0.next_attempt == 1);
    let r2 = rpc_retry::schedule_retry(14, true, 2, 4, 50, 150, 500);
    assert(r2.ok && r2.delay_ms == 150 && r2.next_attempt == 3);

    // 02: diagnostics for non-idempotent, non-retryable, exhausted, deadline budget
    let e1 = rpc_retry::schedule_retry(14, false, 0, 4, 50, 150, 500);
    assert(!e1.ok && e1.rc == 2 && rpc_retry::retry_diagnostic(e1.rc) == "non_idempotent_call_not_retryable");
    let e2 = rpc_retry::schedule_retry(3, true, 0, 4, 50, 150, 500);
    assert(!e2.ok && e2.rc == 3 && rpc_retry::retry_diagnostic(e2.rc) == "non_retryable_status_code");
    let e3 = rpc_retry::schedule_retry(14, true, 3, 4, 50, 150, 500);
    assert(!e3.ok && e3.rc == 4 && rpc_retry::retry_diagnostic(e3.rc) == "retry_attempts_exhausted");
    let e4 = rpc_retry::schedule_retry(14, true, 0, 4, 50, 150, 50);
    assert(!e4.ok && e4.rc == 5 && rpc_retry::retry_diagnostic(e4.rc) == "retry_exceeds_deadline_budget");

    // 03: isolated replay
    let r3 = rpc_retry::schedule_retry(8, true, 1, 3, 25, 100, 51);
    assert(r3.ok && r3.delay_ms == 50);
    // diagnostic coverage
    assert(rpc_retry::retry_diagnostic(0) == "ok");
    assert(rpc_retry::retry_diagnostic(1) == "invalid_retry_config");
    assert(rpc_retry::retry_diagnostic(2) == "non_idempotent_call_not_retryable");
    assert(rpc_retry::retry_diagnostic(3) == "non_retryable_status_code");
    assert(rpc_retry::retry_diagnostic(4) == "retry_attempts_exhausted");
    assert(rpc_retry::retry_diagnostic(5) == "retry_exceeds_deadline_budget");
    assert(rpc_retry::retry_diagnostic(99) == "unknown_retry_error");
    assert(rpc_retry::retry_diagnostic(-1) == "unknown_retry_error");
    // edge coverage
    let e5 = rpc_retry::schedule_retry(14, true, 0, 0, 50, 150, 500);
    assert(!e5.ok && e5.rc == 1 && rpc_retry::retry_diagnostic(e5.rc) == "invalid_retry_config");
    print("E2E OK");
}
