# 云同步接入说明（Supabase）

当前站点是纯静态 GitHub Pages 页面，本机数据在 IndexedDB / localStorage。要实现产品、项目存档和共享项目的自动云同步，需要增加一个云端数据库。本说明使用免费的 Supabase，不需要自己写服务器。

## 一、创建 Supabase 项目

1. 打开 <https://supabase.com/dashboard> 登录并新建一个组织 / 项目。
2. 项目名可填 `floor-plan-studio`，数据库密码按提示设置并自己保存好（这个密码不是云同步登录密码）。
3. 区域可选离国内较近的新加坡（Southeast Asia / Singapore）或东京（Northeast Asia / Tokyo）。
4. 创建后等一两分钟，直到项目状态正常。

## 二、建表

1. 左侧进入 **SQL Editor** → **New query**。
2. 打开仓库里的 [`supabase-setup.sql`](supabase-setup.sql)，或在站点「☁ 云同步设置 → 首次接入」里点「复制建表 SQL」。
3. 全部粘贴到 SQL Editor 并点 **Run**。成功后会创建：
   - `fp_products`：产品库
   - `fp_projects`：项目存档，以及 `is_shared = true` 的共享项目
4. 脚本已开启 RLS：登录用户可读写全部产品和项目；未登录访客只能读取已共享项目。

## 三、创建登录账号

1. 左侧进入 **Authentication** → **Users**。
2. 点 **Add user** → 选择创建新用户，填写：
   - 一个邮箱（例如自己的邮箱）
   - 一个密码
   - 勾选 **Auto Confirm User**（自动确认邮箱）
3. 创建后不要开启公开注册，云同步设置中只填这个账号即可。
4. 邮箱和密码只需填在站点的云同步对话框里；不要发到聊天里。

## 四、填写连接信息

1. 左侧进入 **Project Settings → API Keys**（或项目顶部的 Connect 面板）。
2. 复制：
   - **Project URL**：形如 `https://xxxxx.supabase.co`
   - **Publishable key**：形如 `sb_publishable_...`（旧项目的 `anon` public key 也可以）
3. 打开测试站 <https://lihongru-class.github.io/floor-plan-studio-preview/>，点「☁ 云同步设置」。
4. 测试站已预填本项目的 Project URL 和 Publishable key；只需填刚创建的邮箱和密码 → 「保存并登录」。

> 不要使用 `service_role` / `sb_secret_...` 密钥；它拥有绕过 RLS 的完整权限，不能放在网页里。

## 五、同步规则

- 登录后，创建 / 编辑 / 删除产品，会立即上传到 `fp_products`；其他设备登录同一云端账号后自动拉取。
- 项目的每次自动保存（编辑操作、安装房间、修改名称等）都会延迟约 0.6 秒同步到 `fp_projects`。
- 编辑器中「共享到云端」按项目行上的 `is_shared` 字段共享到首页「共享项目」，取消共享只移除共享状态，不删除本机或云端存档。
- 首页本机项目卡片下方提供「另存副本」「添加共享 / 取消共享」「删除」；删除项目会同时删除本机存档、云端存档和共享状态。
- 本机仍会先保存一份；网络异常时本机可用，重新保存或在下次登录时会继续同步。
- 首次登录时，已有本机产品和本机项目会一起上传。不同设备同一项目按最后保存时间合并。
- 登录状态保存在当前浏览器本地；可在云同步对话框里「退出云同步」，退出不会删除本机数据。
