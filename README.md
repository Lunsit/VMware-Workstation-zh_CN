# VMware Workstation 简体中文汉化包

为本地 VMware Workstation 部署简体中文资源，支持自动备份与一键恢复。部署和恢复均自动申请管理员权限。

## 目录结构

```
VMware-Workstation-zh_CN/
  一键汉化.bat          双击运行：手动选择版本并部署汉化（调用 deploy.ps1 -Auto）
  一键恢复英文.bat      双击运行：一键还原到部署前状态（调用 restore.ps1 -Auto）
  17-official-zh_CN/   官方 17.6.4 简体中文资源（x86）+ 官方托盘程序
  full-zh_CN/
    26H1u1/            26H1u1（26.0.1 build 25688693，x64）完整汉化 + 已汉化托盘
    26H2/              26H2（26.5.0 build 25993741，x64）完整汉化 + 已汉化托盘
  deploy.ps1           手动选择汉化包和托盘、申请授权并部署
  restore.ps1          选择备份并恢复到部署前的状态
  README.md
```

## 兼容性

| 汉化包 | 适用版本 | 架构 | 托盘程序 |
| --- | --- | --- | --- |
| `17-official-zh_CN` | VMware Workstation 17.x（17.6.4） | x86 | 官方 17.6.4 托盘，可选替换 |
| `full-zh_CN/26H1u1` | VMware Workstation 26H1u1（26.0.1 build 25688693） | x64 | 已汉化的 26H1u1 托盘，可选替换 |
| `full-zh_CN/26H2` | VMware Workstation 26H2（26.5.0 build 25993741） | x64 | 已汉化的 26H2 托盘，可选替换 |

`deploy.ps1` 不会自动识别或匹配 VMware 版本，部署时由用户在列表中选择与已安装版本对应的汉化包（脚本会显示检测到的安装版本供参考）。脚本会读取已安装的 `vmware.exe` 与汉化包中 `vmui-zh_CN.dll` 的 PE 架构，架构不一致时拒绝部署。

## 使用方法

### 双击运行（推荐）

1. 关闭 VMware Workstation 及所有虚拟机。
2. 双击 `一键汉化.bat`，按提示输入与已安装 VMware 版本对应的汉化包序号（17.x 选 1，26H1u1 选 2，26H2 选 3）；完整汉化包会同时替换中文托盘，随后在 UAC 窗口点击“是”即可。
3. 如需还原英文，双击 `一键恢复英文.bat`，自动选择最新一次成功备份并还原。

### 命令行

1. 关闭 VMware Workstation 及所有虚拟机。
2. 在本目录中打开 PowerShell 并运行：

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\deploy.ps1" -Auto

   # 交互式手动选择模式
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\deploy.ps1"

   # 不询问托盘、强制替换中文托盘
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\deploy.ps1" -Auto -WithTray

   # 不汉化虚拟网络编辑器
   powershell -NoProfile -ExecutionPolicy Bypass -File ".\deploy.ps1" -Auto -WithoutVmnetcfg
   ```

3. 两种模式都会列出可用汉化包，输入序号选择；`-Auto` 模式下托盘按汉化包默认策略处理（完整汉化包默认替换中文托盘，17 官方包默认保留官方托盘），交互模式还会询问是否替换托盘。
4. 在 UAC 窗口中点击“是”，随后由提权子进程完成文件操作。

脚本会：

- 将 `vmui-zh_CN.dll`、`vmappsdk-zh_CN.dll` 和 `vmware.vmsg` 写入 `<安装目录>\messages\zh_CN`；
- 按所选汉化包替换 `<安装目录>\vmware-tray.exe`；
- 汉化虚拟网络编辑器（支持 26H1u1、26H2）：`vmwarebase.dll` 的 `Locale_GetUserLanguage` 对虚拟网络编辑器进程短路返回空语言，使其即使词库已有中文仍显示英文；脚本将该处条件跳转改为 NOP（6 字节）并把 `vmnetcfg.exe` 窗口标题改为中文。补丁按原文件 SHA-256 精确锁定，指纹不匹配时自动跳过并记录日志；替换前会停止 VMware Authorization Service（`VMAuthdService`），完成后重新启动。`-Auto` 模式默认汉化，可用 `-WithoutVmnetcfg` 跳过；交互模式会询问；
- 在 `%APPDATA%\VMware\preferences.ini` 中设置 `pref.locale = "zh_CN"`，使中文成为默认启动语言；
- 将每个被覆盖的文件备份到 `backup\<时间戳>\`，并生成 `manifest.json` 和 `deploy.log`。

若在开始修改文件之后发生错误，脚本会自动回滚。

## 恢复

双击 `一键恢复英文.bat`（等价于 `restore.ps1 -Auto`），或运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\restore.ps1"
```

选择要恢复的备份（默认最新）。脚本会还原被覆盖的文件，删除部署时新增的文件，恢复被替换的托盘程序和虚拟网络编辑器文件（`vmwarebase.dll`、`vmnetcfg.exe`），并将 `pref.locale` 恢复为原值（原来不存在则删除该行）。恢复同样需要管理员权限。

备份保留在 `backup\` 中。如需手动恢复，可从备份的 `files\` 目录复制文件，具体记录见 `manifest.json`。

## 注意事项

- 修改 Program Files 需要管理员权限，两个脚本均通过 `Start-Process -Verb RunAs` 自动提权。
- 资源 DLL 和替换后的托盘程序因资源移植而不再具有有效签名，杀毒软件或 SmartScreen 可能提示风险，属正常现象。虚拟网络编辑器补丁同样会使 `vmwarebase.dll` 与 `vmnetcfg.exe` 的数字签名失效；原文件均有备份，可用恢复脚本还原。
- 已存在的 `messages\zh_CN` 目录会被覆盖并备份；在原本为英文的干净安装上，恢复时该目录会被删除。
- 17 与 26 的汉化包不可混用：17 为 x86 二进制，26 为 x64 二进制；26H1u1 与 26H2 之间也请按已安装版本选择对应汉化包。
- 升级 VMware 后如需重新部署，请先恢复或重装应用，避免残留旧版本语言文件。
- 脚本适用于 Windows PowerShell 5.1，以 UTF-8（带 BOM）保存。
- 已在 Windows 11（build 26100）x64、VMware Workstation 26H1u1（26.0.1 build 25688693）与 26H2（26.5.0 build 25993741）上测试。

## 参考

虚拟网络编辑器的汉化思路与 26H2 初始方案来自已关闭的 PR #3（@guangnx）：将 `vmwarebase.dll` 中 `Locale_GetUserLanguage` 的语言支持短路跳转改为 NOP，并替换 `vmnetcfg.exe` 窗口标题。本实现在此基础上补充了 26H1u1 补丁规格、标题的 NUL 精确匹配与数量校验，并在 26H1u1、26H2 上分别实测。

## 免责声明

汉化资源提取或改编自 VMware Workstation 安装程序，版权归 VMware 所有。请在拥有合法授权的本地 VMware Workstation 上使用。本项目与 Broadcom、VMware 无关。
