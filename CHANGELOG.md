# easymesh 更新日志

> 版本按 feed 自身迭代编号，从 v0.1 起；日期为北京时间。

## v0.2 — 2026-12-20

- feed 提交 `98321d8`，包版本 `easymesh 3.0.0-r19` / `luci-app-easymesh 3.0.0-r12`。
- `backends/rtw89.uc`：`supports_80211s` 由 `true` 改 `false`。rtw89 无 mesh point，原来会先误落 802.11s 分支导致 WDS 回程分支不可达；`ucode` import 验证两 radio 均 `80211s=false wds=true`。
- `easymesh.uc`：`resolve_wps_led()` 改为枚举 `/sys/class/leds/*` 后 `lc(basename())` 匹配（优先 `wps`，退回 `mesh`），修复 LED 名为 `LED_WPS_G` 时匹配不到；同逻辑片段验证命中。
- 吸收 ZWRT 上游 `1d8003e6f5`（#312，控制器 FDB 端口精确校验，防 TP-Link 有线客户端被 agent 抢认）与 `86f1e23e9d` 的 mesh 部分（CSS link 对比度、`api.js` CSS 版本 r6→r7）；`mt7996e` 那条与本平台无关，未吸收。
- `ucode -c` 语法校验通过。

## v0.1 — 2026-12-19（初始提交）

- 初始提交 `f51bfab`：从 ZWRT `60bf50b6cf` 的 `zte-meshd 3.0.0-r18` / `luci-app-zte-mesh 3.0.0-r11` 改名移植为独立 feed。包名、路径、UCI、ubus、rpcd、C 源文件名全部改为 `easymesh`；协议 wire 字段（`zte_oem`、`"ZWRT1|"`、`"ZWRT<mac>"` 等）原样保留，用于与 ZWRT 节点及中兴/TP-Link 设备互通。
- 新增 `backends/rtw89.uc` 并在 `select_hal()` 中识别 `rtw89_*` 驱动（RTL9617C 的 `rtw89_8192xbe` / `rtw89_8852ce`），不再落 generic；`woe={supported:false}` 如实上报。
- 默认值改为 `ImmortalWrt` / `ImmortalWrt-5G` / `ImmortalWrt-Guest` / `ImmortalWrt-IoT` / `ImmortalWrt-11S-BACKHAUL`，双频合一默认关，Mobility Domain `4f57`，加密 `sae-mixed`；显示层 `ZWRT` 改为 `OpenWrt`。
- LuCI 菜单移到「服务 → Mesh 组网」（`admin/services/easymesh`），README 致谢 ZWRT 来源。
- 5G HE160 放开（仅 36–64，越界自动回退 HE80），`nodes.js` 选 160 时信道下拉收敛并给提示。
