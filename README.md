# k-id-cid

K0189 · 内容寻址标识 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

[CIDv1](https://github.com/multiformats/cid) 原始内容编码、解码及内容核对。仅支持 [raw 与 SHA2-256](https://github.com/multiformats/multicodec/blob/master/table.csv) 和无填充小写 Base32，拒绝非零尾位。采用 K 实现的 SHA-256，不覆盖其他编解码器、CIDv0 或密码学性质。

## 架构与安装

根门面 [`id_cid.k`](id_cid.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import id_cid;`：

```sh
k add kense-labs/k-id-cid --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](id_cid.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：17 个内容长度含摘要分块边界，按 Python hashlib 与 base64 离线常量核对文本，交叉测试前缀、字母表、版本与尾位损坏。端到端另测空数据、二进制、内容不符、无效编解码器和失败保留。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
