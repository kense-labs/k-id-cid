# 内容寻址标识接口草案

建议导入名为 `id_cid`。以下为讨论用伪签名，未承诺 K ABI。

```text
content_id(input, options) -> Result
cid_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 标识参数与数据源，首个夹具使用「为内容寻址标识构造最小有效标识参数与数据源，调用 content_id。对照组覆盖固定输入和两种数据长度」 |
| 成功 | 返回标识或采样结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。熵源或输入不足时不返回伪造结果 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## v0.3.0 新增接口

- `from_digest(digest: const u8[:], codec: i64, out: u8[>..]&) -> i64`: 由 32 字节 SHA2-256 摘要直接生成 CIDv1 文本；编解码器不是 raw (`85`) 返回 1，摘要长度不为 32 返回 3。
- `to_bytes(src: const u8[:], out: u8[:]) -> i64`: 将 59 字符 CID 文本解码为 36 字节二进制 CID（`out` 长度须为 36）；文本无效返回 2，前缀或输出长度不符返回 3。
- `from_bytes(raw: const u8[:], out: u8[>..]&) -> i64`: 将 36 字节二进制 CID 编码为文本；前缀不是 CIDv1/raw/SHA2-256 或长度不为 36 返回 3。
- `is_valid(src: const u8[:]) -> bool`: 判断文本是否为受支持的 CID。
- `codec_of(src: const u8[:]) -> i64`: 返回 CID 的内容编解码器（当前为 `85`），无效时返回 `-1`。
