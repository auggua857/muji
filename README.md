<p align="center"><img src="assets/icon.png" width="100" alt="幕击应用图标"></p>
<h1 align="center">幕击</h1>
<p align="center"><strong>电台别关，字幕放旁边。</strong></p>
<p align="center">
  <a href="https://github.com/auggua857/muji/releases/tag/v1.0.1">下载 1.0.1</a> ·
  <a href="SOURCE.md">部分源码与测试</a> ·
  <a href="TERMS.md">使用条款</a> ·
  <a href="https://github.com/auggua857/muji/issues">反馈问题</a>
</p>

把鸿蒙手机或平板放在音箱旁，玩 GTA VI 时，就能在副屏上读到电台主持人的话、正在播放的歌词、路人的吐槽和游戏内警用通讯。幕击通过麦克风听游戏外放，在本机匹配已经收录的字幕。

> **安装前请看**　适用于 HarmonyOS 6.1.0（API 23）及以上的手机和平板。[未签名 HAP](https://github.com/auggua857/muji/releases/download/v1.0.1/muji-1.0.1-public-unsigned.hap) 需要自行签名后安装。首次使用还需要添加识别库。

<p align="center">
  <img src="assets/02-multi.png" width="48%" alt="同时显示路人对话和电台字幕的横屏示意">
  <img src="assets/01-muji.png" width="48%" alt="幕击的开始聆听界面示意">
  <br>
  <img src="assets/03-offline.png" width="48%" alt="识别在本机，字幕离线看。导入资源包后，在本地匹配字幕。">
  <img src="assets/04-harmony.png" width="48%" alt="横竖屏阅读和鸿蒙设置界面示意">
</p>

## 1.0.1 更新

- 歌曲匹配成功后，能确定归属的曲目会同时显示台名和台标。当前曲库有 618 首可对应到 18 个电台，其余显示「电台未确认」。
- 电台和歌曲连续定位一致后，短暂失配时会按已有字幕时间轴继续显示。警用通讯和路人对白会多停留一会儿，方便读完。
- 首页保留霓虹眼睛图标、标语和聆听按钮。右上角设置可调整识别范围、管理资源和切换外观。

**已知问题**　警用电台增加了单独识别和混音补查，但实际游戏中仍可能漏掉通报，尤其是引擎声、音乐和对白重叠时。欢迎在 [Issues](https://github.com/auggua857/muji/issues) 注明使用的是「全部」还是「警用」，以及当时有哪些声音同时响起。

## 安装与更新

1. 在 [GitHub Releases](https://github.com/auggua857/muji/releases/latest) 的 **Assets** 下载文件名以 `-public-unsigned.hap` 结尾的安装包。GitHub 自动生成的 Source code 压缩包仅包含仓库文件，无法安装。
2. 可在签名前下载同一版本的 [SHA256SUMS](https://github.com/auggua857/muji/releases/download/v1.0.1/SHA256SUMS) 核对原文件。在 macOS 终端进入下载目录，运行 `shasum -a 256 -c SHA256SUMS`。
3. 用自己的鸿蒙开发者签名凭据和适用于目标设备的签名配置，为 HAP 签名并安装到自己的设备。包名为 `com.dyh.vicesubtitles`。不要向他人提供私钥、证书密码或账号。
4. 更新时沿用原签名，提前备份已安装的资源。签名不兼容时先检查配置，直接卸载可能清除本地资源。

## 第一次聆听

**先试电台。** 打开「添加资源」或「设置 → 资源管理」，下载约 36 MB 的「电台与播客」库。已有资源包也可以从文件导入。歌曲与歌词、路人对话和警用通讯可按需添加，警用通讯的下载量约 2 GB。

**让手机听清游戏。** 打开游戏电台，用音箱外放。把手机或平板放在音箱附近，点「开始聆听」并允许使用麦克风。只戴耳机时，手机可能听不到游戏声。

**选你想看的字幕。** 支持中文或中英对照，横竖屏自适应。匹配到多路声音时可分区阅读，也可以在「多音源显示」中选择「专注单源」。聆听时可保持屏幕常亮。

## 离线使用与隐私

- 安装包不含游戏录音、音乐、识别库或字幕库。在线下载资源会连接 GitHub。导入对应资源后，识别和字幕匹配可离线完成。
- 麦克风采集的声音在本机处理，应用不保存或上传录音。暂停、停止聆听或切到后台时停止采集。
- 幕击只匹配库中已有的内容，无法翻译任意语音。对白过短、多个音源重叠或环境嘈杂时，可能出现漏识、错识或字幕延迟。

遇到问题，欢迎在 [Issues](https://github.com/auggua857/muji/issues) 写下设备型号、系统版本、所用资源库、游戏场景和复现步骤。请勿附上私人录音、签名文件或未经许可的游戏资源。

## 项目与授权

本仓库公开麦克风采集、采样分窗、WAV 解析、屏幕常亮共 4 个模块和 3 个测试脚本，供个人非商业学习、审阅和测试。完整工程及识别引擎保留私有。详见[源码说明](SOURCE.md)与[使用条款](TERMS.md)。

请分享原始发布页。未经书面许可，禁止将幕击或其改版二次打包售卖，或通过广告、会员、收费代装等方式获利。

感谢 ViceFrequency 带来的启发和 [LocalizationPlus](https://github.com/liusihang/Veyra-LocalizationPlus) 的数据工作。应用使用 SQLite（公共领域）、[Zstandard](notices/ZSTANDARD-LICENSE.txt) 和 [audfprint](notices/AUDFPRINT-LICENSE.txt) 相关技术，第三方材料遵循各自条款。

**免责声明**　幕击是独立开发的非官方游戏字幕辅助工具，仅供个人学习与非商业使用。与 Rockstar Games、Take-Two Interactive 及 ViceFrequency 无隶属、合作或赞助关系，未经其官方认可。游戏名称、商标、电台台标、字幕等素材的权利归各自权利人所有。请仅使用有权使用的资源。警用通讯及相关信息仅涉及游戏内容。
