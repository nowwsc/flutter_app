#!/usr/bin/env bash
# 实机验收执行脚本（对应 docs/acceptance-checklist.md 的 C01–C10）。
#
# 做什么：
#   1. 预检：找到一台已连接的真机/emulator，安装并启动应用，抓取运行日志。
#   2. 先跑真机启动冒烟（integration_test/acceptance_smoke_test.dart）。
#   3. 逐条引导执行 C01–C10：需要计时的用秒表，需要核对数值的让你读数录入，
#      脚本按手册阈值自动判定通过/失败。
#   4. 生成 results/<时间戳>/ 下的报告 markdown 与原始记录。
#
# 用法：
#   bash scripts/acceptance/run.sh                 # 自动选唯一设备
#   DEVICE_ID=emulator-5554 bash scripts/acceptance/run.sh
#   CASES=C01,C03 bash scripts/acceptance/run.sh   # 只跑指定用例
#
# 注意：需在有 GUI / 真机的环境运行；本脚本无法在无设备容器中执行验收。

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

# 依赖与环境
if ! command -v flutter >/dev/null 2>&1; then
  echo "✗ 未找到 flutter，请先把它加入 PATH" >&2
  exit 1
fi
DEVICE_ID="${DEVICE_ID:-}"
CASES="${CASES:-C01,C02,C03,C04,C05,C06,C07,C08,C09,C10}"

TS="$(date +%Y%m%d-%H%M%S)"
RESULTS_DIR="$ROOT/scripts/acceptance/results/$TS"
mkdir -p "$RESULTS_DIR"
RECORDS="$RESULTS_DIR/records.tsv"     # id<TAB>status<TAB>metric<TAB>note
APP_LOG="$RESULTS_DIR/app.log"
REPORT="$RESULTS_DIR/acceptance-report.md"
: > "$RECORDS"
echo "结果目录：$RESULTS_DIR"

APP_PID=""
cleanup() {
  if [ -n "$APP_PID" ]; then
    kill "$APP_PID" 2>/dev/null || true
    wait "$APP_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT

# ---- 选设备 ----
pick_device() {
  if [ -n "$DEVICE_ID" ]; then echo "$DEVICE_ID"; return; fi
  # 取第一台真实可用设备（跳过 "No devices" 与空行）
  local devs
  devs="$(flutter devices 2>/dev/null | grep -E '•|–' | grep -vi 'No devices' || true)"
  if [ -z "$devs" ]; then
    echo "✗ 未检测到设备。连接真机或启动模拟器后重试，或设置 DEVICE_ID。" >&2
    flutter devices >&2 || true
    exit 1
  fi
  echo "$devs" | head -1 | awk -F'•|–' '{print $1}' | xargs
}
DEVICE="$(pick_device)"
echo "目标设备：$DEVICE"
flutter devices > "$RESULTS_DIR/device-info.txt" 2>&1 || true
grep -E '^version:' pubspec.yaml | head -1 > "$RESULTS_DIR/app-version.txt" || true

# ---- 记录工具 ----
# record CASE_ID STATUS METRIC NOTE
record() {
  printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" >> "$RECORDS"
}

# 秒表用例：打印步骤 -> 回车开始 -> 回车停止 -> 返回 elapsed 到 STDOUT
stopwatch() {
  echo "  准备好后按 Enter 开始计时，操作完成后再按 Enter 停止。"
  read -r _
  local start end
  start="$(date +%s)"
  echo "  计时中…完成后按 Enter 停止。"
  read -r _
  end="$(date +%s)"
  echo $((end - start))
}

# 输入数值
ask_num() {
  local val
  read -r val
  echo "$val"
}
# 输入 yes/no，返回 1/0
ask_yn() {
  local v
  read -r v
  case "$v" in y|Y|yes|是) return 0 ;; *) return 1 ;; esac
}

should_run() { echo ",$CASES," | grep -q ",$1,"; }

# 用例标题映射
title_of() {
  case "$1" in
    C01) echo "导入 300 页 PDF" ;;
    C02) echo "重复导入去重" ;;
    C03) echo "拍照录入 ≤30 秒" ;;
    C04) echo "OCR 失败降级" ;;
    C05) echo "删除节点不被重建" ;;
    C06) echo "两次点击到原文" ;;
    C07) echo "换版次锚点容错" ;;
    C08) echo "三天答对转已掌握" ;;
    C09) echo "断网录入与同步" ;;
    C10) echo "导出导入换设备" ;;
    SMOKE) echo "真机启动冒烟" ;;
  esac
}

echo "============================================================"
echo " 步骤 1/3：真机启动冒烟"
echo "============================================================"
if should_run SMOKE || true; then
  set +e
  flutter test integration_test/acceptance_smoke_test.dart -d "$DEVICE" \
    > "$RESULTS_DIR/smoke.log" 2>&1
  sm_rc=$?
  set -e
  if [ $sm_rc -eq 0 ]; then
    record SMOKE pass "" "启动冒烟通过"
    echo "  ✓ 启动冒烟通过"
  else
    record SMOKE fail "" "启动冒烟失败，见 smoke.log"
    echo "  ✗ 启动冒烟失败（见 $RESULTS_DIR/smoke.log），继续手动验收…"
  fi
fi

echo "============================================================"
echo " 步骤 2/3：在设备上启动应用（日志写入 $APP_LOG）"
echo "============================================================"
flutter run --debug -d "$DEVICE" > "$APP_LOG" 2>&1 &
APP_PID=$!
echo "  等待应用就绪…"
for _ in $(seq 1 120); do
  if grep -qE 'Flutter run key commands|Syncing files to device|To hot reload' "$APP_LOG" 2>/dev/null; then break; fi
  if ! kill -0 "$APP_PID" 2>/dev/null; then
    echo "  ✗ 应用启动失败，见 $APP_LOG" >&2; exit 1
  fi
  sleep 2
done
echo "  应用已就绪。"

echo "============================================================"
echo " 步骤 3/3：逐条验收 C01–C10（按提示操作并回车）"
echo "============================================================"

# ---- C01 ----
if should_run C01; then
  echo; echo "── C01 导入 300 页 PDF ──"
  echo "  操作：在书架导入那本 300 页 PDF，等待章节解析完成。"
  e="$(stopwatch)"
  echo "  实测耗时：${e} 秒（阈值 <30 秒）"
  echo -n "  导入后书架显示的章节数："; got="$(ask_num)"
  echo -n "  纸质目录的章节数："; want="$(ask_num)"
  note="耗时=${e}s; 章节数=${got}(纸质${want})"
  if [ "$e" -lt 30 ] && [ "$got" = "$want" ]; then
    record C01 pass "$e 秒" "$note"; echo "  ✓ C01 通过"
  else
    record C01 fail "$e 秒" "$note"; echo "  ✗ C01 未通过"
  fi
fi

# ---- C02 ----
if should_run C02; then
  echo; echo "── C02 重复导入去重 ──"
  echo "  操作：再次导入 C01 用过的同一个 PDF。"
  echo -n "  导入完成后书架书籍数量（应为 1）："; n="$(ask_num)"
  if [ "$n" = "1" ]; then record C02 pass "" "书籍数=1"; echo "  ✓ C02 通过"
  else record C02 fail "" "书籍数=$n（期望 1）"; echo "  ✗ C02 未通过"; fi
fi

# ---- C03 ----
if should_run C03; then
  echo; echo "── C03 拍照录入 ≤30 秒 ──"
  echo "  操作：从点「录入」开始，拍照→裁剪→OCR→补全三个必填框→保存。"
  e="$(stopwatch)"
  echo "  实测耗时：${e} 秒（阈值 ≤30 秒）"
  if [ "$e" -le 30 ]; then record C03 pass "$e 秒" "录入耗时=${e}s"; echo "  ✓ C03 通过"
  else record C03 fail "$e 秒" "录入耗时=${e}s"; echo "  ✗ C03 未通过"; fi
fi

# ---- C04 ----
if should_run C04; then
  echo; echo "── C04 OCR 失败降级 ──"
  echo "  操作：用一张无法识别的图走拍照录入，触发 OCR 失败后转手打。"
  echo -n "  是否已识别内容被保留在输入框？(y/n)："
  if ask_yn; then record C04 pass "" "已识别内容保留"; echo "  ✓ C04 通过"
  else record C04 fail "" "已识别内容丢失"; echo "  ✗ C04 未通过"; fi
fi

# ---- C05 ----
if should_run C05; then
  echo; echo "── C05 删除节点不被重建 ──"
  echo "  操作：删除某节点，等撤销期结束后，对该书重新抽取知识点。"
  echo -n "  重新抽取后该节点是否未出现？(y/n)："
  if ask_yn; then record C05 pass "" "软删除生效"; echo "  ✓ C05 通过"
  else record C05 fail "" "节点被重建"; echo "  ✗ C05 未通过"; fi
fi

# ---- C06 ----
if should_run C06; then
  echo; echo "── C06 两次点击到原文 ──"
  echo "  操作：进入一条错题，点「原文出处」，数从错题到高亮段落的点击数。"
  echo -n "  实际点击数（阈值 ≤2）："; taps="$(ask_num)"
  echo -n "  原文位置是否被高亮？(y/n)："; hl="n"; ask_yn && hl="y"
  note="点击数=${taps}; 高亮=${hl}"
  if [ "$taps" -le 2 ] && [ "$hl" = "y" ]; then record C06 pass "$taps 次" "$note"; echo "  ✓ C06 通过"
  else record C06 fail "$taps 次" "$note"; echo "  ✗ C06 未通过"; fi
fi

# ---- C07 ----
if should_run C07; then
  echo; echo "── C07 换版次锚点容错 ──"
  echo "  操作：导入同一教材的新版次，打开旧版录入的错题查看定位。"
  echo -n "  是否定位到同一章节？(y/n)："; same="n"; ask_yn && same="y"
  echo -n "  是否提示需要重新锚定？(y/n)："; prompt="n"; ask_yn && prompt="y"
  note="同章节=${same}; 重锚提示=${prompt}"
  if [ "$same" = "y" ] && [ "$prompt" = "y" ]; then record C07 pass "" "$note"; echo "  ✓ C07 通过"
  else record C07 fail "" "$note"; echo "  ✗ C07 未通过"; fi
fi

# ---- C08 ----
if should_run C08; then
  echo; echo "── C08 三天答对转已掌握 ──"
  echo "  操作：连续三个自然日，对同一节点的复习卡片答「会」。"
  echo -n "  起始日期(YYYY-MM-DD)："; sd="$(ask_num)"
  echo -n "  转入「已掌握」的日期："; ed="$(ask_num)"
  echo -n "  节点掌握度确已转为已掌握？(y/n)："
  if ask_yn; then record C08 pass "起=$sd 止=$ed" "状态机迁移成功"; echo "  ✓ C08 通过"
  else record C08 fail "起=$sd 止=$ed" "未转已掌握"; echo "  ✗ C08 未通过"; fi
fi

# ---- C09 ----
if should_run C09; then
  echo; echo "── C09 断网录入与同步 ──"
  echo "  操作：断网状态录入并保存一条错题；随后恢复网络。"
  echo -n "  断网时是否正常保存？(y/n)："; save="n"; ask_yn && save="y"
  echo -n "  恢复网络后是否正常同步？(y/n)："; sync="n"; ask_yn && sync="y"
  note="断网保存=${save}; 联网同步=${sync}"
  if [ "$save" = "y" ] && [ "$sync" = "y" ]; then record C09 pass "" "$note"; echo "  ✓ C09 通过"
  else record C09 fail "" "$note"; echo "  ✗ C09 未通过"; fi
fi

# ---- C10 ----
if should_run C10; then
  echo; echo "── C10 导出导入换设备 ──"
  echo "  操作：设备 A 导出整库，导入到设备 B，核对数据。"
  echo -n "  A 的 书籍数/错题数（如 3/120）："; a="$(ask_num)"
  echo -n "  B 的 书籍数/错题数（应与 A 一致）："; b="$(ask_num)"
  c10_note="A=${a}; B=${b}"
  if [ "$a" = "$b" ]; then record C10 pass "A=B=$a" "$c10_note"; echo "  ✓ C10 通过"
  else record C10 fail "A=$a B=$b" "数据不一致"; echo "  ✗ C10 未通过"; fi
fi

# ---- 生成报告 ----
cleanup
pass_n=$(grep -c $'\tpass\t' "$RECORDS" || true)
fail_n=$(grep -c $'\tfail\t' "$RECORDS" || true)

{
  echo "# 实机验收报告"
  echo
  echo "- 生成时间：$(date '+%Y-%m-%d %H:%M:%S')"
  echo "- 设备：$DEVICE"
  echo "- App 版本：$(cat "$RESULTS_DIR/app-version.txt" 2>/dev/null || echo '未知')"
  echo "- 通过 / 失败：**${pass_n} / ${fail_n}**"
  echo
  echo "| 编号 | 用例 | 结果 | 指标 | 备注 |"
  echo "|---|---|---|---|---|"
  while IFS=$'\t' read -r id status metric note; do
    t="$(title_of "$id")"
    case "$status" in pass) s="✅ 通过";; fail) s="❌ 失败";; *) s="$status";; esac
    echo "| $id | $t | $s | $metric | $note |"
  done < "$RECORDS"
  echo
  echo "## 判定"
  if [ "$fail_n" -eq 0 ]; then
    echo "全部通过，达到手册 1.4 交付定义。"
  else
    echo "存在失败项：${fail_n} 条。按 docs/acceptance-checklist.md 修复后重跑失败项及相邻用例。"
  fi
  echo
  echo "证据文件目录：\`scripts/acceptance/results/$TS/\`（含 app.log、smoke.log、records.tsv）"
} > "$REPORT"

echo
echo "============================================================"
echo " 验收完成：通过 ${pass_n} / 失败 ${fail_n}"
echo " 报告：$REPORT"
echo "============================================================"
cat "$REPORT"
