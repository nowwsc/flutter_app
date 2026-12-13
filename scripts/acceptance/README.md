# 实机验收脚本

对应 [docs/acceptance-checklist.md](../../docs/acceptance-checklist.md) 的 C01–C10。

## 为什么不是全自动

手册的验收用例大量依赖**真实硬件与真实数据**：相机/OCR、30 秒人工录入计时、跨自然日的状态机、断网/联网切换、两台设备间的迁移。这些无法在 CI 的无头环境里复现，强行用 mock 会变成「测了个假的」。

所以本目录采用「半自动」：

- **`integration_test/acceptance_smoke_test.dart`** —— 唯一能自动化的部分：在真机上拉起应用，断言首帧渲染不崩溃（兜底「单测全过但真机启动就崩」）。
- **`run.sh`** —— 引导式执行器：自动选设备、启动应用并抓日志、跑冒烟，然后逐条提示你在真机上操作；需要计时的用脚本秒表，需要核对数值的让你读数录入，脚本按手册阈值判定通过/失败，最后生成报告。

## 使用

前置：连接一台真机或启动模拟器，`flutter devices` 能看到它。

```bash
# 自动选择唯一一台设备
bash scripts/acceptance/run.sh

# 指定设备
DEVICE_ID=emulator-5554 bash scripts/acceptance/run.sh

# 只跑某几条（调试用）
CASES=C01,C03 bash scripts/acceptance/run.sh
```

产物在 `scripts/acceptance/results/<时间戳>/`：

- `acceptance-report.md` —— 汇总报告（每条结果、指标、备注、总体判定）
- `records.tsv` —— 原始记录
- `app.log` —— 运行期间日志（失败排查证据）
- `smoke.log` —— 启动冒烟输出
- `device-info.txt` / `app-version.txt` —— 环境快照

## 判定

报告末尾：十条全部通过即达到手册 1.4 交付定义；有失败项则按清单修复后重跑失败项及相邻用例。计时类用例（C01、C03）只认秒表实测值。
