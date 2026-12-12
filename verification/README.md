# 有限域契约验证

- 实现提交 `59f167b5e06781b3ebdd7bfdf7bbfea37d1f0250`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为从对象型 JSON 契约及其嵌套字段推导类型模型，导出字段路径、父索引、类型、必填、可空及禁止额外属性标志，并保留可执行约束供读取样本。支持本地 definitions 和 $defs 中的命名引用。字段最多 4096 个，名称最多 255 字节、路径最多 1024 字节。无声明类型的必填键拒绝生成。不处理远程或循环引用、组合类型、完整 OpenAPI、任意精度数字或任意数据样本的统计推断。
- [独立判据及枚举](model.k) 生成 300 个观察值，期望为真的有 80 个，为假的有 220 个。
- 输入边界为五类字段、必填和可空开关、直接声明及本地或缺失引用，核对模型结构、样本接受结果与错误路径。另测嵌套数组、字典、路径转义、错误隔离、独立重建和导出文件逐字节比较。未穷尽任意深度、资源耗尽与所有约束组合。
- 契约文件 SHA-256 为 `71e15db7552366d1f3068fbcbe32abc22b82e0981b0e382f1529aa9d9c5ccb1f`。

## 结果

```text
states: 599 generated, 300 distinct, 0 left on queue, depth 2
actions (times enabled): Done=299 Evaluate=299
VERDICT: PASS
states: 601 generated, 301 distinct, 0 left on queue, depth 2
actions (times enabled): Done=300 Evaluate=300
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `index, required(p, id, name), fields` 改为 `index, !required(p, id, name), fields` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
