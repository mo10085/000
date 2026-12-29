# luci-app-iplimit (OpenWrt 25.12 / x86_64)

适用于 **OpenWrt 25.12**（`apk-tools` v3 + `fw4` / `nftables` + LuCI JavaScript UI）的局域网 IP 上下行限速插件源码包。

因为本插件使用纯 Shell + 原生 `nftables` 实现（不依赖额外内核模块 `kmod-*`），所以在 `x86/64` 与其他子架构的 OpenWrt 25.12.x 固件上均可直接通用。

## 目录结构

- `Makefile`：OpenWrt 25.12 APK 编译配置（`PKGARCH:=all`）
- `root/etc/config/iplimit`：UCI 默认配置
- `root/etc/init.d/iplimit`：`procd` 服务与热重载触发器
- `root/usr/bin/iplimit-ctl`：`nftables` 规则生成、校验、清理与状态查看脚本
- `root/usr/share/luci/menu.d/luci-app-iplimit.json`：LuCI 菜单注册（位于 **网络 -> IP Limit**）
- `root/usr/share/rpcd/acl.d/luci-app-iplimit.json`：LuCI RPC 权限配置
- `htdocs/luci-static/resources/view/iplimit.js`：LuCI 前端界面（支持总开关、备注、IPv4/CIDR、上下行 Mbit/s）
- `build_apk.sh`：使用官方 OpenWrt 25.12.0 `x86_64` SDK 一键打包 `.apk`
- `install_direct.sh`：无需编译，直接在路由器上部署测试

## 方法一：用官方 OpenWrt 25.12 SDK 编译 `.apk`

在 Linux (x86_64) 编译机（需安装 `zstd`、`wget`、`make`、`gcc`、`perl`、`python3` 等基础构建工具）上运行：

```bash
unzip luci-app-iplimit-openwrt25.12-x86.zip
cd luci-app-iplimit
chmod +x build_apk.sh
./build_apk.sh
```

编译完成后，会在 `openwrt-sdk-25.12.0-x86-64_gcc-14.3.0_musl.Linux-x86_64/bin/packages/` 下生成 `luci-app-iplimit-1.0.0-r1.apk`。

将其上传到路由器 `/tmp/` 后执行（OpenWrt 25.12 使用 `apk`，不再使用 `opkg`）：

```bash
apk add --allow-untrusted /tmp/luci-app-iplimit-*.apk
```

卸载命令：

```bash
apk del luci-app-iplimit
```

## 方法二：直接部署到路由器测试（无需 SDK）

将解压后的 `luci-app-iplimit/` 目录上传到路由器 `/tmp/`，SSH 执行：

```bash
sh /tmp/luci-app-iplimit/install_direct.sh
```

## 常用命令行调试

```bash
# 查看当前 nftables 限速规则
/usr/bin/iplimit-ctl status

# 手动重载配置
/etc/init.d/iplimit reload

# 清除规则
/usr/bin/iplimit-ctl clear
```

## 注意事项

1. **Flow Offloading（流量分载）**：如果防火墙中开启了软件或硬件 Flow Offloading，被分载的连接会绕过 `forward` 链，导致限速不生效。测试前请关闭 Flow Offloading。
2. **单位换算**：界面填写 `Mbit/s`（整数），后台按 `1 Mbit/s = 125 kbytes/second` 转换为 `nftables` 的 `limit rate over ... kbytes/second burst ... kbytes drop` 规则，`0` 表示不限速。
3. **规则性质**：原生 `nftables` 限速属于丢包限速（policing），零内核模块依赖；如果追求更平滑的延迟控制，可以在 x86 路由器上改用 `tc`（HTB + `fq_codel` / `cake`）+ `kmod-ifb`。
