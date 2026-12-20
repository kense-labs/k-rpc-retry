# 有限域契约验证

- 实现提交 `63a74459fa2ef87f5ac067de9fb528d4ea859eb7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为幂等指数退避重试调度：拦截非幂等调用与不可重试错误码、执行最大尝试次数与截止时间预算约束。
- [独立判据及枚举](model.k) 生成 36 个观察值，期望为真的有 3 个，为假的有 33 个。
- 输入边界为幂等标志、状态码可重试性、尝试次数、退避上限与剩余截止时间组合。
- 契约文件 SHA-256 为 `38139c763022e41c10cc151e10844c2c0b950bd24a53d34cf36ca5c75f758a19`。

## 结果

```text
states: 71 generated, 36 distinct, 0 left on queue, depth 2
actions (times enabled): Done=35 Evaluate=35
VERDICT: PASS
states: 73 generated, 37 distinct, 0 left on queue, depth 2
actions (times enabled): Done=36 Evaluate=36
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `delay >= remaining_ms` 改为 `delay > remaining_ms` 后，第 9 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
