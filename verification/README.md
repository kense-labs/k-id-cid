# 有限域契约验证

- 实现提交 `104c96d2b3d24a28c074420a05db237302ce25d9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为[CIDv1](https://github.com/multiformats/cid) 原始内容编码、解码及内容核对。仅支持 [raw 与 SHA2-256](https://github.com/multiformats/multicodec/blob/master/table.csv) 和无填充小写 Base32，拒绝非零尾位。采用 K 实现的 SHA-256，不覆盖其他编解码器、CIDv0 或密码学性质。
- [独立判据及枚举](model.k) 生成 86 个观察值，期望为真的有 18 个，为假的有 68 个。
- 输入边界为17 个内容长度含摘要分块边界，按 Python hashlib 与 base64 离线常量核对文本，交叉测试前缀、字母表、版本与尾位损坏。端到端另测空数据、二进制、内容不符、无效编解码器和失败保留。
- 契约文件 SHA-256 为 `b62451cc8eb7866e254f7ed7593d11a9b51b8c80b0bffd79295574a6d16c2b91`。

## 结果

```text
states: 171 generated, 86 distinct, 0 left on queue, depth 2
actions (times enabled): Done=85 Evaluate=85
VERDICT: PASS
states: 173 generated, 87 distinct, 0 left on queue, depth 2
actions (times enabled): Done=86 Evaluate=86
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `(e1 & 3) != 0` 改为 `(e1 & 3) > 3` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run --offline --locked tests/e2e.k` 和 `k run --offline --locked verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
