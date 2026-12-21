# k-id-cid

[English](README.md) | 简体中文

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![版本](https://img.shields.io/badge/version-v0.3.0-1d4ed8.svg)](CHANGELOG.md) [![端到端覆盖率](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![形式化验证](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0189** · K 语言 **内容寻址标识** 纯 K 库（所属领域：基础库 / 标识与随机），隶属 [Kense K 语言生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)。

## 功能简介

[CIDv1](https://github.com/multiformats/cid) 原始内容编码、解码及内容核对。仅支持 [raw 与 SHA2-256](https://github.com/multiformats/multicodec/blob/master/table.csv) 和无填充小写 Base32，拒绝非零尾位。采用 K 实现的 SHA-256，不覆盖其他编解码器、CIDv0 或密码学性质。

## 架构设计

- **公开门面**：[`id_cid.k`](id_cid.k)（`namespace id_cid;`）对外提供稳定的领域类型、错误诊断与核心 API。
- **隔离内部层**：[`internal/`](internal/)（`digest_sha2.k`）采用包级唯一命名空间封装核心算法与不变量，确保多包联合导入零命名冲突。
- **纯 K 零原生依赖**：100% 纯 K（`>=0.8.5`）实现，零 FFI / 零外部非 K 源码，支持 `k.kcl` + `k.lock` 离线确定性锁定。

## 安装与使用

通过最新版 K 语言包管理器（`k >= 0.8.5`）按 SemVer 语义化版本范围安装：

```sh
k add kense-labs/k-id-cid --version "^0.3.0"
k lock
k audit
```

在 K 源码中直接导入根模块使用：

```k
import id_cid;
```

公开接口（v0.3.0）：

- `content_id(data, codec, out)` / `from_digest(digest, codec, out)`：由内容或已算好的 32 字节 SHA2-256 摘要生成 CIDv1 文本（`codec` 须为 `85`，即 raw）。
- `decode(src, out)` / `to_bytes(src, out)` / `from_bytes(raw, out)`：在 59 字符 Base32 文本、32 字节摘要与 36 字节二进制 CID 之间转换。
- `is_valid(src)` / `codec_of(src)`：校验 CID 文本并读取内容编解码器（无效时返回 `-1`）。
- `verify_content(src, data)` / `cid_diagnostic(rc)`：按 CID 核对内容并解释返回码。

完整的可运行端到端调用示例（含正常流程、错误诊断与隔离重放）请参见 [`tests/e2e.k`](tests/e2e.k)。

## 测试覆盖率与形式化验证

| 质量门禁 | 状态 | 证据文件 |
| --- | --- | --- |
| 纯 K 纯净度 | **PASS**（零 FFI、零外部非 K 代码） | [`id_cid.k`](id_cid.k) |
| 端到端测试 | **PASS**（`clang --coverage` + `llvm-cov` 实测 `.k` 源码行覆盖率 **100.00%**） | [`tests/e2e.k`](tests/e2e.k) |
| 形式化验证 | **PASS x2**（85 项有限域观察值，TLC 1.7.4 `Prefix`/`Full` 双规模通过、`able-to-fail` 与 `escape-hatches: 0`） | [`verification/README.md`](verification/README.md) |
| 源码变异测试 | **KILLED**（单点语义变异被独立判据捕获并记录反例） | [`verification/contract.json`](verification/contract.json) |
| 包管理与演进 | **PASS**（`k lock`、`k audit`、`k build -O3 --lto --cpu=native`、`k publish --dry-run` 与消费方安装全通过） | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| 性能优化 | **PASS**（`-O3 --lto --cpu=native` 原生 LTO 编译与 BCE 边界检查消除） | [`k.kcl`](k.kcl) |


在仓库根目录执行一键本地验证：

```sh
k task ci
```

形式化验证域：17 个内容长度含摘要分块边界，按 Python hashlib 与 base64 离线常量核对文本，交叉测试前缀、字母表、版本与尾位损坏。端到端另测空数据、二进制、内容不符、无效编解码器和失败保留。

## 版本演进与文档

本仓库严格遵循 [SemVer 2.0.0](https://semver.org/) 与 [K 生态版本演进规范](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

- [变更日志](CHANGELOG.md) · [设计文档](DESIGN.md) · [接口契约](API.md) · [验收标准](ACCEPTANCE.md)

## 开源协议

本项目采用 [MIT 协议](LICENSE) 开源。
