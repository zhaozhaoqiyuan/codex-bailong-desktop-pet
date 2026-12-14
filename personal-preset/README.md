# 龙娘自由漫游配置 v0.1.0

这份配置用于原作者的白龙桌宠，保持同一套龙娘形象与动作。它只修改桌宠行为设置，不包含程序安装包、人物动画、账号、聊天记录或 API 密钥。

## 下载和使用

1. 从[原作者发布页](https://github.com/Wunsch2048/codex-bailong-desktop-pet/releases/latest)安装 Windows 版白龙桌宠。建议使用 v1.11.0 或更新的兼容版本。
2. 启动桌宠，在“设置 → 素材”下载并启用原作者的龙娘动画。人物形象、35 个动作及播放效果由原作者程序和素材提供。
3. [下载本配置包](https://github.com/zhaozhaoqiyuan/codex-bailong-desktop-pet/releases/download/preset-v0.1.0/bailong-free-roam-preset-0.1.0.zip)，完整解压，双击 `apply.cmd`。已运行的桌宠会正常退出、保存设置并重新启动，无需管理员权限。

只下载仓库源码时，也可以进入 `personal-preset` 文件夹双击 `apply.cmd`。Windows 自带 PowerShell 5.1 即可运行。本脚本不下载文件、不安装软件、不修改系统安全设置；启动器仅为本次脚本进程指定执行策略，不修改系统或用户的持久执行策略。

## 应用后的设置

| 项目 | 设置 |
| --- | --- |
| 自主走动 | 开启，活动区覆盖当前屏幕，可上下左右移动 |
| 始终置顶 | 开启 |
| 视频和全屏避让 | 关闭 |
| 仅在 Codex 获得焦点时显示 | 关闭 |
| 贴边收纳隐藏 | 关闭 |
| 移动锁定、鼠标穿透 | 均关闭 |
| 随机动作、自言自语、动作台词 | 开启 |
| 工作时自动闲聊 | 保持安静；主动点击与系统提醒遵循原程序规则 |
| 人物比例 | 100% |
| 基础移动速度 | 55 px/s |
| 随机动作间隔 | 20 秒 |
| 拖拽物理、Codex 状态动作 | 开启 |

自主走动依赖原程序的动作调度，会在待机时进行；工作动作、拖动或打开设置时可能停留。置顶设置不能保证覆盖系统安全桌面、锁屏或所有独占全屏程序。

右键人物后，在“手动动作”里选择待机、互动或工作动作。配置不会新增人物素材、电脑操作能力、自动读文件权限或管理员权限。

## 设置保留与恢复

脚本只合并 `preset.json` 中列出的 27 个字段，保留原有主题、聊天配置、自定义按钮、窗口位置等其他字段。不会读取或上传 Codex 登录文件、聊天数据库或个人文档。已有设置将原样备份到当前桌宠数据目录的 `preset-backups` 文件夹。

恢复方法：从托盘退出桌宠，在数据目录将需要的 `preset-backups/settings-日期.json` 复制回 `settings.json`，再启动桌宠。默认数据目录是 `%LOCALAPPDATA%\BailongEnhanced`；自定义位置以原程序安装登记为准。

高级用法：在已经退出桌宠的情况下，使用 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\apply.ps1 -DataDirectory "实际数据目录" -NoRestart`。`-NoRestart` 仅供已退出程序或隔离测试使用；不要在桌宠仍运行时使用它。

## 来源与授权

本仓库是 [Wunsch2048/codex-bailong-desktop-pet](https://github.com/Wunsch2048/codex-bailong-desktop-pet) 的公开 Fork，上游角色和基础程序来源于 [jingh12312-rgb/bailong-desktop-pet](https://github.com/jingh12312-rgb/bailong-desktop-pet)。原始署名、授权说明和文件均保留。

上游没有统一 MIT 许可证，Fork 及本配置包不扩展原程序、人物素材或第三方依赖的许可。人物动画和可执行程序仍从原作者发布页取得；本 Release 仅分发本目录新增的配置、脚本和说明。详情参阅仓库 [NOTICE.md](https://github.com/zhaozhaoqiyuan/codex-bailong-desktop-pet/blob/main/NOTICE.md)。

## 验证范围

本配置包通过 Windows PowerShell 5.1 的隔离配置合并检查，覆盖原字段保留、原文件备份，以及损坏或缺失设置时保持原文件不变。原桌宠程序、动画和上游二进制未在本 Fork 中重新构建，也未声称完成上游整套程序发布验收。
