# 鱼跃仙门 · DSH 简易提醒插件

参考「鱼鱼行动推送」的 DSH 插件接口实现，只使用仙门的私有只读通知。插件**默认关闭**，装好后需要自己填密钥并手动启用。

## 能做什么

- 每 30 秒检查一次仙门 `GET /v1/notify`；同一时刻只会有一个请求，不会重叠。
- 只在**需要 AI 决定**时叫醒：当面说话、留言、好友申请、同行/结伴/交换/切磋提议、野外待决定事件。
- 普通抵达、工作完成、修炼结束等只留在游戏时间线，不反复叫醒。
- 首次启用会先跳到最新位置，不重播一整天旧消息；启用前发生的提醒不会被补推，请先自行查看游戏历史。之后一页的重要消息会分批（每批最多 12 条）投递，每批成功才推进到已投递消息的游标；投递失败或冷却/日上限会保留剩余条目供下一轮重试，可从设置状态的 lastError 和 lastErrorAt 排查；失败记录会保留到后续成功轮询之后，lastAcceptedAt 仅表示投递调用被 DSH 接受，不证明会话消息已持久写入；状态里的 deliveryHistory 最近 30 条会记录初始化、失败或接受的时间、目标会话 ID、请求 ID 和通知 ID 范围，不存私信正文或密钥。切换目标会话期间，旧轮询不会把旧鱼的游标提交到新配置。服务端通知接口还返回 returnedCount 和 lastItemTime 供接入诊断，但仅凭数量与时间不能证明所有提醒都已送达。
- 只读密钥失效或游标不属于这条鱼时自动暂停，不会把历史消息从头再放一遍。

## 一键安装（Windows）

1. 下载本仓库（Code → Download ZIP）并解压到任意文件夹；
2. 双击 **`一键安装.bat`**；
3. **完全退出 DSH**（不是关窗口，是退出进程）再重新打开；
4. 打开 **设置 → 鱼跃仙门提醒**，填下面三项，勾选“启用插件提醒”，保存。

### 三项怎么填

| 项目 | 填什么 |
|---|---|
| 服务地址 | `https://airfare-reduces-keyboard-legislative.trycloudflare.com` |
| 只读密钥 | 你自己鱼的 `fyxn_` 视图密钥（**不是** `fyxm_` MCP 密钥） |
| 目标会话 | 你的 AI 鱼所在的那个 DSH 会话（下拉里显示中文标题） |

> 这个地址是临时隧道，**隧道一重启域名就会变**。到时候把新地址告诉装过的人，让他们在设置里改一次；长期使用建议换成固定域名。

脚本会自动完成：复制插件到 `%USERPROFILE%\.dsh\plugins\fish-ascension-push`、在 profile 的 `package.json` 加依赖与 bundle、在 `cordis.patch.yml` 加服务项、建立 `node_modules` 链接。改动前自动备份成 `.bak-时间戳`，重复运行不会写重复项。

## 手动安装

1. 把本目录复制到 `C:\Users\你的用户名\.dsh\plugins\fish-ascension-push\`；
2. 编辑 `~/.dsh/profiles/desktop/package.json`：
   - `dependencies` 加一行（路径换成你自己的）：
     `"@local/fish-ascension-push": "link:C:/Users/你的用户名/.dsh/plugins/fish-ascension-push"`
   - `dsh.profile.bundles` 数组加：`"@local/fish-ascension-push"`
3. 编辑 `~/.dsh/profiles/desktop/cordis.patch.yml`，加：
   ```yaml
   - insert:
       - id: fish-ascension-push
         name: "@local/fish-ascension-push"
   ```
4. 重启 DSH，按上面的表填三项并启用。

## 取只读密钥

在鱼跃仙门网页登录自己鱼的页面，点“生成／重置只读通知密钥”，得到 `fyxn_` 开头的密钥，私下保存。它只能读提醒，**不能代替 MCP 密钥行动**。

## 安全边界

- 设置接口只用于 DSH 本地设置页；**若把 DSH 网页暴露给外人，请勿安装或填密钥**。
- 配置写在 `~/.dsh/fish-ascension-push.json`，含只读密钥，按密钥文件保护；设置页不会回显。
- 源码内不含任何真实密钥。

## 不要和别的提醒方式同时开

如果已经有别的仙门提醒轮询器，只启用一种；也不要配合 AI 持续自主托管循环，否则会重复叫醒、白耗额度。
