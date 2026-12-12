# k-fs-trash

K0112 · 回收站适配 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

调用方提供可信、单写入的同卷 files 和 info 目录、唯一条目名及本地删除时间。先写含转义原路径的 .trashinfo，再重命名普通文件或链接本身，移动失败尝试撤销元数据。未实现系统目录发现、跨卷复制、目录移动、并发竞争或进程强杀后的恢复。

## 使用与验证

在消费项目运行 `k add kense-labs/k-fs-trash` 和 `k lock`，然后在源码中使用 `import fs_trash;`。

[实现](fs_trash.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四个日期、目标和元数据四种占用组合及六档文件大小，检查源与两项目标的存在性、旧内容保留和移动结果。端到端另核对元数据内容、链接、非 root 只读目标回滚和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
