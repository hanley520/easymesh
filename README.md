# easymesh

面向 OpenWrt / ImmortalWrt 的 EasyMesh 组网 feed，当前适配 RTL9617C（PT1570-H10-CU）。

## 来源与致谢

本仓库源码来自 **[ZWRT](https://github.com/hanley520/ZWRT)** 项目，在其 `package/zte` 两个包基础上移植、改名与适配：

| 来源（ZWRT） | 本仓库 | 来源版本 |
|---|---|---|
| `package/zte/zte-meshd` | `easymesh/` | `3.0.0-r18` |
| `package/zte/luci-app-zte-mesh` | `luci-app-easymesh/` | `3.0.0-r11` |

- 基线提交：ZWRT `60bf50b6cf`（2026-12-19）
- 感谢 ZWRT 原作者及上游维护者。本仓库只是移植分支，核心 EasyMesh 协议栈、1905.1/LLDP 传输层、配对与漫游逻辑均源自 ZWRT。

本仓库相对 ZWRT 的改动：

1. **身份层改名**：包名、路径、UCI（`/etc/config/easymesh`）、ubus（`easymesh` / `easymesh.net`）、rpcd（`luci.easymesh`）、C 源文件名全部换成 `easymesh`。
2. **rtw89 HAL 后端**：新增 `backends/rtw89.uc` 并在 `select_hal()` 中识别 `rtw89_*` 驱动（RTL9617C 的 `rtw89_8192xbe` / `rtw89_8852ce`），不再落到 generic。
3. **默认值**：主 SSID `ImmortalWrt`、5G `ImmortalWrt-5G`、双频合一默认关、访客/IoT/802.11s Mesh ID 同步改 `ImmortalWrt-*`。
4. **LuCI**：菜单位置移到「服务 → Mesh 组网」（`admin/services/easymesh`）；界面/提示里的 `ZWRT` 显示为 `OpenWrt`。
5. **协议兼容**：C 层协议 wire 字段保留 ZWRT/ZTE 原样（`"ZWRT1|"` 信封、WSC `"ZWRT"`/`"ZWRT-Mesh"`、`"ZWRT<mac>"`、`"ZWRT-TP-TOKEN!"`、`zte_oem` 等），用于和原 ZWRT 节点、中兴、TP-Link 等设备识别配对，**不要修改**。

## 使用方法

### 1. 加入 feed

在 OpenWrt / ImmortalWrt 源码树的 `feeds.conf.default` 追加（云构建必须锁 commit sha）：

```
src-git easymesh https://github.com/hanley520/easymesh.git^<commit-sha>
```

然后：

```sh
./scripts/feeds update easymesh
./scripts/feeds install easymesh luci-app-easymesh
```

### 2. 勾选软件包

在 defconfig（如 `configs/pt1570_h10_cu.config`）中启用：

```
CONFIG_PACKAGE_easymesh=y
CONFIG_PACKAGE_luci-app-easymesh=y
```

> `feeds install` 必须在 `make defconfig` 之前执行；否则 defconfig 会静默丢弃这两个符号。

### 3. 编译并升级

正常执行固件编译、刷机（sysupgrade）。首次启用前配置默认关闭：

```sh
uci set easymesh.global.enabled=1
uci commit easymesh
/etc/init.d/easymesh start
/etc/init.d/easymesh enable       # 开机自启，不可省略
```

### 4. LuCI 界面

- 入口：**服务 → Mesh 组网**（`/cgi-bin/luci/admin/services/easymesh`）
- 页面：总览（拓扑/节点/终端）、快速设置（SSID/密码/信道/双频合一/访客/IoT）、节点管理、高级设置（漫游/回程/802.11r/k/v 等）
- 可选：`easymesh.global.enabled` 也可在 LuCI 中开启；`/etc/init.d/easymesh enable` 负责开机自启。

### 5. 默认配置

| 项 | 默认值 | 说明 |
|---|---|---|
| 主 SSID（2.4G） | `ImmortalWrt` | `easymesh.global.ssid` |
| 双频合一 | 关（`smart_connect='0'`） | 关闭后 5G 使用独立 SSID |
| 5G SSID | `ImmortalWrt-5G` | `ssid_5g` 留空时由 `ssid + essid_suffix('-5G')` 生成 |
| 访客 / IoT | `ImmortalWrt-Guest` / `ImmortalWrt-IoT` | |
| 802.11s 回程 Mesh ID | `ImmortalWrt-11S-BACKHAUL` | rtw89 不支持 mesh point，实际走 WDS/4 地址回程 |
| 移动域 Mobility Domain | `4f57` | 802.11r FT 域（16 位十六进制），同 Mesh 内必须一致 |
| 加密 | `sae-mixed` | 密码默认空，首次启用可尝试从现有 wireless 导入 |

### 6. 验证

```sh
ubus list | grep -E '^easymesh'        # 应有 easymesh / easymesh.net / luci.easymesh
ubus call easymesh status              # 关注 driver、role、controller_ip、l2_ready/lldp_ready
uci show easymesh | head
ls /usr/share/easymesh/backends/       # 应含 rtw89.uc
iw dev                                 # 查看无线接口
```

RTL9617C（PT1570）预期：`driver` 为 `rtw89`（不是 `generic`），5G 信道能力含 HE80/VHT80，`supports_wds=true`。

### 7. 回滚

- 配置级：`easymesh.init` 停止时会按备份恢复 network/dhcp/wireless（`/etc/easymesh-net.bak`、`/etc/easymesh-wireless.bak`）。
- 固件级：重新刷回上一版 sysupgrade 固件。
- 构建级：删除 `feeds.conf.default` 的 easymesh 行与 config 的两行即可。

## 目录结构

```
easymesh/                       # 主控包（原 zte-meshd）
├── Makefile
├── src/                        # 1905/LLDP/crypto/transport/upgrade C 代码
└── files/
    ├── easymesh.uc             # ucode 主控（含 select_hal）
    ├── easymesh.config         # 默认 UCI 配置
    ├── easymesh.init           # init 脚本
    ├── backends/               # rtw89 / mt76 / ath11k / ath12k / mtwifi / mac80211-generic / fttr-omci
    └── protocols/
luci-app-easymesh/              # LuCI 前端与 rpcd（原 luci-app-zte-mesh）
├── htdocs/.../view/easymesh/   # overview / quick / nodes / advanced
└── root/.../                   # menu.d / acl.d / rpcd/ucode/luci.easymesh
```

## 能力边界

- **已支持**：EasyMesh 标准控制面、1905.1/LLDP 拓扑、有线/4 地址无线回程、WPS PBC 配对、11r/k/v 漫游、访客/IoT SSID、rtw89 后端识别与信道能力上报。
- **不适用**：FTTR 光组网、ZTE NPU `mesh-roam`（RTL9617C 无对应硬件）；`woe.supported=false`（由内核 WFO/PE 负责转发卸载）。
- **兼容性**：与 ZWRT 节点（G7615AV5 / SG350H）及中兴/TP-Link 原厂设备互通依赖保留的协议 wire 字段。
