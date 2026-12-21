# k-id-cid

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.3.0-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0189** · Pure-K **内容寻址标识** library (`基础库 / 标识与随机`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

[CIDv1](https://github.com/multiformats/cid) 原始内容编码、解码及内容核对。仅支持 [raw 与 SHA2-256](https://github.com/multiformats/multicodec/blob/master/table.csv) 和无填充小写 Base32，拒绝非零尾位。采用 K 实现的 SHA-256，不覆盖其他编解码器、CIDv0 或密码学性质。

## Architecture

- **Public Facade**: [`id_cid.k`](id_cid.k) (`namespace id_cid;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`digest_sha2.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-id-cid --version "^0.3.0"
k lock
k audit
```

Import the root module in your K source file:

```k
import id_cid;
```

Public API (v0.3.0):

- `content_id(data, codec, out)` / `from_digest(digest, codec, out)`: build the CIDv1 text from content or from a precomputed 32-byte SHA2-256 digest (`codec` must be `85`, raw).
- `decode(src, out)` / `to_bytes(src, out)` / `from_bytes(raw, out)`: convert between the 59-character Base32 text, the 32-byte digest, and the 36-byte binary CID.
- `is_valid(src)` / `codec_of(src)`: validate a CID text and read its content codec (`-1` when invalid).
- `verify_content(src, data)` / `cid_diagnostic(rc)`: check content against a CID and describe return codes.

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`id_cid.k`](id_cid.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (85 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance | **PASS** (`-O3 --lto --cpu=native`, BCE-optimized pure K) | [`k.kcl`](k.kcl) |


Run all checks locally:

```sh
k task ci
```

Verification domain: 17 个内容长度含摘要分块边界，按 Python hashlib 与 base64 离线常量核对文本，交叉测试前缀、字母表、版本与尾位损坏。端到端另测空数据、二进制、内容不符、无效编解码器和失败保留。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
