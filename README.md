# k-pqc-bike

K2016 · 准循环码密钥封装 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

BIKE 准循环码基 KEM：F_2[X]/(X^59-1) 循环二进制多项式伴随式计算与迭代比特翻转 (Bit-Flipping) 译码器，收敛至零残余伴随式。

## 架构与安装

根门面 [`pqc_bike.k`](pqc_bike.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_bike;`：

```sh
k add kense-labs/k-pqc-bike --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_bike.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：BIKE 级别 (0=非法/1=L1/3=L3/5=L5) x 错误重量 (1..2) x 最大迭代轮数 (0..2) x 位置组合 (0..1) 共 48 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
