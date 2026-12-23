# VMware Workstation 简体中文汉化包（傻瓜式一键汉化）

为本地 VMware Workstation 一键部署简体中文界面，**自动识别 `17.x`（32位）与 `26.x`（64位，已验证 26H2 / 26.5.0）**并匹配对应汉化包，支持自动备份与一键恢复英文。

## 🚀 零基础傻瓜式使用（双击即用，推荐）

1. 关闭正在运行的虚拟机（如仅开了 VMware 主界面会自动安全关闭）。
2. 点本页右上角绿色 **`<> Code` → `Download ZIP`** 下载并**完整解压**。
3. **直接双击运行 `一键汉化.bat`**，在弹出的管理员权限（UAC）窗口点 **“是”**，等待 3 秒提示“部署成功”后重开 VMware 即可！

> **为什么够傻瓜、够安全？**
> - 自动查找安装路径，无需手动输入任何命令或路径；
> - 自动读取 `vmware.exe` 的 32/64 位架构与版本号：**17.x（x86）自动选官方 17.6.4 包，26.x（x64）自动选 64 位完整汉化包**，防止混用失效；
> - 一键模式默认仅写入 3 个纯语言资源文件、**保留官方原版签名托盘程序**，降低杀毒软件误报；
> - 如需改回原版英文，直接双击 **`一键恢复英文.bat`** 即可无损还原。

## 目录结构

```
VMware-Workstation-zh_CN/
  一键汉化.bat          双击即用：自动识别 17.x / 26H2 并一键汉化（推荐）
  一键恢复英文.bat      双击即用：一键还原到汉化前的英文原版状态
  17-official-zh_CN/   官方 17.6.4 简体中文资源（x86）+ 官方托盘程序
  full-zh_CN/          26H2 完整汉化（x64）+ 已汉化托盘程序
  deploy.ps1           部署脚本核心（支持 -Auto 自动模式、-WithTray 含托盘模式、交互模式）
  restore.ps1          恢复脚本核心（支持 -Auto 自动恢复最新成功备份、交互模式）
  README.md
```

## 兼容性

| 汉化包 | 适用版本 | 架构 | 托盘程序 |
| --- | --- | --- | --- |
| `17-official-zh_CN` | VMware Workstation 17.x | x86 | 官方 17.6.4 托盘，可选替换 |
| `full-zh_CN` | VMware Workstation 26.x（已验证 26H2 / 26.5.0 build 25993741） | x64 | 已汉化的 26H2 托盘，可选替换 |

`deploy.ps1` 会读取已安装的 `vmware.exe` 与汉化包中 `vmui-zh_CN.dll` 的 PE 架构，架构不一致时拒绝部署。主版本号不一致时交互模式需要手动确认，`-Auto` 模式直接中止；完整汉化包面向 26.x。

`full-zh_CN` 现基于 26H2（26.5.0 build 25993741）构建；在 26H1u1 等旧构建上脚本会提示版本差异，如遇界面图片或文字异常，请改用对应历史版本的汉化包。

## 进阶使用方法（命令行 / 可选替换中文托盘）

如果你需要手动指定选项，或希望同时替换中文托盘程序 `vmware-tray.exe`，可以在本目录打开 PowerShell 运行：

```powershell
# 一键汉化（默认仅语言包，不替换托盘）
powershell -NoProfile -ExecutionPolicy Bypass -File ".\deploy.ps1" -Auto

# 一键汉化（同时替换中文托盘程序）
powershell -NoProfile -ExecutionPolicy Bypass -File ".\deploy.ps1" -Auto -WithTray

# 交互式手动选择模式
powershell -NoProfile -ExecutionPolicy Bypass -File ".\deploy.ps1"
```

脚本会：

- 将 `vmui-zh_CN.dll`、`vmappsdk-zh_CN.dll` 和 `vmware.vmsg` 写入 `<安装目录>\messages\zh_CN`；
- 在架构匹配时可选替换 `<安装目录>\vmware-tray.exe`；
- 在 `%APPDATA%\VMware\preferences.ini` 中设置 `pref.locale = "zh_CN"`，使中文成为默认启动语言；
- 将每个被覆盖的文件备份到 `backup\<时间戳>\`，并生成 `manifest.json` 和 `deploy.log`。

若在开始修改文件之后发生错误，脚本会自动回滚。

## 恢复

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\restore.ps1"
```

选择要恢复的备份（默认最新）。脚本会还原被覆盖的文件，删除部署时新增的文件，恢复被替换的托盘程序，并将 `pref.locale` 恢复为原值（原来不存在则删除该行）。恢复同样需要管理员权限。

备份保留在 `backup\` 中。如需手动恢复，可从备份的 `files\` 目录复制文件，具体记录见 `manifest.json`。

## 注意事项

- 修改 Program Files 需要管理员权限，两个脚本均通过 `Start-Process -Verb RunAs` 自动提权。
- 资源 DLL 和替换后的托盘程序因资源移植而不再具有有效签名，杀毒软件或 SmartScreen 可能提示风险，属正常现象。
- 已存在的 `messages\zh_CN` 目录会被覆盖并备份；在原本为英文的干净安装上，恢复时该目录会被删除。
- 17 与 26 的汉化包不可混用：17 为 x86 二进制，26H2 为 x64 二进制。
- 升级 VMware 后如需重新部署，请先恢复或重装应用，避免残留旧版本语言文件。
- 脚本适用于 Windows PowerShell 5.1，以 UTF-8（带 BOM）保存。
- 已在 Windows 11（build 26100）x64、VMware Workstation 26H2（26.5.0 build 25993741）上测试。

## 免责声明

汉化资源提取或改编自 VMware Workstation 安装程序，版权归 VMware 所有。请在拥有合法授权的本地 VMware Workstation 上使用。本项目与 Broadcom、VMware 无关。
