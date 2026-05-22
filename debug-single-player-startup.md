# Debug Session: single-player-startup [OPEN]

## 用户症状
- 单机版当前无法运行
- 期望行为：单机模式可以正常创建/进入对局，不受联机功能影响

## 已知环境
- OS: Windows
- Project Root: `d:\Monopolygame-main`
- Frontend: Vue + Vite
- Backend: Java SSM + embedded Tomcat dev startup path exists

## 可证伪假设
1. 单机前端仍走 `/api` 代理，但当前后端没有按单机默认地址启动，导致创建游戏或读取地图失败。
2. 最近联机改动影响了 `App.vue` 的模式分支，单机模式 UI 能打开但单机数据流被错误重定向到了联机逻辑。
3. Vite 代理目标或上下文路径与当前后端 dev server 实际路径不一致，导致单机接口 404/502。
4. 单机启动依赖的基础接口（如 `/api/board` 或 `/api/games`）返回异常，页面因初始化失败表现为“无法运行”。
5. 前端虽然能加载，但运行时某个单机相关异常被吞掉，只在浏览器侧出现，需要通过埋点定位失败阶段。

## 调试计划
1. 仅添加运行时埋点，记录单机初始化和单机接口请求结果。
2. 复现单机故障并收集前后端证据。
3. 根据证据确认根因后做最小修复。
4. 修复后再次验证单机与联机都正常。

## 运行时证据
- `pre-fix` 浏览器埋点显示单机模式确实走 `offline` 分支，并成功调用 `/api/board`、`/api/games`、`POST /api/games`。
- 手动停止本地 `8080` 后，访问 `http://localhost:8080/monopoly_backend_war_exploded/api/health` 失败，证明单机运行依赖本地后端可达。
- 使用 `start-single-player-backend.ps1` 启动后，`/api/health -> {"status":"ok"}`，`/api/games -> []`，说明新的单机启动路径可正常恢复服务。

## 结论
- 假设 1 confirmed：单机前端依赖本地默认后端地址，未按该方式启动时会表现为“单机版无法运行”。
- 假设 2 rejected：埋点显示单机仍走 `offline` 分支，没有误入联机逻辑。
- 假设 3 rejected：在后端启动时，Vite 代理与上下文路径工作正常。
- 假设 4 rejected：单机基础接口在后端可达时返回正常。
- 假设 5 partially confirmed：当后端不可达时，用户侧缺少清晰提示，因此补充了更明确的报错。

## 已实施修复
- 新增 `start-single-player-backend.ps1`，固定按单机默认地址启动本地后端。
- 新增 `start-single-player-all.ps1`，一键启动单机前后端。
- 前端单机请求在后端不可达时给出明确提示：`单机后端未启动或不可达，请先启动本地后端服务。`
- README 已新增单机快速启动说明。
