# 有限域契约验证

- 实现提交 `7398f7bc29339649a695b1357aabfccab3b47280`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为BIKE 准循环码基 KEM：F_2[X]/(X^59-1) 循环二进制多项式伴随式计算与迭代比特翻转 (Bit-Flipping) 译码器，收敛至零残余伴随式。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 24 个，为假的有 24 个。
- 输入边界为BIKE 级别 (0=非法/1=L1/3=L3/5=L5) x 错误重量 (1..2) x 最大迭代轮数 (0..2) x 位置组合 (0..1) 共 48 组状态。
- 契约文件 SHA-256 为 `a62402fe40f4eafb9292cced4089715569f4806580d32bb386b8dd73fe019611`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if syn != 0 || e0 != mut_e0 || e1 != mut_e1 {` 改为 `    if syn == 0 && (e0 != mut_e0 || e1 != mut_e1) {` 后，第 12 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
