# 🎵 自然音乐歌单推荐与收藏系统

> 一个基于 **Java EE（Servlet + JSP + JSTL）** 的自然音乐歌单 Web 应用，包含歌单管理、标签分类、收藏与个性化推荐。

![Java](https://img.shields.io/badge/Java-8-orange)
![Servlet](https://img.shields.io/badge/Servlet-4.0-blue)
![JSP](https://img.shields.io/badge/JSP-2.3-green)
![Tomcat](https://img.shields.io/badge/Tomcat-9.x-yellow)
![H2](https://img.shields.io/badge/H2-1.4.200-purple)
![Gradle](https://img.shields.io/badge/Gradle-7.6.4-02303A)

---

## 课程设计信息

| 项 | 内容 |
|---|---|
| 题目名称 | 自然音乐歌单推荐与收藏系统 |
| 题目类别 | 自拟（自然音乐歌单推荐与收藏） |
| 题目 / 抽题编号 | 自拟题目，无需抽题编号 |
| 姓名 / 学号 | 何红冲 / 24110741053 |
| AI 工具声明 | 开发过程使用豆包 AI 编程助手辅助代码审阅、脚本与文档草案生成；明细见 `AI_LOG.md`，未整包提交 AI 生成项目，未伪造运行结果 |

## 项目简介

本项目以「自然音乐（雨声、森林、海浪、鸟鸣等）」为主题，实现了一个完整的 Java EE Web 应用：

- 用户浏览歌单、按标签筛选、搜索
- 收藏 / 取消收藏歌单
- 基于收藏行为进行个性化推荐，并展示**推荐匹配占比**
- 内嵌 H2 数据库，**零安装、零配置**，首次启动自动建表并写入演示数据

无需 MySQL、无需 Spring，克隆后打一个 WAR 包丢进 Tomcat 即可运行。

---

## 功能特性

| 模块 | 功能 | 实现要点 |
|---|---|---|
| **歌单** | 歌单列表、详情、按标签筛选、关键字搜索 | `PlaylistDAO` / `PlaylistService` / `PlaylistServlet` |
| **标签** | 15 个标签（雨声、森林、海浪、助眠、专注…） | `tag` 表 + `playlist_tag` 多对多关联 |
| **收藏** | 收藏 / 取消收藏、我的收藏列表、收藏数统计 | `FavoriteDAO`，`UNIQUE(user_id, playlist_id)` 防重复 |
| **推荐** | ① 标签内容推荐（含匹配占比）<br>② 协同过滤 UserCF（余弦相似度）<br>③ 相似歌单（标签重合度）<br>④ 热门兜底 | `RecommendService` |
| **歌曲** | 歌曲库列表、按歌名/艺术家/自然声类型搜索 | `SongDAO` / `SongServlet` |
| **用户** | 演示用户切换（不同收藏 → 不同推荐结果） | `HttpSession` 保存当前用户 |

### 推荐算法说明

1. **标签内容推荐（可解释性强）**

   统计当前用户已收藏歌单的标签权重，对所有未收藏歌单计算命中权重：

   ```
   匹配占比 = 命中偏好标签权重之和 / 用户偏好标签总权重 × 100%
   ```

2. **协同过滤（UserCF）**

   找到与当前用户收藏重叠度高的其他用户，相似度使用余弦公式：

   ```
   similarity = |共同收藏| / sqrt(|我的收藏| × |TA的收藏|)
   ```

3. 两类结果按得分融合排序，推荐页展示**推荐来源占比**（标签匹配 vs 协同过滤）。

---

## 技术栈

| 分类 | 技术 | 版本 |
|---|---|---|
| 语言 | Java | 8（JDK 1.8） |
| Web 规范 | Servlet | 4.0（`javax.servlet`） |
| 视图 | JSP + JSTL + EL | 2.3 / 1.2 / 3.0 |
| 容器 | Apache Tomcat | 9.x |
| 数据库 | H2 Database（文件模式） | 1.4.200 |
| 数据访问 | 原生 JDBC + DAO 分层 | — |
| 构建 | Gradle Wrapper | 7.6.4 |
| 架构 | `entity / dao / service / web` 四层 | — |

> **为什么用 `javax.servlet` 而不是 `jakarta.servlet`？** Tomcat 9 实现的是 Java EE 8 规范，包名为 `javax.*`；从 Tomcat 10 / Jakarta EE 9 起才改为 `jakarta.*`。

---

## 快速开始

### 环境要求

| 依赖 | 版本要求 | 说明 |
|---|---|---|
| JDK | 1.8+ | 需配置 `JAVA_HOME` |
| Apache Tomcat | 9.x | 仅支持 Tomcat 9（10+ 包名不同，无法运行） |
| Gradle | 无需安装 | 项目自带 Wrapper |
| 数据库 | **无需安装** | H2 已内置于 `WEB-INF/lib` |

Tomcat 9 下载：<https://tomcat.apache.org/download-90.cgi>

### 1. 克隆项目

```bash
git clone https://github.com/HH-C527/javaee-cd-2026-24110741053-hehongchong.git
cd javaee-cd-2026-24110741053-hehongchong
```

> 仓库已包含 `lib/servlet-api.jar`、`lib/h2-1.4.200.jar`、`lib/jstl-1.2.jar`，**克隆后无需联网下载依赖**。

### 2. 打包 WAR

**Windows：**

```powershell
.\gradlew.bat clean war
```

**Linux / macOS：**

```bash
chmod +x gradlew
./gradlew clean war
```

产物：`build/libs/music.war`

### 3. 部署到 Tomcat

先停止 Tomcat（若正在运行）：

```bash
# Linux / macOS
$CATALINA_HOME/bin/shutdown.sh

# Windows
%CATALINA_HOME%\bin\shutdown.bat
```

复制 WAR 包：

```bash
# Linux / macOS
cp build/libs/music.war $CATALINA_HOME/webapps/

# Windows
copy build\libs\music.war %CATALINA_HOME%\webapps\
```

启动 Tomcat：

```bash
# Linux / macOS
$CATALINA_HOME/bin/startup.sh

# Windows
%CATALINA_HOME%\bin\startup.bat
```

### 4. 访问应用

```
http://localhost:8080/music/
```

> 上下文路径由 WAR 文件名决定：`music.war` → `/music`。
> 如需直接访问 `http://localhost:8080/`，将包名改为 `ROOT.war`（会覆盖 Tomcat 自带 ROOT 应用）。

首次启动会自动完成数据库初始化，Tomcat 日志中可见：

```
[AppInitListener] 开始初始化数据库...
[SchemaInit] 演示数据初始化完成
[SchemaInit] 数据库就绪: C:/Users/<用户名>/javatest-music/music
```

### 5. 停止与卸载

```bash
# 停止 Tomcat
$CATALINA_HOME/bin/shutdown.sh

# 卸载应用（删除部署产物）
rm -rf $CATALINA_HOME/webapps/music $CATALINA_HOME/webapps/music.war
```

---

## 页面路由

| 路径 | 说明 |
|---|---|
| `/music/` | 首页：热门歌单 + 个性化推荐 + 标签云 |
| `/music/playlists` | 歌单列表（支持 `?tag=雨声`、`?keyword=助眠`） |
| `/music/playlist?id=1` | 歌单详情：歌曲列表 + 相似歌单推荐 |
| `/music/recommend` | 推荐页：推荐列表 + 匹配占比 + 来源占比条 |
| `/music/favorites` | 我的收藏 |
| `/music/songs` | 歌曲库（支持 `?keyword=海浪`） |
| `/music/user/switch?userId=2` | 切换演示用户（收藏与推荐随之变化） |
| `/music/favorite/toggle?playlistId=1` | 收藏 / 取消收藏 |

---

## 开发模式运行（IDEA）

不想每次打包的话，可以直接在 IDEA 中运行：

1. IDEA → **Open** 选择项目根目录，等待 Gradle 同步完成
2. 安装 **Smart Tomcat** 插件（或使用 IDEA Ultimate 的 Tomcat 配置）
3. 新建 Smart Tomcat 运行配置：
   - **Tomcat Server**：本地 Tomcat 9 目录
   - **Deployment Directory**：`<项目根>/src/main/webapp`
   - **Context Path**：`/`
   - **Server Port**：8080
4. 运行前执行 **Build → Rebuild Project**（类文件输出到 `out/production/javatest`，插件会自动挂载为 `WEB-INF/classes`）
5. 访问 `http://localhost:8080/`

> 修改 JSP 后刷新浏览器即可生效；修改 Java 代码需先 **Rebuild**。

---

## 部署方式对比

| 方式 | 适用场景 | 优点 | 缺点 |
|---|---|---|---|
| WAR 部署到 Tomcat | 演示 / 交付 / 生产 | 标准、可移植、一条命令部署 | 改代码需重新打包 |
| IDEA + Smart Tomcat | 本地开发 | 热更新快、调试方便 | 依赖 IDEA 与插件配置 |
| 命令行独立实例 | 多环境并存 | 可自定义端口与目录 | 需手动准备 `CATALINA_BASE` |

---

## 项目结构

```
javatest/
├── build.gradle / settings.gradle / gradle.properties
├── gradlew / gradlew.bat / gradle/wrapper/   # Gradle Wrapper
├── lib/                            # 编译期依赖（必须提交）
│   ├── servlet-api.jar
│   ├── h2-1.4.200.jar
│   └── jstl-1.2.jar
├── db/                             # 建库与初始化脚本
│   ├── schema.sql                  # 7 张表 DDL + 索引
│   └── data.sql                    # 演示数据（用户/歌曲/歌单/标签/收藏）
├── docs/
│   ├── 需求/需求规格说明书.md
│   ├── 设计/架构设计说明书.md · 数据库设计说明书.md · 接口清单.md
│   ├── 测试/测试用例集.md · 测试报告.md · 缺陷登记与回归记录.md
│   └── 工程总结报告.md
├── AI_LOG.md                       # AI 协作记录（分级登记）
└── src/main/
    ├── java/com/example/music/
    │   ├── entity/                 # Song、Playlist、Tag、User、Favorite、RecommendItem
    │   ├── dao/                    # 5 个 DAO，手写 JDBC
    │   ├── service/                # 业务层，含 RecommendService 推荐算法
    │   ├── web/                    # 7 个 Servlet + 启动监听器
    │   └── util/                   # DBUtil、SchemaInit、SessionUtil
    └── webapp/
        ├── index.jsp               # 根路径转发到首页
        ├── css/style.css
        └── WEB-INF/
            ├── web.xml             # 欢迎页、session、错误页
            ├── lib/                # 运行时依赖（h2 + jstl）
            └── views/              # 7 个 JSP 页面 + common/header、footer
```

### 文档索引
| 文档 | 路径 |
|---|---|
| 需求规格说明书 | `docs/需求/需求规格说明书.md` |
| 架构设计说明书 | `docs/设计/架构设计说明书.md` |
| 数据库设计说明书 | `docs/设计/数据库设计说明书.md` |
| 接口清单 | `docs/设计/接口清单.md` |
| 测试用例集 | `docs/测试/测试用例集.md` |
| 测试报告 | `docs/测试/测试报告.md` |
| 缺陷登记与回归记录 | `docs/测试/缺陷登记与回归记录.md` |
| 工程总结报告 | `docs/工程总结报告.md` |
| AI 协作记录 | `AI_LOG.md` |

---

## 数据库说明

| 项 | 值 |
|---|---|
| 类型 | H2 文件数据库（MySQL 兼容模式） |
| JDBC URL | `jdbc:h2:file:<用户主目录>/javatest-music/music;AUTO_SERVER=TRUE;MODE=MySQL` |
| 数据文件 | Windows：`C:\Users\<用户名>\javatest-music\music.mv.db`<br>Linux/macOS：`~/javatest-music/music.mv.db` |
| 用户名 / 密码 | `sa` / 空 |
| 初始化 | 应用启动时 `SchemaInit` 加载 `db/schema.sql` 建表（DDL 唯一来源）；仅当 `song` 表为空时写入演示数据 |

**表结构：**

| 表 | 说明 |
|---|---|
| `user` | 用户（演示用 3 个用户） |
| `song` | 歌曲（14 首自然音乐） |
| `playlist` | 歌单（8 个） |
| `tag` | 标签（15 个） |
| `playlist_song` | 歌单-歌曲关联（多对多） |
| `playlist_tag` | 歌单-标签关联（多对多） |
| `favorite` | 收藏记录（`user_id + playlist_id` 唯一） |

**重置数据：** 删除 `javatest-music` 目录后重启 Tomcat，会重新建表并写入演示数据。

> H2 文件库仅适合演示与单机部署；多实例或生产环境请迁移到 MySQL（DAO 层使用标准 JDBC，只需替换 `DBUtil` 中的 URL 与驱动）。

---

## 常见问题

| 现象 | 原因 / 解决 |
|---|---|
| 访问 `/` 显示 Tomcat 欢迎页 | 应用上下文为 `/music`，请访问 `http://localhost:8080/music/` |
| 404 | WAR 尚未解压完成，稍等或查看 `logs/catalina.*.log`；确认 `webapps/music/` 已生成 |
| 500 + `ClassNotFoundException: org.h2.Driver` | WAR 内缺少 `WEB-INF/lib/h2-*.jar`，执行 `gradlew clean war` 重新打包 |
| JSP 报「无法找到标签库」 | 缺少 JSTL，确认 `WEB-INF/lib/jstl-1.2.jar` 存在 |
| 端口被占用 | `netstat -ano \| findstr :8080`（Windows）或 `lsof -i:8080`（macOS/Linux），停止占用进程或修改 `conf/server.xml` |
| 页面中文乱码 | 启动参数加 `-Dfile.encoding=UTF-8`；页面已统一 `charset=UTF-8` |
| 收藏数据「丢失」 | 数据存放在**启动 Tomcat 的用户主目录**，换用户/服务账户会读到新库 |
| IDEA 编译报「程序包 javax.servlet 不存在」 | 确认 `lib/servlet-api.jar` 已提交并被 IDEA 识别（`File → Project Structure → Modules → Dependencies`） |

---

## 打包与部署检查清单

- [ ] `lib/` 下 3 个 jar 已提交（`.gitignore` 已配置 `!lib/*.jar`）
- [ ] `gradlew clean war` 执行成功，产物为 `build/libs/music.war`
- [ ] WAR 内包含 `WEB-INF/classes`、`WEB-INF/lib`、`WEB-INF/views`
- [ ] Tomcat 版本为 9.x（非 10+）
- [ ] 端口 8080 未被占用
- [ ] 访问 `/music/` 返回首页，日志出现 `[SchemaInit] 数据库就绪`

---

## 版本与提交说明

仓库已关联远端：`https://github.com/HH-C527/javaee-cd-2026-24110741053-hehongchong.git`。提交信息采用 `类型(范围): 说明` 格式，类型取 `feat / fix / refactor / docs / test / chore`。

### 分支模型
| 分支 | 作用 |
|---|---|
| `main` | 可运行主干，节点验收后由 `dev` 合入 |
| `dev` | 集成分支，新功能从 `dev` 切出 `feature/功能名`，完成后合回 `dev` |
| `feature/*` | 功能分支，按功能命名（如 `feature/playlist-recommend`） |

### 里程碑标签
| 标签 | 节点 | 对应产出 |
|---|---|---|
| `v0.1` | 需求冻结 | 需求规格说明书、用例模型、功能与非功能清单、验收标准 |
| `v0.2` | 架构评审通过 | 架构设计、数据库设计、接口清单、技术选型 ADR |
| `v0.5` | 中期可运行版本 | 歌单 / 歌曲 / 收藏 / 推荐核心功能可运行，db 脚本可重建 |
| `v1.0` | 答辩版本 | 功能、需求 / 设计 / 测试文档、数据库脚本、AI 记录与工程总结齐备 |

```bash
git add .
git commit -m "docs: 补齐需求/设计/测试文档与数据库脚本"
git push origin dev      # 功能先合入 dev，验收后再合入 main
```

> 提交前请确认 `lib/*.jar` 与 `src/main/webapp/WEB-INF/lib/*.jar` 出现在 `git status` 中（约 3MB），否则他人克隆后无法编译。

---

## License

本项目仅用于学习与演示，可自由使用与修改。
