# 大富翁课程项目

这是一个单机版大富翁 MVP，采用 Vue + Java SSM + MySQL。后端是传统 SSM：`Spring` 管理业务对象和事务，`SpringMVC` 提供接口，`MyBatis` 访问数据库。代码按三层架构组织：`Controller` 负责接口，`Service` 负责游戏规则，`Mapper` 负责数据库访问。地图存储在 MySQL 表中，游戏进度以 JSON 存档保存到数据库。

## 功能覆盖

- **4-8 个玩家**：创建游戏时支持 4-8 个玩家，可动态添加/删除玩家。
- **至少 1 个 AI 玩家**：前端会在 AI 回合自动调用后端 AI 行动接口。
- **音乐开关**：使用代理模式实现音乐播放控制，支持自动播放和点击切换。
- **地图存储在 `board_cells` 表中**：可通过 SQL 直接增删改。
- **开局设置玩家名称、头像文字、是否 AI、初始资金**。
- **双骰子随机移动**：支持空地购买、他人房产缴租、自己房产升级、幸运、不幸、监狱、医院、税务局。
- **玩家现金为负时破产**：最后幸存玩家获胜。
- **游戏进度自动保存到 `game_saves` 表**：前端可读取存档继续游戏。

## 项目结构

```text
MonopolyGame
├── backend                 # Java SSM 后端
│   ├── src/main/java/com/monopoly
│   │   ├── controller      # 表现层
│   │   ├── service         # 业务逻辑层
│   │   │   ├── ai/         # AI 决策模块（策略模式）
│   │   │   ├── card/       # 幸运、不幸卡牌系统
│   │   │   ├── cell/       # 单元格处理（工厂模式）
│   │   │   ├── command/    # 游戏命令模式
│   │   │   └── memento/    # 游戏存档（备忘录模式）
│   │   ├── mapper          # 持久层
│   │   ├── entity          # 数据库实体
│   │   ├── dto             # 请求对象
│   │   └── model           # 游戏领域模型
│   ├── src/main/resources/jdbc.properties
│   ├── src/main/resources/spring/applicationContext.xml
│   ├── src/main/resources/spring/spring-mvc.xml
│   └── src/main/webapp/WEB-INF/web.xml
├── frontend                # Vue 3 前端
│   ├── src/
│   │   ├── components/     # 组件
│   │   │   ├── GameBoard.vue
│   │   │   ├── PlayerPanel.vue
│   │   │   └── MusicToggle.vue   # 音乐开关组件
│   │   ├── services/       # 服务
│   │   │   └── MusicService.js   # 代理模式音乐服务
│   │   ├── api/            # API 接口
│   │   ├── styles/         # 样式
│   │   └── App.vue
│   └── public/monopoly-assets/
│       ├── player/         # 玩家头像
│       ├── music/          # 音乐文件
│       └── ...             # 其他资源
└── db
    ├── schema.sql          # 建库建表
    └── seed.sql            # 初始地图
```

## 设计模式应用

- **命令模式** (`command/`)：游戏操作（掷骰子、购买、升级等）
- **工厂模式** (`cell/CellLandingHandlerFactory`, `card/CardDeckFactory`)
- **策略模式** (`ai/AiDecisionStrategy`)：支持规则 AI 和 LLM AI
- **备忘录模式** (`memento/`)：游戏状态保存与恢复
- **代理模式** (`MusicService.js`)：音乐播放控制，延迟初始化

## 数据库初始化

先确认 MySQL 已启动，然后执行：

```bash
mysql -u root -p < db/schema.sql
mysql -u root -p < db/seed.sql
```

默认后端连接配置在 `backend/src/main/resources/jdbc.properties`：

```properties
jdbc.url=jdbc:mysql://localhost:3306/monopoly_game
jdbc.username=root
jdbc.password=123456
```

如果你的 MySQL 密码不是 `123456`，修改这里即可。

## 启动后端（传统 SSM）

```bash
cd backend
mvn package
```

把生成的 `backend/target/monopoly-backend.war` 部署到 Tomcat 10.1，默认上下文路径是：

```text
http://localhost:8080/monopoly-backend
```

如果你用 IDEA，可以配置本地 Tomcat，把 `monopoly-backend:war exploded` 加到 Deployment。你的 IDEA 当前默认上下文可能是 `/monopoly_backend_war_exploded`，也可以手动把 Application context 设置为 `/monopoly-backend`。

## 启动前端

本机需要可用的 npm、pnpm 或 yarn。以 npm 为例：

```bash
cd frontend
npm install
npm run dev
```

前端默认运行在 `http://localhost:5173`。开发环境下，前端请求 `/api`，由 Vite 代理到 IDEA 当前默认的 Tomcat 上下文 `/monopoly_backend_war_exploded/api`，这样浏览器不会触发跨域问题。

如果你把 IDEA 的 Application context 改成了 `/monopoly-backend`，同步修改 `frontend/vite.config.js` 里的代理重写：

```js
rewrite: (path) => `/monopoly-backend${path}`
```

## 单机快速启动

如果你只想运行单机版，推荐直接使用下面的脚本：

```powershell
.\start-single-player-all.ps1
```

如果你想分开启动，也可以分别执行：

```powershell
.\start-single-player-backend.ps1
cd frontend
npm run dev
```

启动完成后，单机页面地址是：

```text
http://localhost:5173
```

## 局域网联机启动

如果你想让同一局域网下的其他电脑加入你创建的房间，推荐直接使用项目根目录下的两个脚本：

```powershell
.\start-lan-backend.ps1
.\start-lan-frontend.ps1
```

或者直接一键同时启动：

```powershell
.\start-lan-all.ps1
```

启动后：

- 前端地址形如：`http://你的局域网IP:5173`
- 后端地址形如：`http://你的局域网IP:8080/monopoly_backend_war_exploded/api`

使用步骤：

1. 先启动后端，再启动前端。
2. 在你的电脑浏览器打开前端局域网地址。
3. 切换到“联机”模式。
4. 点击“自动检测局域网 IP”按钮，自动填充推荐地址。
5. 把“联机服务器地址”填写为你的后端局域网地址。
6. 把“分享页面地址”填写为你的前端局域网地址。
7. 创建房间后复制分享链接发给同一局域网内的其他玩家。

注意事项：

- 你的电脑和其他玩家电脑必须在同一个局域网内。
- Windows 防火墙需要放行 `8080` 和 `5173` 端口。
- 后端当前使用本地 H2 数据库保存局域网联机数据，关闭后端后房间会失效。

可以使用下面两个脚本辅助排查：

```powershell
.\enable-lan-firewall.ps1
.\check-lan-env.ps1
```

## 音乐功能

音乐文件存放在 `frontend/public/monopoly-assets/music/`：
- `background.mp3` - 背景音乐
- `soundon.png` / `soundoff.png` - 开关图标

点击页面右上角（大富翁标题旁）的喇叭图标可控制音乐播放/暂停。

## 主要接口

- `GET /`：后端欢迎信息，用于确认 Tomcat 部署成功。
- `GET /api/health`：健康检查。
- `GET /api/board`：读取地图。
- `POST /api/games`：创建游戏。
- `GET /api/games`：读取存档列表。
- `GET /api/games/{id}`：读取指定存档。
- `POST /api/games/{id}/roll`：当前玩家掷骰子。
- `POST /api/games/{id}/buy`：购买当前空地。
- `POST /api/games/{id}/upgrade`：升级当前自己的房产。
- `POST /api/games/{id}/end-turn`：放弃操作并结束回合。
- `POST /api/games/{id}/ai-turn`：执行 AI 回合。

## 可继续扩展

- 网络多人版：增加 WebSocket，同步游戏状态和玩家操作。
- 地图编辑器：前端增加地图 CRUD 页面，对应后端增加 `board_cells` 管理接口。
- 道具系统：在 `GameState` 中增加玩家道具列表，并扩展幸运事件。
- 更细的资产清算：破产时将房产释放或转让给债权人。
- 更多设计模式：如观察者模式实现游戏事件订阅、状态模式实现玩家状态机等。

## 大语言模型 API Key

项目根目录提供了 `.env.example` 作为模板。你可以复制成 `.env` 并填写自己的 key：

```properties
LLM_API_KEY=你的真实API_KEY
LLM_BASE_URL=https://api.siliconflow.cn/v1
LLM_MODEL=你的模型名称
```

注意：Tomcat 不会自动读取 `.env`。在 IDEA 里运行时，推荐把同样的值添加到 Tomcat 的环境变量：

```text
Run / Debug Configurations -> Tomcat Server -> Environment variables
LLM_API_KEY=你的真实API_KEY
LLM_BASE_URL=https://api.siliconflow.cn/v1
LLM_MODEL=你的模型名称
```

`.env` 已加入 `.gitignore`，不要把真实 API Key 提交到代码仓库。
