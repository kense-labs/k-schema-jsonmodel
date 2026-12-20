# k-schema-jsonmodel

K0384 · 数据模型生成 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从对象型 JSON 契约及其嵌套字段推导类型模型，导出字段路径、父索引、类型、必填、可空及禁止额外属性标志，并保留可执行约束供读取样本。支持本地 definitions 和 $defs 中的命名引用。字段最多 4096 个，名称最多 255 字节、路径最多 1024 字节。无声明类型的必填键拒绝生成。不处理远程或循环引用、组合类型、完整 OpenAPI、任意精度数字或任意数据样本的统计推断。

## 架构与安装

根门面 [`schema_jsonmodel.k`](schema_jsonmodel.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import schema_jsonmodel;`：

```sh
k add kense-labs/k-schema-jsonmodel --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](schema_jsonmodel.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五类字段、必填和可空开关、直接声明及本地或缺失引用，核对模型结构、样本接受结果与错误路径。另测嵌套数组、字典、路径转义、错误隔离、独立重建和导出文件逐字节比较。未穷尽任意深度、资源耗尽与所有约束组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
