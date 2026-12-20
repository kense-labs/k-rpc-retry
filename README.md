# k-rpc-retry

K0475 · 幂等重试策略 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

幂等指数退避重试调度：拦截非幂等调用与不可重试错误码、执行最大尝试次数与截止时间预算约束。

## 架构与安装

根门面 [`rpc_retry.k`](rpc_retry.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import rpc_retry;`：

```sh
k add kense-labs/k-rpc-retry --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](rpc_retry.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：幂等标志、状态码可重试性、尝试次数、退避上限与剩余截止时间组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
