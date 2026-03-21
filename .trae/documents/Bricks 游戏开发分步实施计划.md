# Bricks 游戏开发实施计划

本计划基于 `BricksPlan.md` (V2) 制定，旨在将当前示例应用改造为完整的《千字文》打砖块游戏。

## 🛠️ 环境与构建准备
**目标**: 确保编译环境正常，项目可构建。
1. **构建工具定位**: 确认使用 `C:\Users\dmgyc\AppData\Local\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat`。
2. **初始验证**:
   - 运行 `hvigorw clean` 清理项目。
   - 运行 `hvigorw assembleHap` 验证当前代码库的编译状态。
   - **自动修复**: 若遇环境配置错误（如 Node/OHPM 路径问题），自动修正 `local.properties` 或环境变量。

## 📅 阶段一：核心玩法实现 (Milestone 1)
**目标**: 实现可玩的打砖块核心循环（挡板、球、基础砖块）。
1. **完善数据模型 (`model/`)**:
   - 检查 `Ball`, `Paddle`, `Brick` 类，确保包含物理属性（位置、速度、碰撞箱）。
2. **实现游戏主循环 (`viewmodel/GameViewModel.ets`)**:
   - 实现 `gameLoop()`：驱动游戏帧更新。
   - 实现 `updatePhysics()`：处理球与墙壁、挡板的物理碰撞。
   - 实现 `drawEntities()`：在 Canvas 上绘制所有游戏实体。
   - **编译检查**: 每次修改后执行增量编译。
3. **联调 UI (`pages/GamePage.ets`)**:
   - 绑定 `GameViewModel` 数据到界面。
   - 实现挡板的触摸/拖拽控制。

## 📚 阶段二：关卡与文化植入 (Milestone 2)
**目标**: 接入《千字文》数据，实现“一字一关”生成逻辑。
1. **数据管理器升级 (`common/data/ThousandCharDataManager.ets`)**:
   - 实现 `getLevelBricks(levelIndex)`：
     - **投影逻辑**: 将汉字点阵映射到砖块矩阵（灰色不可碎）。
     - **填充逻辑**: 空白处填充绿色砖块（可碎）。
     - **闭环检测**: 识别并随机打破灰色砖块形成的封闭区域（确保可通关）。
2. **关卡流程控制**:
   - 在 `GameViewModel` 中集成关卡加载与切换。
   - 实现胜利判定（所有绿色砖块清除）与失败判定（生命耗尽）。
3. **顶部信息栏**:
   - 展示当前关卡所属的 8 字句，并高亮当前字。

## 🚀 阶段三：道具与完善 (Milestone 3)
**目标**: 增加游戏趣味性与视觉反馈。
1. **道具系统 (`model/Prop.ets` & `GameViewModel`)**:
   - 实现道具掉落逻辑（击碎绿色砖块随机掉落）。
   - 实现道具效果：加长/缩短挡板、分裂球、变速等。
2. **数据持久化 (`services/StorageService.ets`)**:
   - 确保最高分与关卡进度能正确保存到 `Preferences`。
3. **UI 美化**:
   - 应用深色背景与荧光配色。
   - 优化 Canvas 绘制效果。

## ✅ 阶段四：最终验证
1. **全量编译**: 执行 Release 模式编译。
2. **完整性检查**: 验证从启动到通关的完整流程。

---
**执行策略**:
我将按上述阶段逐步执行，每完成一个关键功能点即调用编译工具进行验证。如遇编译报错，我将自动分析错误日志并进行修复，直至编译通过。