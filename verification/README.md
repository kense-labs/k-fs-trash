# 有限域契约验证

- 实现提交 `e8076f6c2dbe54cb7090287c92fcb998a247ad5b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为调用方提供可信、单写入的同卷 files 和 info 目录、唯一条目名及本地删除时间。先写含转义原路径的 .trashinfo，再重命名普通文件或链接本身，移动失败尝试撤销元数据。未实现系统目录发现、跨卷复制、目录移动、并发竞争或进程强杀后的恢复。
- [独立判据及枚举](model.k) 生成 96 个观察值，期望为真的有 12 个，为假的有 84 个。
- 输入边界为四个日期、目标和元数据四种占用组合及六档文件大小，检查源与两项目标的存在性、旧内容保留和移动结果。端到端另核对元数据内容、链接、非 root 只读目标回滚和重放。
- 契约文件 SHA-256 为 `34592b850e6c040f30c9488253c965285023b37a663532df4c7740006b1e59ce`。

## 结果

```text
states: 191 generated, 96 distinct, 0 left on queue, depth 2
actions (times enabled): Done=95 Evaluate=95
VERDICT: PASS
states: 193 generated, 97 distinct, 0 left on queue, depth 2
actions (times enabled): Done=96 Evaluate=96
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `h < 24` 改为 `h <= 24` 后，第 72 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
