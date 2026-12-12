# k-schema-jsonmodel

K0384 · 数据模型生成 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

从对象型 JSON 契约及其嵌套字段推导类型模型，导出字段路径、父索引、类型、必填、可空及禁止额外属性标志，并保留可执行约束供读取样本。支持本地 definitions 和 $defs 中的命名引用。字段最多 4096 个，名称最多 255 字节、路径最多 1024 字节。无声明类型的必填键拒绝生成。不处理远程或循环引用、组合类型、完整 OpenAPI、任意精度数字或任意数据样本的统计推断。

## 使用与验证

在消费项目运行 `k add kense-labs/k-schema-jsonmodel` 和 `k lock`，然后在源码中使用 `import schema_jsonmodel;`。

[实现](schema_jsonmodel.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五类字段、必填和可空开关、直接声明及本地或缺失引用，核对模型结构、样本接受结果与错误路径。另测嵌套数组、字典、路径转义、错误隔离、独立重建和导出文件逐字节比较。未穷尽任意深度、资源耗尽与所有约束组合。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
