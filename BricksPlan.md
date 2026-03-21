# Brick 游戏开发方案 - HarmonyOS 版 (千字文主题)

# 优化版开发计划（V2）

## 当前版本执行摘要（2026-03）

### 1）已完成功能总结（基于现有代码与页面）

- 主流程：已实现主页、游戏页、设置页、排行榜页、关于页的完整导航闭环。
- 游戏核心：已实现小球/挡板/砖块/道具模型，关卡重置、开局、暂停、继续、结算与下一关推进。
- 文化关卡：已接入《千字文》文本读取与关卡映射，支持“句子展示 + 当前字高亮”。
- 物理与手感：已实现球-墙、球-挡板、球-砖块碰撞，含挡板角度反弹与基础连击加分。
- 道具系统：已实现道具池、随机掉落、拾取触发，包含加命、加宽挡板、变速、分裂球等效果。
- 多球机制：已实现分裂球与额外球管理，含掉落清理与主球替换逻辑。
- 音频系统：已实现 BGM 与音效播放，页面切换时的启停管理。
- 存档能力：已接入关卡进度、当前分数、最高分持久化。
- UI体验：已实现玻璃态 HUD、生命值心形显示、暂停浮层、开始引导文案等关键交互。

### 2）Code 工作流（规划 → 实现 → 验证 → 测试）

#### 阶段A：规划（Plan）

- 目标：在“可玩”基础上提升“可维护、可验证、可发布”能力。
- 原则：小步提交、每步可验证、优先修复稳定性与数据一致性。
- 迭代拆分：
  - P1 稳定性：碰撞边界、状态切换、多球极端情况。
  - P2 一致性：页面状态、存档写入时机、音频状态同步。
  - P3 质量保障：测试用例补齐、关键路径回归、发布检查。

#### 阶段B：实现（Implement）

- I1：梳理并统一 GameViewModel 状态机（Idle/Running/Paused/LevelUp/GameOver）。
- I2：收敛道具效果的叠加规则与失效规则，避免状态污染。
- I3：完善关卡结束与重开分支，保证分数/关卡/生命值写入一致。
- I4：把“排行榜 Mock 数据”替换为真实本地统计入口（可先本地聚合，再扩展云端）。
- I5：清理历史方案残留文案，确保文档、实现、资源命名一致。

#### 阶段C：验证（Verify）

- V1：功能回归验证
  - 开始游戏、暂停/继续、重开、通关下一关、失败重置。
  - 道具触发后数值变化与恢复是否符合预期。
- V2：数据验证
  - 关卡进度、当前分数、最高分在切后台/重进后是否一致。
- V3：表现验证
  - HUD 信息与实际状态一致（分数、连击、关卡、生命）。
  - 音频在页面切换与暂停状态下无异常叠播。

#### 阶段D：测试（Test）

- T1 单元测试（逻辑层优先）
  - 碰撞检测、关卡生成、道具效果映射、分数计算。
- T2 集成测试
  - 页面到 ViewModel 的状态同步链路。
  - 存档读写链路（启动/退出/重开/通关）。
- T3 手工回归清单
  - 高速球碰撞、分裂球上限、生命归零、连续通关、暂停恢复。

### 3）近期执行清单（建议）

- 本周：完成 I1 + I2，并执行 V1 + T1。
- 下周：完成 I3 + I4，并执行 V2 + T2。
- 发布前：执行 V3 + T3，全量回归后打包验收。

### 4）I1 第一版回归清单（本轮执行记录）

- ✅ 状态定义统一：已引入 `GameState`（Idle/Running/Paused/LevelUp/GameOver）。
- ✅ 状态切换收口：`transitionTo/startLoop/stopLoop/stopGame` 已落地。
- ✅ 页面侧适配：页面销毁时改为 `stopGame()`，去除对旧布尔字段的直接写入。
- ✅ 循环门禁校验：游戏主循环与回退循环继续使用运行/暂停门禁。
- ✅ 代码诊断：ArkTS 诊断无新增错误。
- ⚠️ 本机构建链路：当前终端环境缺少 `hvigor/ohpm` 命令，未能在此会话内执行完整命令行打包回归（IDE 内构建已通过）。

### 5）P1 卡顿修复记录（本轮执行）

- ✅ 修复小球不动：统一显示帧循环时间基准，DisplaySync 首帧改为同源初始化，避免 deltaTime 异常。
- ✅ 降低渲染负载：砖块绘制由渐变+阴影+圆角路径改为轻量矩形绘制。
- ✅ 当前状态：音频正常前提下，优先恢复可操作性与连续帧稳定。

## 目标与范围

- 打造一款 HarmonyOS 平台的轻量级打砖块游戏，围绕《千字文》主题形成 1000 关的文化玩法。
- 覆盖手机与平板，聚焦流畅手感、清晰反馈、可持续关卡扩展。
- 版本目标：首发版本完成核心玩法、关卡推进、结算与基础设置。

## 核心玩法与功能

- 玩法：滑动挡板反弹小球，击碎砖块得分，失误扣生命。
- 关卡：每关对应《千字文》1 个汉字，共 1100 关；关卡顶部展示当前所属 8 字句并高亮当前字，示例见《GamePage.png》。
- 道具：正负向道具随机掉落，效果包含挡板长度、球速、额外生命等。
- 计分：实时分数、最高分与关卡进度存档。
- 游戏流程：开始 → 游戏中 → 暂停/继续 → 结算 → 重开/下一关。

## UI/UX 方向

- 视觉：深色背景 + 高对比荧光砖块，融入书卷与水墨意境。
- 信息栏：左侧显示《千字文》句子，右侧显示分数与心形生命值。
- 操作：拖动控制挡板，触控响应平滑，避免手势冲突区。
- 结算：展示本局分数与历史最高分对比，提供重玩与下一关入口。

## 技术方案

- 语言与框架：ArkTS + ArkUI（声明式 UI）。
- 渲染：Canvas 2D 为主，保留 XComponent + Canvas 作为性能升级路径。
- 音频：AudioRenderer/AVPlayer 负责 BGM 与音效。
- 数据：Preferences 保存最高分、关卡进度、设置项。

## 模块与目录

```
entry/src/main/ets/
  common/
    constants/Constants.ets
    utils/MathUtils.ets, CollisionUtils.ets
    data/ThousandCharDataManager.ets
  model/Ball.ets, Paddle.ets, Brick.ets, GameLevel.ets, Prop.ets
  viewmodel/GameViewModel.ets
  pages/Index.ets, GamePage.ets, SettingsPage.ets, AboutPage.ets, RankPage.ets
  services/AudioService.ets, StorageService.ets
  components/GameBoardCanvas.ets
```

## 关键逻辑要点

- 游戏循环：requestAnimationFrame 驱动，deltaTime 控制更新步长。
- 碰撞：圆与矩形碰撞检测，依据碰撞点修正反弹方向。
- 关卡生成：按索引提取 1 字，将汉字投影到砖块矩阵中，形成灰色不可摧毁砖块；未投影区域生成绿色可摧毁砖块（命中 1 次消失）。
- 闭环处理：若投影形成闭环，随机选择 2 个灰色砖块改为绿色，保证至少存在可击碎通路。
- 道具：掉落、碰撞、触发、时效与叠加规则明确化。

## 关卡生成规则（投影版）

- 输入：当前关卡 1 字与固定尺寸砖块矩阵。
- 投影：将汉字字形映射到矩阵坐标，映射格设为灰色不可摧毁砖块。
- 填充：未被投影覆盖的格子统一生成绿色可摧毁砖块。
- 闭环判定：以矩阵边界为起点做连通性检查，若存在被灰色闭环包围的区域，则判定为闭环。
- 破环策略：从闭环灰色砖块中随机挑选 2 个替换为绿色，确保绿色砖块可被击碎与通路贯通。

## 术语与示例

- 术语统一：千字文、关卡、砖块、挡板、小球、道具、分数、生命值。
- 示例代码（简化 GameLoop）：

```ts
private gameLoop(): void {
  if (!this.isRunning) return
  const now = performance.now()
  const deltaTime = (now - this.lastFrameTime) / 1000
  this.lastFrameTime = now
  this.context.clearRect(0, 0, this.gameWidth, this.gameHeight)
  this.updatePhysics(deltaTime)
  this.updateProps(deltaTime)
  this.drawEntities()
  this.animationFrameId = requestAnimationFrame(() => this.gameLoop())
}
```

## 里程碑与交付

- M1（核心可玩）：基础球、挡板、砖块、计分、生命、结算。
- M2（关卡与文化）：千字文关卡生成、句子展示、进度保存。
- M3（道具与手感）：道具系统、碰撞优化、音效与动画细节。
- M4（品质发布）：性能优化、兼容性与稳定性、上架准备。

## 质量保障与验收指标

- 流畅度：稳定 60 FPS（中端设备）。
- 操作：触控响应 < 50ms，挡板滑动无抖动。
- 稳定性：无明显崩溃，连续运行 10 分钟无内存异常。
- 完整性：关卡推进、保存与恢复无丢失。

## 主要风险与对策

- 关卡量大导致加载慢：按关卡索引懒加载，只保留当前关卡数据。
- 触控误判：设定安全区与移动阈值，限制极限速度变化。
- 碰撞不稳定：采用标准圆矩形检测并加入速度修正策略。

## 现有进展

- 已完成基础模型、常量、GameViewModel 与 GamePage 入口跳转。
- 已接入千字文数据管理与存档服务。

```typescript
//绘制挡板
this.paddle.draw(this.context);
//绘制小球
this.ball.draw(this.context);
//绘制砖块
thisbrick.forEach(brick => {
if (brick.isAlive) {
brick.draw(this.context);
}
});
//绘制道具
this props.forEach(prop => {
prop.draw(this.context);
});
//绘制顶部信息栏
this.drawTopInfoBar();
}
private drawTopInfoBar() {
this.context.setStyle = "#FFFFFF";
this.context.Font = '24px sans-serif';
this.context.textAlign = 'left';
this.context fillText(this.current千字文Sentence, 20, 40); //关卡千字文句子
this.context.textAlign = 'right';
this.context fillText(分数:$this.score), this.gameWidth - 150, 40); //分数
//绘制生命值图标
for (let i = 0; i < this.lives; i++) {
this.context fillText('♥', this.gameWidth - 50 + i * 25, 40); //假设心形图标
}
}
movePaddle(offsetX: number) {
if (this.isRunning) {
}
```

```javascript
this.paddle.move(offsetX, this.gameWidth); } // 游戏结束处理 private gameplay.isWin: boolean) { this.pauseGame(); this.audioService.stopBGM(); if (isWin) { this.audioService.playWinSound(); // 存储最高分和当前关卡进度 StorageService.saveHighestScore(this.score); this.currentLevelIndex++; StorageService.saveCurrentLevel(this.currentLevelIndex); // 跳转到胜利结算页面或下一关 } else { this.audioService.playGameOverSound(); // 存储最高分 StorageService.saveHighestScore(this.score); // 跳转到失败结算页面 } // 可以触发一个事件或回调，通知 GamePage 显示结算 UI } restartGame() { this.pauseGame(); this.score = 0; this.lives = Constants.INitial_LIVES; this.currentLevelIndex = StorageService.loadCurrentLevel() || 0; // 从上次 关卡继续 this.resetLevel(); this.startGame(); }
```

# 3.2 碰撞检测 (Collision Detection)

采用 AABB (Axis-Aligned Bounding Box) 算法进行矩形与矩形（砖块与挡板）、圆形与矩形（小球与砖块/挡板）的碰撞检测。需要进一步完善碰撞后的物理反弹逻辑，特别是小球与挡板的碰撞角度。

codeTypeScript

// common/utils/CollisionUtils.ets (或直接整合到 Ball, Paddle, Brick 类的isCollidingWithRect 方法中)

// Ball.ets (示例，将碰撞检测与处理封装到 Ball 类)

export class Ball {

// ... 其他属性和方法

isCollidingWithRect(rect: { x: number, y: number, width: number, height:number }): boolean {

let closestX $=$ Math.max(rect.x, Math.min(this.x, rect.x $^ +$ rect.width));

let closestY $=$ Math.max(rect.y, Math.min(this.y, rect.y $^ +$ rect.height));

let distanceX $=$ this.x - closestX;

let distanceY $=$ this.y - closestY;

return (distanceX * distanceX $^ +$ distanceY * distanceY) $<$ (this.radius *this.radius);}

handlePaddleCollision(paddle: Paddle) {

// 简单的垂直反弹

this.vy $\star = - 1$ ;

// 根据碰撞点在挡板上的位置调整水平速度

// 例如：挡板中心碰撞，水平速度不变；挡板边缘碰撞，水平速度加大

const hitPoint $=$ this.x - (paddle.x + paddle.width / 2); // 碰撞点相对于挡板中心

```javascript
const normalizedHitPoint = hitPoint / (paddle.width / 2); // 归一化到 -1 到 1
this.vx = Constants.BALL_SPEED * normalizedHitPoint *
Constants.PADDLE_BOUNCE_FACTOR;
```

```javascript
this.y = paddle.y - this radians; //防止小球陷入挡板
```

```typescript
handleBrickCollision(brick: Brick) {
```

// 复杂的碰撞检测与反弹，需要判断是从哪个面碰撞

// 这里简化为：总是垂直反弹

this.vy $\star = - 1 ; / /$ 假设主要从上下方向碰撞

// 可以添加更精确的逻辑，判断是从左、右、上、下哪个方向碰撞

// 例如：

```javascript
// let overlapX = Math.min(this.x + this radians - brick.x, brick.x + brick.width - (this.x - this radians)); // let overlapY = Math.min(this.y + this radians - brick.y, brick.y + brick.height - (this.y - this radians)); // if (overlapX < overlapY) { this.vx *= -1; } else { this.vy *= -1; } }
```

# 3.3 挡板控制

利用 ArkUI 的手势事件 (PanGesture) 控制挡板移动。

codeTypeScript

// pages/GamePage.ets (部分代码)

```javascript
import{GameViewModel}from'../viewmodel/GameViewModel';   
import{Constants}from'../common/constants/Constants';
```

@Entry
@Component
struct GamePage { @State private context: CanvasRenderingContext2D  $=$  new
CanvasRenderingContext2D(); @State private gameplay: GameViewModel  $=$  new
GameViewModel();

```txt
@State private isPaused: boolean = false; // 用于显示暂停/继续按钮
aboutToAppear()
{
// 初始化 GameViewModel, 并传递 Canvas context
// 这里的 context 实例应该是在 Canvas 第一次 onReady 时获取的
}
onPageShow()
{
// 页面显示时开始游戏, 确保在 Canvas onReady 后调用
// 为了简化, 这里假设 Canvas onReady 触发后会调用
gameViewModel.startGame()
}
build()
{
Column()
{
// 顶部信息栏 (千字文句子、分数、生命值)
Flex({justifyContent: FlexAlign.SpaceBetween, alignItems:
FlexAlign CENTER }) {
Text(this.gameViewModel.current 千字文 Sentence)
-fontSize(20)
-fontColor(Color.White)
-fontWeight(FontWeight.Bold)
 margargin(\{left: Constants.PAGEardyING\})
Row({space: Constants.PAGEardyING}) {
Text('分数: ${this.gameViewModel.score}])
-fontSize(20)
-fontColor(Color.White)
Text('生命: ${'♥'.repeat(this.gameViewModel.lives})') // 使用心形图标表
示生命
-fontSize(20)
-fontColor(Color.White)
Button('暂停')
```

```javascript
.onClick() => { this.isPaused = !this.isPaused; if (this.isPaused) { this.gameModel.pauseGame(); } else { this.gameModel.resumeGame(); } } .backgroundColor(Color-gray) .fontColor(Color.White) .borderRadius(8) .padding({left:10,right:10}) } .margin({right:Constants.PAGE[PADDING]}) } .width('100%') .height(60) .backgroundColor(#0b1220)//与背景色保持一致 //游戏画布区域   
Canvas(this.context) .width('100%') .height('calc(100% - 60vp - 100vp)')//减去顶部信息栏和底部按钮区域高度 .backgroundColor(#0b1220') .onReady(async(ctx:CanvasRenderingContext2D) =>{ this.context = ctx; //确保在Canvas渲染上下文可用后初始化游戏 await this.gameViewModel.initGame(this.context, this.context.width, this.context.height); this.gameViewModel.startGame(); } .gesture( PanGesture() .onActionUpdate(event:GestureEvent) => { this.gameViewModel.movePaddle(event-offsetX); } )
```

// 底部操作区 (继续/重新开始按钮)

```javascript
Flex({ justifyContent: FlexAlign.SpaceAround, alignItems: FlexAlign CENTER }) { Button('继续') .enabled(this.isPaused) // 暂停时才可点击继续 .onClick() => { this.isPaused = false; this.gameViewModel.resumeGame(); } .width(120) .height(40) .backgroundColor(this.isPaused ? "#7cff3a" : Color.Gray) // 颜色区别 .fontColor(Color.Black) .borderRadius(8) Button('重新开始') .onClick() => { this.isPaused = false; // 重新开始时也取消暂停状态 this.gameViewModel_restartGame(); } .width(120) .height(40) .backgroundColor(Color Orange) .fontColor(Color White) .borderRadius(8) } .width('100%) .height(100) // 预留底部按钮区域高度 .backgroundColor(#0b1220') } .width('100%) .height('100%) .backgroundImage($r('app.media.game_background')) // 根据 GamePage.png 设定背景图 .backgroundImageSize(ImageSize.Cover) }
```

# 4. 资源管理 (Resource Management)

# 4.1 图像资源

存放位置：entry/src/main/resources/base/media/

o game_background.png (游戏背景图，参考 GamePage.png)

o brick_red.png / brick_green.png 等 (不同硬度砖块的纹理)

o ball.png (小球图片)

o paddle.png (挡板图片)

o heart.png (生命值图标)

o prop_paddle_long.png, prop_multi_ball.png 等 (道具图标)

使用方式：

o 静态 UI：直接使用 $r('app.media.game_background')。

o Canvas 绘制：使用ImageBitmap 对象预加载图片资源，并

在 GameViewModel 中管理。

codeTypeScript

// ResourceManager.ets (新增的服务类，用于加载图像和音频)

import image from '@ohos.multimedia.image';

import media from '@ohos.multimedia.media';

import { GlobalContext } from './GlobalContext'; // 假设有一个全局上下文

export class ResourceManager {private static instance: ResourceManager;private imageCache: Map<string, ImageBitmap> $=$ new Map();private audioCache: Map<string, media.AVPlayer> $=$ new Map();

private constructor() {}

public static getInstance(): ResourceManager {if (!ResourceManager.instance) {ResourceManager.instance $=$ new ResourceManager();

```typescript
} return ResourceManager.instance; } async loadImageBitmap(resourceId: Resource): Promise<ImageBitmap> { const key =/resourceId.id.toString(); if (this(imageCache.has(key)) { return this(imageCache.get(key); } const context = GlobalContext.getContext().OBJECT("entryAbility_context") as common.Context; if (!context) { console(error("Context is null, cannot load image.", return null; } const path = await context.ResourceManager.get<ctrl61>ResourcePath/resourceId); if (!path) { console.error('Failed to get resource path for ${resourceId.id}')}; return null; } try { const fd = await context.ResourceManager.getRawFd-resourceId); const imageSource = image.createImageSource(fd.fd, { format:'image/png' }); // 假设是 PNG constCEEMap = await imageSource.createPixelMap(); const imageBitmap = await createImageBitmap(sensorMap); this.imageCache.set(key, imageBitmap); fd.close(); // 关闭文件描述符 return imageBitmap; } catch (e) { console.error('Failed to load image resource ${resourceId.id}: ${e}')}; return null; } } // ... 类似的音频加载方法 }
```

// 在 GameViewModel 中使用

```javascript
// this ballImage = await ResourceManager.getInstance().loadImageBitmap($r('app.media.ball')); // this.paddleImage = await ResourceManager.getInstance().loadImageBitmap($r('app.media.paddle'));
```

# 4.2 音效资源

存放位置：entry/src/main/resources/rawfile/ (例如：hit_brick.mp3, hit_paddle.mp3, lose_life.mp3, game_over.mp3, win_level.mp3, prop_collect.mp3, bgm.mp3)

管理类：AudioService

实现建议：使用avPlayer 实例池管理短音效（如撞击声），避免频繁创建销毁带来的性能开销。背景音乐使用一个独立的avPlayer 实例并循环播放。

```javascript
codeTypeScript
// services/AudioService.ets
import media from '@ohos.multimedia.media';
import { GlobalContext } from '..common/utilities/GlobalContext'; // 假设有全局 context
```

```typescript
export class AudioService {
    private bgmPlayer: media.AVPlayer = null;
    private soundEffectPlayers: media.AVPlayer[] = []; 
    private readonly MAX Sounds_EFFECTS = 5; // 音效播放器池大小
    constructor() {
        this.initSoundEffectPlayers();
    }
    private async initSoundEffectPlayers() {
        for (let i = 0; i < this.MAX Sounds_EFFECTS; i++) {
            let player = await media.createAVPlayer();
            player.on('stateChange', (state, reason) => {
                if (state == 'idle') {
                    // 播放完成后回到空闲状态，可以被复用
                }
            }
            console.log('StateChange', state, reason);
        }
    }
}
```

```typescript
}; this.soundEffectPlayers.push(player); } private async getIdlePlayer(): Promise<media.AVPlayer> { for (const player of this.soundEffectPlayers) { if (player.state == 'idle' || player.state == 'stopped') { return player; } //如果没有空闲的，可以返回 null 或者创建一个新的(不推荐，超出池大小) return null; } async playSound(soundFileName: string, volume: number = 1.0) { const player = await this.getIdlePlayer(); if (player) { const context = GlobalContext.getContext().getObject("entryAbility_context") as common.Context; if (!context) return console.error("Context is null, cannot play sound.", const fd = await context.ResourceManager.getRawFd('resources/rawfile/$ {soundFileName}); if (!fd) return console.error('Failed to get rawfile fd for $ {soundFileName}'); try { await player.setSourceFile(fd.fd); await player.prepare(); player.volume = volume; await player.play(); fd.close(); } catch (e) { console.error('Failed to play sound ${soundFileName}: ${e}')}; fd.close(); } else { console.warn('No idle sound effect player available.'] } async playBGM() {
```

```javascript
if (this.bgmPlayer && this.bgmPlayer.state == 'playing') return;  
if (!this.bgmPlayer) {  
    this.bgmPlayer = await media.createAVPlayer();  
    this.bgmPlayer_loop = true; // 循环播放  
    this.bgmPlayer.on('stateChange', (state, reason) => {  
        if (state == 'error') {  
            console.error('BGM player error: ', reason);  
        }  
    });  
}  
const context = GlobalContext.getContext().getObject("entryAbility_context") as common.Context;  
if (!context) return console(error("Context is null, cannot play BGM."));  
const fd = await  
context.ResourceManager.getRawFd('resources/rawfile/bgm.mp3'); // 假设背景音乐文件名为 bgm.mp3  
if (!fd) return console.error('Failed to get rawfile fd for bgm.mp3');  
try {  
    await this.bgmPlayer.setSourceFile(fd.fd);  
    await this.bgmPlayer.prepare();  
    this.bgmPlayer.volume = 0.5; // 背景音乐音量稍低  
    await this.bgmPlayer.play();  
    fd.close();  
} catch (e) {  
    console.error('Failed to play BGM: ${e}')};  
fd.close();  
}  
}  
stopBGM() {  
if (this.bgmPlayer && this.bgmPlayer.state == 'playing') {  
    this.bgmPlayer.pause();  
    this.bgmPlayer.seek(0);  
}
```

```javascript
} playBrickHitSound() { this.playSound('hit_brick.mp3', 0.8); } playPaddleHitSound() { this.playSound('hit_paddle.mp3', 0.8); } playWallHitSound() { this.playSound('hit_WALL.mp3', 0.7); } // 新增 playLoseLifeSound() { this.playSound('lose_life.mp3', 1.0); } // 新增 playGameOverSound() { this.playSound('game_over.mp3', 1.0); } // 新增 playWinSound() { this.playSound('win_level.mp3', 1.0); } // 新增 playPropCollectSound() { this.playSound('prop_collect.mp3', 1.0); } // 新增 // ... 其他音效 }
```

# 4.3 千字文文本资源

存放位置：entry/src/main/resources/rawfile/千字文.txt

管理类：common/data/千字文 DataManager.ets

实现建议：

o 读取 千字文.txt 文件内容。

o 将 1000 个字切分为 125 组，每组 8 个字，作为句子展示单位。

o 提供方法根据关卡索引获取对应的 1 个字与其所属 8 字句，并生成砖块数据。

```typescript
codeTypeScript
// common/data/千字文 DataManager.ets
import { Brick} from ".../model/Brick";
import { Constants} from ".constants/Constants";
import { GlobalContext} from ".utils/GlobalContext"; // 假设有全局 context
export class 千字文 DataManager {
    private static instance: 千字文 DataManager;
```

【已归档-不可直接执行】private千字文FullText:string  $\equiv$  "; private千字文Sentences:string[]  $\equiv$  []; //每8个字一个元素 public static getInstance():千字文 DataManager{ if(!千字文DataManager.instance){ 千字文 DataManager.instance  $\equiv$  new千字文 DataManager(); } return千字文DataManager.instance; } async load千字文(){ if(this.千字文FullText)return;//避免重复加载 constcontext  $=$  GlobalContext.getContext().OBJECT("entryAbility_context")as common.Context; if(!context){ console(error("Contextis null, cannot load千字文."); return; } try{ const rawfile  $\equiv$  await context.ResourceManager.getRawFileContent('resources/rawfile/千字文.txt'); const textDecoder  $\equiv$  new TextDecoder('utf-8'); this.千字文FullText  $\equiv$  textDecoderdecode(new AtomicInteger(fullBuffer)); this.千字文FullText  $\equiv$  this.千字文FullText.replace(/s/g, "); //移除所有空白 字符

```javascript
// 将千字文分割成每 8 个字的句子（用于顶部信息栏展示）
for (let i = 0; i < this.千字文 FullText.length; i += 8) {
    this.千字文 Sentences.push(this.千字文 FullText.substring(i, i + 8));
}
console.log('Loaded 千字文, total sentences: ${this.千字文 Sentences.length}');
```

```javascript
// 获取关卡对应的字与所属句子
const sentence = this.千字文 Sentences[Math.floor(levelIndex / (Constants.BRICK_ROWS * Constants.BRICKCOLS / Constants.CHARS_PER_LEVEL))]; // 计算当前关卡所属的 8 字句
```

```txt
return{ sentence: sentence || `第${levelIndex + 1}关`, //如果计算出的句子为空，显示关卡号
```

```txt
bricks: currentChars.split("\\");   
}
```

# 5. 测试与优化 (Testing & Optimization)

# 5.1 性能优化

减少对象创建：在游戏循环中避免new 对象，复用小球、粒子对象（对象池模式）。道具的生成和销毁也应考虑对象池。

脏矩形渲染：仅重绘画面变化区域（如小球移动轨迹、砖块破坏区域、道具掉落区域），而非全屏重绘（适用于复杂背景）。ArkUI Canvas 目前没有直接的脏矩形API，但可以通过在clearRect 之前保存和恢复画布状态，以及只 draw 变化区域来模拟。

离屏渲染：对于静态背景或复杂的砖块布局（如背景卷轴），可预先绘制在离屏 Canvas 上，主循环中直接drawImage。砖块上的《千字文》文字可以预渲染到砖块纹理中。

图像加载优化：使用 ImageBitmap 异步加载图像，避免阻塞 UI 线程。

# 5.2 兼容性测试

多设备适配：

o 使用百分比或相对布局，确保在折叠屏、平板和手机上显示正常。

o 监听屏幕尺寸变化 (onAreaChange)，动态调整游戏区域比例和实体位置。

# 不同分辨率：

o 确保物理计算基于逻辑坐标，而非物理像素，保证不同屏幕密度下的游戏速度一致。

o Canvas 绘制时，使用 vp 单位进行布局，内部绘制时根据 context.width 和 context.height 调整。

字体适配：确保《千字文》文字在不同设备和字体设置下都能清晰显示。

# 5.3 测试清单

# 1. 功能测试：

o 所有 1000 个关卡是否能正常加载和通关。

o 计分系统是否准确，最高分记录是否正确。

o 暂停/恢复功能是否生效，游戏状态是否正确保存。

o 生命值系统是否正常扣除和游戏结束。

o 道具掉落、拾取和效果是否全部正常。

o 小球与挡板、砖块、边界的碰撞反弹是否符合预期。

# 2. 边界测试：

o 小球高速运动下是否穿墙（隧道效应），需要优化碰撞检测逻辑。

o 挡板是否滑出屏幕边界。

o 道具掉落后是否超出屏幕范围并被清理。

o 最后一颗砖块被击碎后，是否正确触发关卡胜利。

# 3. 中断测试：

o 来电、切后台、分屏模式下的游戏状态保存与恢复。

o 应用被系统杀死后，是否能从上次保存的关卡继续。

# 4. 性能测试：

o 在不同设备上的帧率表现是否流畅。

o 内存占用是否合理，是否存在内存泄漏。

o 游戏运行时 CPU 占用情况。

# 5. UI/UX 测试：

o UI 布局在不同屏幕尺寸下是否正常。

o 字体大小、颜色、对比度是否易于阅读。

o 触控操作是否灵敏准确。

o 音效和背景音乐的播放是否正常，音量是否适中。

# 6. 发布准备

1. 图标与启动图：设计符合 HarmonyOS 规范的圆角图标p.media.icon) 和启动页。
2. 权限声明：检查module.json5，确保未申请多余权限（本游戏通常无需特殊权限，除非涉及振动 ohos.permission.VIBRATE）。
3. 签名与打包：使用 DevEco Studio 生成 .hap 包，并进行真机签名验证。
4. 隐私政策：根据 HarmonyOS 平台要求，编写并声明游戏的隐私政策。
5. 适龄分级：根据游戏内容进行适龄分级。

注：本方案基于 HarmonyOS API 20 设计，建议使用 DevEco Studio ${ \bf 6 . 0 + }$ 版本进行开发。

现在，我们有了更详细和完善的开发方案。关于道具的规则，请提供“道具.txt”的内容，我会将其整合到 Constants.ets 和 GameViewModel.ets 的 applyPropEffect方法中。

你还有其他需要咨询的问题吗？

201.7s

Model

好的，这是完整的Bricks.md 文件内容，包含了我们讨论的所有重构和新增细节。

--- START OF FILE Brick.md ---

Brick 游戏开发方案 - HarmonyOS 版 (千字文主题)

## 归档标记（历史草稿区）

- 以下章节为早期方案草稿与伪代码归档，保留用于回溯设计思路，不作为当前实现基线。
- 维护规则：涉及实现判断时，以 `entry/src/main/ets` 下当前代码与本文件“2026-03 执行追加记录”为准。

# 1. 项目概述 (Project Overview)

# 1.1 游戏简介

“Brick”是一款基于 HarmonyOS 平台的休闲解压类“打砖块”游戏。玩家通过滑动挡板反弹小球，击碎屏幕上方的砖块得分。游戏创造性地引入了中国传统文化元素——《千字文》，将《千字文》的每个字作为游戏中的砖块，每 1 个字组成一个关卡，共计 1000 个关卡。游戏设计追求极简视觉风格与流畅的操作体验，旨在利用碎片化时间为用户提供轻松愉悦的娱乐体验，同时融入文化学习的趣味。

# 1.2 项目配置信息

Bundle Name: com.huawei.bricks

Version: 1.0.0 (Code: 1000000)

Target SDK Version: 6.0.2(22)

Compatible SDK Version: 6.0.2(22)

Device Types: Phone, Tablet

# 1.3 目标用户

全年龄段用户，尤其是对传统文化有兴趣的玩家。

寻求短时间休闲放松的手机用户。

HarmonyOS 生态体验者。

# 1.4 核心玩法与功能

核心玩法：控制挡板左右移动，防止小球掉落，利用物理反弹击碎砖块。每个砖块对应一个《千字文》的字。

# 关卡系统：

o 共有 1000 个关卡，每个关卡对应《千字文》的 1 个字。

o 砖块排列和硬度随关卡变化。

o 关卡顶部显示当前字所属的《千字文》句子（8 字），并高亮当前字。

道具系统：随机掉落增益/减益道具（规则详见“道具.txt”）。

计分系统：实时分数显示与最高分记录。

生命值系统：初始生命值3点，小球掉落一次扣除1点生命，生命耗尽游戏结束。

暂停/继续：随时中断与恢复游戏进度。

背景主题：游戏背景将根据《千字文》的进度动态变化，或在固定区域显示《千字文》书卷元素。

# 1.5 界面设计 (UI/UX)

主界面：包含“开始游戏”、“排行榜”、“游戏设置”、“关于游戏”、“重置游戏”按钮。背景采用动态渐变色或《千字文》相关水墨风。

# 游戏界面：

o 整体布局：参照 GamePage.png。

# o 顶部状态栏：

 左侧：显示当前关卡进度的《千字文》句子（8 字），并高亮当前字，例如“天地玄黄，宇宙洪荒”。

 右侧：分数、生命值（以“心”形图标表示），以及暂停按钮。

# o 中部游戏主区域：

 上方：砖块矩阵，每个砖块内显示一个《千字文》的字。

 中间：小球、挡板。

背景：可动态展示《千字文》的卷轴或相关意境图。

# o 底部操作区：

 预留安全区，避免手势冲突。

 底部居中显示“继续”和“重新开始”按钮，按钮风格应与整体UI协调。

结算界面：通关/失败提示，显示本局得分与历史最高分对比，提供“重玩”和“下一关”入口。

# 2. 架构设计 (Architecture Design)

# 2.1 技术选型

开发语言：ArkTS (TypeScript based)

开发框架：ArkUI (声明式 UI 开发框架)

渲染引擎：

o Canvas 组件：适用于轻量级2D 游戏渲染，性能足以支撑打砖块游戏。

o XComponent $^ +$ Canvas：如果后续有更复杂的图形需求或性能

瓶颈，可考虑。目前以 Canvas 优先。

音频引擎：AVPlayer / AudioRenderer 用于背景音乐和音效播放。

数据存储：Preferences (轻量级偏好存储) 用于保存最高分、当前关卡进度和设置。

# 2.2 模块划分

codeMermaid

graph TD

A[Entry Ability] --> B[UI Layer]

A --> C[Game Logic Layer]

A --> D[Data Layer]

B --> B1[MainMenu Page]

B --> B2[Game Page]

B --> B3[Result Page]

B --> B4[Settings Page]

B --> B5[About Page]

C --> C1[GameLoop (Timer/RequestAnimationFrame)]

C --> C2[Physics Engine (Collision Detection & Response)]

C --> C3[Entity Manager (Ball, Paddle, Brick, Prop)]

C --> C4[GameState Manager (Level, Score, Lives)]

C --> C5[PropManager (Generate & Apply Props)]

D --> D1[ResourceManager (Audio, Image, 千字文 Text)]

D --> D2[ScoreAndProgressStorage (Preferences)]

D --> D3[千字文 DataManager (Parse and provide 千字文 data)]

# 2.3 现有目录结构 (Current Directory Structure)

codeText

D:\dev\project\harmony\Bricks

├── AppScope/

# 应用范围配置

│ ├── resources/

# 应用级资源

![](images/45b64ae439c77eb841de183acc11a2c4b664485a673cb6a12dfe9aea434b25dc.jpg)

# 2.4 规划目录结构 (Planned Directory Structure)

```txt
codeText  
entry/src/main/ets/  
| common/  
| --- constants/ # Constants.ets (游戏常量、道具类型等)  
| --- utils/ # MathUtils.ets, CollisionUtils.ets, GlobalContext.ets  
| --- data/ #千字文 DataManager.ets (处理千字文文本数据)  
| --- model/ # Ball.ets, Paddle.ets, Brick.ets, GameLevel.ets, Prop.ets  
| --- pages/ # Index.ets, GamePage.ets, SettingsPage.ets, AboutPage.ets, RankPage.ets
```

├── viewmodel/ # GameViewModel.ets (管理页面状态和游戏逻辑交互)

├── services/ # AudioService.ets, StorageService.ets (负责数据存储和读取), ResourceManager.ets

└── components/ # GameBoardCanvas.ets (游戏画布组件)

# 2.5 实施进度与文件

已新增：common/constants/Constants.ets, common/utils/MathUtils.ets

已新增：model/Ball.ets, model/Paddle.ets, model/Brick.ets, model/GameLevel.ets, model/Prop.ets

已新增：viewmodel/GameViewModel.ets

已新增页面：pages/GamePage.ets，已在 main_pages.json 注册

已更新入口页：Index.ets，新增“开始游戏”按钮跳转到 pages/GamePage

新增：common/data/千字文 DataManager.ets (用于解析 千字文.txt)

新增：services/StorageService.ets (用于保存当前关卡进度和最高分)

新增：services/ResourceManager.ets (用于统一加载图片和音效资源)

新增：common/utils/GlobalContext.ets (用于获取全局应用上下文)

# 2.6 UI 设计要点（ui-ux-pro-max）

整体风格：参照 GamePage.png，深色背景 #0b1220 与高对比荧光砖块 #7cff3a。

顶部信息栏：使用中号与粗体字强调关卡信息（千字文句子）与分数、生命值。生命值使用心形图标表示。

砖块：栅格化砖块定位，每个砖块内部显示一个《千字文》的字。文字颜色与砖块颜色形成鲜明对比。

挡板：圆角挡板，保证触控区域清晰。

操作手势：拖动手势控制挡板，过渡时长150–300ms，避免布局抖动。

背景：游戏背景应融入《千字文》元素，如漂浮的书卷、古朴的纹理等，可动态或静态展示。

按钮：底部“继续”和“重新开始”按钮样式统一，易于点击，且与游戏整体风格保持一致。

# 3. 核心逻辑实现 (Core Logic Implementation)

# 3.1 游戏主循环 (Game Loop)

使用 Canvas 的重绘机制配合 requestAnimationFrame 实现游戏帧更新，确保流畅性。

```typescript
codeTypeScript
// viewmodel/GameModel.ets
import { Ball } from '../modelBALL';
import { Paddle } from '../model/Paddle';
import { Brick } from '../model/Brick';
import { Prop } from '../model/Prop';
import { 千字文 DataManager } from '../common/data/千字文 DataManager';
import { Constants } from '../common/constants/Constants';
import { StorageService } from '../services/StorageService';
import { AudioService } from '../services/AudioService';
import { ResourceManager } from '../services/ResourceManager';
```

export class GameViewModel extends ViewportContext { // 假设继承自一个能

# 获取视口尺寸的基类

```typescript
private context: CanvasRenderingContext2D;  
private gameWidth: number = 0;  
private gameHeight: number = 0;  
private lastFrameTime: number = 0;  
private isRunning: boolean = false;  
private ball: Ball;  
private paddle: Paddle;  
private bricks: Brick[] = [];  
private props: Prop[] = []; // 掉落中的道具  
private currentLevelIndex: number = 0;  
private score: number = 0;  
private lives: number = Constants.INitial_LIVES;  
private current千字文Sentence: string = "";  
private animationFrameId: number = -1;  
private audioService: Service = new Service();
```

```typescript
private 千字文 DataMgr: 千字文 DataManager = 千字文  
DataManager.getInstance();  
private resourceManager: ResourceManager =  
ResourceManager.getInstance();  
// 图像资源 (预加载后存储)  
private ballImage: ImageBitmap;  
private paddleImage: ImageBitmap;  
private brickImage: ImageBitmap; // 统一砖块图片，可根据硬度着色或多张
```

private heartImage: ImageBitmap; // 生命值图标

private propImages: Map<string, ImageBitmap> $=$ new Map(); // 道具图片

// 构造函数，初始化游戏实体

constructor() {

super(); // 如果有基类

```javascript
this ball = new Ball(0, 0, Constants.BALL_RADIUS, Constants.BALL_SPEED); this.paddle = new Paddle(0, 0, Constants.PADDLE_WIDTH, Constants.PADDLE_HEIGHT); }
```

// 异步初始化方法，加载千字文数据、游戏进度和所有资源

```typescript
async initGame(context: CanvasRenderingContext2D, width: number, height: number) {
```

this.context $=$ context;

this.gameWidth $=$ width;

this.gameHeight $=$ height;

await this.千字文 DataMgr.load 千字文(); // 加载千字文文本

this.currentLevelIndex $=$ StorageService.loadCurrentLevel() || 0;

this.score $=$ StorageService.loadHighestScore() || 0; // 初始显示最高分，本

局分数从0开始

this.lives $=$ Constants.INITIAL_LIVES;

# // 加载图像资源

```javascript
this ballImage = await
this.ResourceManager.loadImageBitmap(\(r('app.media.ball')); this.paddleImage = await
this.ResourceManager.loadImageBitmap(\)r('app.media.paddle')); thisbrickImage = await
this.ResourceManager.loadImageBitmap(\(r('app.mediabrick_green')); // 默认砖块
this.+heartImage = await
this.ResourceManager.loadImageBitmap(\(r('app.media.+heart')); for (constuctive of Constants.PROPTYPES) {
// 假设道具图片名为 prop_<propType>.png
this+Eimages.set(propType, await
this.ResourceManager.loadImageBitmap(\(r('app.media+Eimages.<propType>)); }
}
this.+resetLevel();
this+.audioService.playBGM(); // 播放背景音乐
}
startGame() {
if (this.isRunning) return;
this.isRunning = true;
this+.lastFrameTime = performance-now(); // 记录起始时间
this+.gameLoop();
}
pauseGame() {
this+.isRunning = false;
if (this animationFrameId != -1) {
cancelAnimationFrame(this animationFrameId);
this animationFrameId = -1;
}
}
resumeGame() {
if (!this+.isRunning) {
```

this.isRunning  $=$  true; this.lastFrameTime  $=$  performance-now(); this.gameLoop();
}

// 重置当前关卡

```java
private resetLevel() {  
    this.lives = Constants.INitial_LIVES; // 重置生命
```

// 初始化小球和挡板位置，使其位于画布底部中央，小球在挡板上方

```javascript
this ball reset(this.gameWidth / 2, this.gameHeight - Constants.PADDLE_bottom_MARGIN - Constants.PADDLE_HEIGHT - Constants.BALL_RADIUS, Constants.BALL_SPEED); this.paddle.reset(this.gameWidth / 2 - Constants.PADDLE_WIDTH / 2, this.gameHeight - Constants.PADDLE_bottom_MARGIN - Constants.PADDLE_HEIGHT, Constants.PADDLE_WIDTH); this.brics = []; this props = []; // 清除所有道具
```

// 根据当前关卡索引获取千字文句子和生成砖块

```javascript
const levelData = this.千字文  
DataMgr.getLevelBricks(this.currentLevelIndex);  
this.current千字文Sentence = levelData.sentence;
```

// 假设砖块网格布局

```javascript
const startX = (this.gameWidth - (Constants.BRICK_COLS * Constants.BRICK_WIDTH + (Constants.BRICK_COLS - 1) * Constants.BRICK[PADDING])) / 2; const startY = Constants.BRICK_START_Y; levelData.bricks.forEach((char, index) => { const col = index % Constants.BRICK_COLS; const row = Math.floor(index / Constants.BRICK_COLS); const x = startX + col * (Constants.BRICK_WIDTH + Constants.BRICK[PADDING]);
```

```javascript
const y = startY + row * (Constants.BRICK_HEIGHT + Constants.BRICK[PADDING]); this.bricks.push(new Brick(x, y, Constants.BRICK_WIDTH, Constants.BRICK_HEIGHT, char, Constants.BRICK_INITIAL_HEALTH)); }; private gameLoop() { if (!this.isRunning) return; const currentTime = performance-now(); const deltaTime = (currentTime - this.lastFrameTime) / 1000; //秒 this.lastFrameTime = currentTime;
```

# // 1. 清空画布

this.context.clearRect(0, 0, this.gameWidth, this.gameHeight);

# // 2. 更新逻辑

```javascript
this.updatePhysics(delTaTime); this.updateProps(delTaTime);
```

# // 3. 绘制元素

```javascript
this.drawEntities();
```

# // 4. 请求下一帧

```javascript
this animationFrameId = requestAnimationFrame(this.gameLoop.bind(this)); }
```

```typescript
private updatePhysics(delay: number) { this ball.update(delay);
```

# // 小球与边界碰撞检测

```javascript
if (thisball.x - this.ball.radius < 0) {  
    this.ball.x = this.ball_radius;  
    this.ball.vx *= -1;  
    this.audioService.playWallHitSound();  
} else if (this.ball.x + this.ball_radius > this.gameWidth) {
```

```javascript
this ball.x = this.gameWidth - this.gameRadius;  
this.game.vx *= -1;  
this.audioService.playWallHitSound();  
}  
if (this.game.y - this.game.width < 0) {  
    this.game.y = this.game.width;  
    this.game.vy *= -1;  
    this.audioService.playWallHitSound();  
}  
//小球掉落  
if (this.game.y + this.game.width > this.game.Height) {  
    this.lives--;  
    this.audioService.playLoseLifeSound();  
    if (this.lives <= 0) {  
        this.gameOver(false); //游戏失败  
    } else {  
        //重置小球和挡板位置，等待重新发射  
        this.game.width / 2, this.game.Height - Constants.PADDLE_bottom_MARGIN - Constants.PADDLE_HEIGHT - Constants.BALL_RADIUS, Constants.BALL_SPEED);  
        this.paddle.reset(this.gameWidth / 2 - Constants.PADDLE_WIDTH / 2, this.gameHeight - Constants.PADDLE_bottom_MARGIN - Constants.PADDLE_HEIGHT, Constants.PADDLE_WIDTH);  
        //可以设置为小球粘在挡板上，等待用户点击发射  
    }  
}  
//小球与挡板碰撞检测  
if (this.game.isCollidingWithRect(this.paddle)) {  
    this.game.handlePaddleCollision(this.paddle);  
    this.audioService.playPaddleHitSound();  
}  
//小球与砖块碰撞检测  
for (let i = this bricks.length - 1; i >= 0; i--) {  
    const brick = this.Bricks[i];  
    if (brick.isAlive && this.game.isCollidingWithRect(brick)) {
```

```javascript
this ball handle BrickCollision(brick); //碰撞后反弹，处理砖块受损brick_hit();this.score += Constants.SCORE_PER_BRICK_HIT;this.audioService.playBrickHitSound();//随机掉落道具if (Math.random() < Constants.PROP DropsChance) {this.dropRandomProp(brick.x + brick.width / 2, brick.y + brick.height / 2);}if (!brick.isAlive) {//砖块被摧毁this.Bricks.splice(i,1);this.score += Constants.SCORE_PER_BRICK_DESToy;}1}1//检查是否所有砖块都被清除if (this.Bricks,every(brick => !brick.isAlive)) {this.gameOver(true); //关卡胜利}1private updateProps(max time: number){for (let i = this props.length - 1; i >= 0; i--) {const prop = this props[i];prop.update(max time);//道具与挡板碰撞检测if(prop.isCollidingWithRect(this.paddle)){this.applyEffect(prop.type);this props.splice(i,1); //移除道具this.audioService.playPropCollectSound();}else if(prop.y > this.gameHeight){
```

```txt
//道具掉出屏幕
this props.splice(i, 1);
}
}
}
private dropRandomProp(x: number, y: number) {
//过滤掉负面道具，或者根据关卡难度调整掉落概率
const availablePropTypes = Constants.PROPTYPES.filter(type => !Constants.NEGATIVE_PROPTYPES.includes(type));
const propType = availablePropTypes[Math.floor(Math.random() * availablePropTypes.length)];
this props.push(new Prop(x, y, Constants.PROP_SIZE, Constants.PROP_SIZE, propType));
}
private applyPropEffect(propType: string) {
switch (propType) {
case 'paddle_long':
this.paddle.widthy(Constantes.PADDLE_WIDTH *
Constants.PADDLE_LENGTH_FACTOR);
break;
case 'paddle_short':
this.paddle.widthy(Constantes.PADDLE_WIDTH *
Constants.PADDLE SHORTEN_FACTOR);
break;
case 'ball_speed_up':
this.pall速度Speed(Constantes.BALL_SPEED *
Constants.BALL_SPEED_FACTOR_UP);
break;
case 'ball_speed_down':
this.pall速度Speed(Constantes.BALL_SPEED *
Constants.BALL-Speed_FACTOR_DOWN);
break;
case 'multi-ball':
this.createExtraBall();
break;
case 'extra_lif':
this.lives++;
break;
case 'score_bonus':
this.score += Constants.SCORE_bonus_prop;
}
```

```txt
break; case 'reverse_control': //翻转控制效果，需要额外的状态管理和手势处理，例如在paddle.move中判断
```

this.paddle.reverseControl  $=$  true;setTimeout(  $\mathbf{\rho} = >$  this.paddle.reverseControl  $=$  false,Constants.REVERSE_CONTROL.Duration);break;//更多道具效果...default:console.warn('Unknown prop type:'，propType);}1private createExtraBall(){

// 实际实现中，这里需要将新的小球实例添加到游戏实体管理器中

//简化为：创建一个新的小球，并赋予初始速度const newBall  $=$  new Ball(this.ball.x, this.ball.y, Constants.BALL_RADIUS,Constants.BALL_SPEED);

```txt
//随机分配一个方向  
newBall.vx = Math.random() > 0.5 ? newBall.speed : -newBall.speed;  
newBall.vy = -newBall.speed;
```

```txt
//需要一个机制来管理所有活跃的小球，这里暂时用数组，实际可能需要一个单独的 BallsManager
```

```javascript
// 暂时：this.activeBalls.push(newBall); 并在gameLoop中迭代所有小球进行更新和绘制
```

```javascript
}   
private drawEntities() { //绘制挡板 this.paddle.draw(this.context, this.paddleImage); //绘制小球
```

```javascript
this ball.draw(this.context, thisballImage); //绘制砖块
this.bricks.forEach(brick => {
if (brick.isAlive) {
brick.draw(this.context, thisbrickImage); //传递砖块图片
}
});
//绘制道具
this props.forEach(prop => {
prop.draw(this.context, this+WildImages.get(prop.type));
});
//绘制顶部信息栏
this.drawTopInfoBar();
}
private drawTopInfoBar(){
this.context.setStyle = "#FFFFFF";
this.context.Font = '24px sans-serif';
this.context.textAlign = 'left';
this.context fillText(this.current千字文Sentence,
Constants.PAGEardyING, 40); //关卡千字文句子
this.context.textAlign = 'right';
this.context fillText('分数: ${this.score}', this.gameWidth -
Constants.PAGEardyING - 100, 40); //分数
//绘制生命值图标
const heartXStart = this.gameWidth - Constants.PAGEardyING - 30; //调
整位置
for (let i = 0; i < this.lives; i++) {
if (this-heartImage) {
```

this.context.drawImage(this.heartImage, heartXStart - i * 30, 20, 25,25); // 绘制心形图片

```typescript
} else { this.context.setText('♥', heartXStart - i * 25, 40); // 备用文字 } } }   
movePaddle(offsetX: number) { if (this.isRunning) { // 如果是反向控制，则将 offsetX 反转 const actualOffsetX = this.paddle.reverseControl ? -offsetX : offsetX; this.paddle.move(actualOffsetX, this.gameWidth); } }
```

```typescript
// 游戏结束处理
private gameOver(isWin: boolean) {
    this.pauseGame();
    this.audioService.stopBGM();
    if (isWin) {
        this.audioService.playWinSound();
    // 存储最高分和当前关卡进度
        StorageService.saveHighestScore(this.score);
        this.currentLevelIndex++;
        StorageService.saveCurrentLevel(this.currentLevelIndex);
        // TODO: 跳转到胜利结算页面或下一关
    } else {
        this.audioService.playGameOverSound();
    // 存储最高分
        StorageService.saveHighestScore(this.score);
        // TODO: 跳转到失败结算页面
    }
// 可以触发一个事件或回调，通知 GamePage 显示结算 UI
```

```javascript
restartGame() { this.pauseGame(); this.score = 0; this.lives = Constants.INitial_LIVES; this.currentLevelIndex = StorageService.loadCurrentLevel() || 0; //从上次的关卡继续 this.resetLevel(); this.startGame(); }
```

# 3.2 碰撞检测 (Collision Detection)

采用 AABB (Axis-Aligned Bounding Box) 算法进行矩形与矩形（砖块与挡板）、圆形与矩形（小球与砖块/挡板）的碰撞检测。需要进一步完善碰撞后的物理反弹逻辑，特别是小球与挡板的碰撞角度。

```typescript
codeTypeScript
// model/Ball.ets (示例，将碰撞检测与处理封装到 Ball 类)
import { Paddle } from '.Paddle';
import { Brick } from '.Brick';
import { Constants } from '.common/constants/Constants';
export class Ball {
    x: number;
    y: number;
    radius: number;
    vx: number; // velocity x
    vy: number; // velocity y
    speed: number;
constructor(x: number, y: number, radius: number, speed: number) {
        this.x = x;
        this.y = y;
        this.radius = radius;
        this.speed = speed;
        this.vx = speed; // 初始水平速度
```

this.vy  $=$  -speed; //初始向上速度
}
reset(x: number, y: number, speed: number) { this.x = x; this.y = y; this.speed = speed; this.vx  $=$  speed; //重置初始速度 this.vy  $=$  -speed;
}
update(delayTime: number) { this.x += this.vx \* deltaTime; this.y += this.vy \* deltaTime;
}
draw(context: CanvasRenderingContext2D, image?: ImageBitmap) { if(image){ context.drawImage(image, this.x - this.radius, this.y - this radius, this.radius  $\ast 2$  , thisadius  $\ast 2$  ); } else { context.beginPath(); context.arc(this.x, this.y, this_radius, 0, Math.PI  $\ast 2$  ); context fillStyle  $=$  '#FFFFFF'; context fills(); context.closePath(); }
}
isCollidingWithRect(rect:{x: number, y: number, width: number, height: number});boolean{ let closestX  $=$  Math.max(rect.x, Math.min(this.x, rect.x + rect.width)); let closestY  $=$  Math.max(rect.y, Math.min(this.y, rect.y + rect.height)); let distanceX  $=$  this.x - closestX; let distanceY  $=$  this.y - closestY; return (distanceX \* distanceX + distanceY \* distanceY) < (this(radius \* this.radius); }
handlePaddleCollision(paddle: Paddle) {

```javascript
//防止小球陷入挡板  
this.y = paddle.y - this.radius;  
this.vy *= -1; //垂直反弹
```

【已归档-不可直接执行】//根据碰撞点在挡板上的位置调整水平速度const hitPoint  $=$  this.x-(paddle.x  $^+$  paddle.width/2); //碰撞点相对于挡板中心const normalizedHitPoint  $=$  hitPoint /(paddle.width/2); //归一化到-1到1//根据normalizedHitPoint调整vx，使其在边缘时水平速度更大this.vx  $\equiv$  this.speed\*normalizedHitPoint\*Constants.PADDLE_BOUNCE.'`<br>`handleBrickCollision(brick:Brick){//简单的垂直反弹，可以根据更复杂的几何判断来确定反弹方向this.vy  $\ast = -1$  ·}changeSpeed(newSpeed:number){//保持方向不变，只改变速度大小const currentSpeed  $=$  Math.sqrt(this.vx\*this.vx+this.vy\*this.vy);if(currentSpeed  $>0$  {this.vx  $=$  (this.vx / currentSpeed)\*newSpeed;this.vy  $=$  (this.vy / currentSpeed)\*newSpeed;1this.speed  $=$  newSpeed;1} //model/Paddle.etsexport class Paddle{x: number;y: number;width: number;height: number;

```typescript
initialWidth: number;   
reverseControl: boolean = false; //新增属性，用于道具效果   
constructor(x: number, y: number, width: number, height: number) { this.x = x; this.y = y; this.width = width; this.height = height; this.initialWidth = width;   
}   
reset(x: number, y: number, initialWidth: number) { this.x = x; this.y = y; this.width = initialWidth; this.initialWidth = initialWidth; this.reverseControl = false;   
}   
draw(context: CanvasRenderingContext2D, image?: ImageBitmap) { if (image) { context.drawImage(image, this.x, this.y, this.width, this.height); } else { context fillStyle = '#007AFF'; //蓝色 context fills Rect(this.x, this.y, this.width, this.height);   
}   
}   
move(offsetX: number, gameWidth: number) { this.x += offsetX; //边界检查 if (this.x < 0) this.x = 0; if (this.x + this.width > gameWidth) this.x = gameWidth - this.width;   
}   
changeWidth(newWidth: number) { //确保挡板宽度在合理范围内 this.width = Math.max(this.initialWidth / 2, Math.min(newWidth, initialWidth * 2));
```

【已归档-不可直接执行】//调整x位置，使挡板中心保持不变this.x  $=$  (this.width - this.initialWidth)/2;1} //model/Brick.etsexport class Brick{x: number;y: number;width: number;height: number;char:string;//显示的千字文字health:number;isEmpty:boolean;constructor(x:number,y:number, width:number,height:number, char:string,health:number){this.x=x;this.y=y;this.width  $\equiv$  width;this.height  $\equiv$  height;this.char  $\equiv$  char;this.health  $\equiv$  health;this.isAlive  $\equiv$  true;}draw(context:CanvasRenderingContext2D,image?:ImageBitmap){if(!this.isAlive) return;if(image){context.drawImage(image,this.x,this.y,this.width,this.height);}else{context fillsStyle  $=$  '#7cff3a';//绿色荧光context fillsRect(this.x,this.y,this.width,this.height);1//绘制千字文文字context fillsStyle  $=$  '#0b1220';//与背景形成对比的颜色

```typescript
context.Font = '\{this.height * 0.6\}px sans-serif; // 根据砖块高度调整字体大小
context.textAlign = 'center';
context.textBaseline = 'middle';
context fillText(this.char, this.x + this.width / 2, this.y + this.height / 2);
}
hit() {
    this.health--;
    if (this.health <= 0) {
        this.isAlive = false;
    }
}
// model/Prop.ets
export class Prop {
    x: number;
    y: number;
    width: number;
    height: number;
    type: string;
    vy: number; // 道具下落速度
constructor(x: number, y: number, width: number, height: number, type: string) {
        this.x = x;
        this.y = y;
        this.width = width;
        this.height = height;
        this.type = type;
        this.vy = Constants.PROP_FALL_SPEED;
    }
update(delayTime: number) {
        this.y += this.vy * deltaTime;
    }
draw(context: CanvasRenderingContext2D, image?: ImageBitmap) {
if (image) {
context.drawImage(image, this.x, this.y, this.width, this.height);
}
```

```javascript
} else {context fillsStyle = Constants.PROP COLORS[this.type] | | '#FFFFFF'; // 根据
```

# 道具类型着色

```typescript
context fillsRect(this.x, this.y, this.width, this.height);  
context fillsStyle = "#000000";  
context font = "${this.height * 0.5}px Arial";  
context.textAlign = 'center';  
context.textBaseline = 'middle';  
contextofilText(Constants.PROP_ICONS[this.type] || ':', this.x + this.width / 2, this.y + this.height / 2); // 绘制道具图标或文字  
}  
}  
isCollidingWithRect(rect: { x: number, y: number, width: number, height: number }); boolean {  
return this.x < rect.x + rect.width && this.x + this.width > rect.x && this.y < rect.y + rect.height && this.y + this.height > rect.y;  
}
```

# 3.3 挡板控制

利用 ArkUI 的手势事件 (PanGesture) 控制挡板移动。

```typescript
codeTypeScript
// pages/GamePage.ets(部分代码)
import { GameViewModel } from '.viewmodel/GameViewModel';
import { Constants } from '.common/constants/Constants';
import { GlobalContext } from '.common/utils/GlobalContext';
@Entry
@Component
struct GamePage {
    @State private context: CanvasRenderingContext2D = new CanvasRenderingContext2D();
    @State private gameplay: GameViewModel = new GameViewModel();
```

@State private isPaused: boolean $=$ false; // 用于显示暂停/继续按钮

```javascript
aboutToAppear() {
// 确保在组件生命周期开始时,全局上下文已设置
if (!GlobalContext.getContext().hasObject("entryAbility_context")) {
// 假设 ability context 在 EntryAbility 中被设置
console.warn("entryAbility_context not set in GlobalContext.");
}
}
build()
{
Column()
{
// 顶部信息栏 (千字文句子、分数、生命值)
Flex({ justifyContent: FlexAlign.SpaceBetween, alignItems:
FlexAlign CENTER }) {
Text(this.gameViewModel.current 千字文 Sentence)
-fontSize(20)
-fontColor(Color.White)
-fontWeight(FontWeight.Bold)
 margargin({ left: Constants.PAGEardyPadding })}
Row({ space: Constants.PAGEardyPadding }) {
Text('分数: ${this.gameViewModel.score}')
-fontSize(20)
-fontColor(Color.White)
// 生命值由 GameViewModel 负责更新,这里只需绑定
Text('生命: ${this.gameViewModel.lives}') // 显示数字,图标由 canvas 绘
制
-fontSize(20)
-fontColor(Color.White)
Button(this.isPaused ? '继续': '暂停')
.onClick() => {
this.isPaused = !this.isPaused;
if (this.isPaused) {
this.gameViewModel.pauseGame();
} else {
}
```

this.gameModel.resumeGame();
}
}）.backgroundColor(Color.Gray) .fontColor(Color.White) .borderRadius(8) .padding({left:10,right:10})
} .margin({right:Constants.PAGE[PADDING]})
} width('100%') .height(60) .backgroundColor(#0b1220)//与背景色保持一致
//游戏画布区域
Canvas(this.context) .width('100%') .height('calc(100% - 60vp - 100vp)')//减去顶部信息栏和底部按钮区域高度 .backgroundColor(#0b1220') .onReady(async (ctx:CanvasRenderingContext2D)  $\Rightarrow$  { this.context  $=$  ctx; //确保在Canvas渲染上下文可用后初始化游戏 await this.gameViewModel.initGame(this.context,ctx.width,
ctx.height); this.gameViewModel.startGame(); } .gesture( PanGesture() .onActionUpdate((event:GestureEvent)  $\Rightarrow$  { this.gameViewModel.movePaddle(event-offsetX); }）
//底部操作区(继续/重新开始按钮)
Flex({justifyContent:FlexAlign.SpaceAround, alignItems: FlexAlign CENTER}）{ Button('继续')

```javascript
.enabled(this.isPaused) // 暂停时才可点击继续
.onClick() => {
    this.isPaused = false;
    this.gameViewModel.resumeGame();
}
.width(120)
.height(40)
.backgroundColor(this.isPaused ? "#7cff3a" : Color.Gray) // 颜色区别
FontColor(Color.Black)
borderRadius(8)
Button('重新开始')
.onClick() => {
    this.isPaused = false; // 重新开始时也取消暂停状态
    this.gameViewModel_restartGame();
}
.width(120)
.height(40)
backgroundColor(Color Orange)
fontColor(Color.White)
borderRadius(8)
}
.width('100%')
.height(100) // 预留底部按钮区域高度
backgroundColor(#0b1220)
}
.width('100%')
height('100%')
backgroundImage($r('app.media.game_background')) // 根据
GamePage.png 设定背景图
BackgroundImageSize(ImageSizeCOVER)
}
```

# 4. 资源管理 (Resource Management)

# 4.1 图像资源

存放位置：entry/src/main/resources/base/media/

o game_background.png (游戏背景图，参考 GamePage.png)

o brick_green.png (默认砖块纹理，可根据硬度着色或多张图)

o ball.png (小球图片)

o paddle.png (挡板图片)

o heart.png (生命值图标)

o prop_paddle_long.png, prop_multi_ball.png, prop_extra_life.png, prop_score_bonus.png 等 (道具图标)

使用方式：

o 静态 UI：直接使用 $r('app.media.game_background')。

o Canvas 绘制：使用ImageBitmap 对象预加载图片资源，并GameViewModel 中管理。

```typescript
codeTypeScript  
// services/ResourceManager.ets (新增的服务类，用于加载图像和音频)  
import image from '@ohos.multimedia(image';  
import { GlobalContext } from '.common/utilities/GlobalContext'; // 假设有一个
```

# 全局上下文

```typescript
export class ResourceManager {
    private static instance: ResourceManager;
    private imageCache: Map<string, ImageBitmap> = new Map();
    private constructor() {}
public static getInstance(): ResourceManager {
    if (!ResourceManager.instance) {
        ResourceManager.instance = new ResourceManager();
    }
return ResourceManager.instance;
}
```

```typescript
async loadImageBitmap(resourceId: Resource): Promise<ImageBitmap> {
const key = resourceId.id.toString();
if (this(imageCache.has(key)) {
return this,imageCache.get(key);
}
const context =
GlobalContext.getContext().object("entryAbility_context") as
common.Context;
if (!context) {
console.error("Context is null, cannot load image.")
return null;
}
// ArkUI-X 目前不支持 getResourcePath 获取原生路径，通常直接使用资源 ID
// 或者通过 ResourceManager.getRawFileContent 读取图像数据
// 这里简化为直接通过 createPixelMap 从资源 ID 创建
try {
const img = await image.createImageSource(resourceId);
const pixelMap = await img.createPixelMap();
const imageBitmap = await createImageBitmap(sensorMap);
this,imageCache.set(key, imageBitmap);
return imageBitmap;
} catch (e) {
console.error({Failed to load image resource ${resourceId}.id}: ${e});
return null;
}
}
// ... 类似的音频加载方法
// 音频加载应该在 AudioService 中实现，这里只负责图像
}
// 在 GameViewModel 中使用
// this+paddleImage = await
ResourceManager.getInstance().loadImageBitmap($r('app.mediaball));
// this.paddleImage = await
ResourceManager.getInstance().loadImageBitmap($r('app.media.paddle'));
```

# 4.2 音效资源

存放位置：entry/src/main/resources/rawfile/ (例如：hit_brick.mp3, hit_paddle.mp3, lose_life.mp3, game_over.mp3, win_level.mp3, prop_collect.mp3, bgm.mp3)

管理类：AudioService

实现建议：使用 avPlayer 实例池管理短音效（如撞击声），避免频繁创销毁带来的性能开销。背景音乐使用一个独立的 avPlayer 实例并循环播放。

```typescript
codeTypeScript
// services/AudioService.ets
import media from '@ohos.multimedia.media';
import { GlobalContext } from '.common/util/GlobalContext'; // 假设有全局
context
export class AudioService {
    private bgmPlayer: media.AVPlayer = null;
    private soundEffectPlayers: media.AVPlayer[] = []; 
    private readonly MAX Sounds_EFFECTS = 5; // 音效播放器池大小
    constructor() {
        this.initSoundEffectPlayers();
    }
    private async initSoundEffectPlayers() {
        for (let i = 0; i < this.MAX Sounds_EFFECTS; i++) {
            let player = await media.createAVPlayer();
            player.on('stateChange', (state, reason) => {
                if (state === 'idle' || state === 'stopped') {
                    // 播放完成后回到空闲状态，可以被复用
            } else if (state === 'error') {
                console.error('Sound effect player error: ${reason}'); 
            }
            }); 
        }
        this.soundEffectPlayers.push(player);
    }
}
```

```typescript
private async getIdlePlayer(): Promise<media.AVPlayer> {
    for (const player of this.soundEffectPlayers) {
        if (player.state === 'idle' || player.state === 'stopped') {
            return player;
        }
    }
    //如果没有空闲的，返回null，避免创建过多播放器
    return null;
}async playSound(soundName:string, volume: number = 1.0) {
    const player = await this.getIdlePlayer();
    if (player) {
        const context = GlobalContext.getContext().getObject("entryAbility_context") as common.Context;
        if (!context) return console.error("Context is null, cannot play sound.");
    }try {
        const fd = await
        context.ResourceManager.getRawFd('resources/rawfile/\\({soundFileName}\));
        if (!fd) return console.error('Failed to get rawfile fd for \)
        {soundFileName});
    }await player.setSourceFile(fd.fd);
    await player.prepare());
    player.volume = volume;
    await player.play();
    fd.close(); //及时关闭文件描述符
}catch(e) {
    console.error('Failed to play sound \){soundFileName}: \){e}');}
}else {
    console.warn('No idle sound effect player available.']};
}async playBGM() {
if (this.bgmPlayer && this.bgmPlayer.state === 'playing') return;
if (!this.bgmPlayer) {
this.bgmPlayer = await media.createAVPlayer();
}
```

【已归档-不可直接执行】this.bgmPlayerloop  $\equiv$  true; //循环播放 this.bgmPlayer.on('stateChange', (state,reason)  $\Rightarrow$  { if(state  $= = =$  'error') { console.error('BGM player error:'，reason); this.bgmPlayer  $\equiv$  null; //重置 } }）; } const context  $=$  GlobalContext.getContext().getObject("entryAbility_context")as common.Context; if(!context)return console(error("Context is null, cannot play BGM.)); try{ const fd  $\equiv$  await context.ResourceManager.getRawFd('resources/rawfile/bgm.mp3');//假设背景音乐文件名为bgm.mp3 if(!fd) return console.error('Failed to get rawfile fd for bgm.mp3'); await this.bgmPlayer.setSourceFile(fd.fd); await this.bgmPlayer.prepare(); this.bgmPlayer.volume  $= 0.5$  ; //背景音乐音量稍低 await this.bgmPlayer.play(); fd.close(); } catch(e){ console.error('Failed to play BGM:\$\{e\}'); } } stopBGM() { if(this.bgmPlayer&&this.bgmPlayer.state  $= = =$  'playing') { this.bgmPlayer.pause(); this.bgmPlayer.seek(0); //回到开头 } } release(){

```javascript
if (this.bgmPlayer) { this.bgmPlayer.release(); this.bgmPlayer = null; } this.soundEffectPlayers.forEach(player => { player.release(); }); this.soundEffectPlayers = []; playBrickHitSound() { this.playSound('hit_brick.mp3', 0.8); } playPaddleHitSound() { this.playSound('hit_paddle.mp3', 0.8); } playWallHitSound() { this.playSound('hit_wall.mp3', 0.7); } playLoseLifeSound() { this.playSound('lose.life.mp3', 1.0); } playGameOverSound() { this.playSound('game_over.mp3', 1.0); } playWinSound() { this.playSound('win_level.mp3', 1.0); } playPropCollectSound() { this.playSound('prop_collect.mp3', 1.0); }
```

# 4.3 千字文文本资源

存放位置：entry/src/main/resources/rawfile/千字文.txt

管理类：common/data/千字文 DataManager.ets

实现建议：

o 读取 千字文.txt 文件内容。

o 将 1000 个字切分为 125 组，每组 8 个字，用于句子展示。

o 提供方法根据关卡索引获取对应的 1 个字与其所属句子，并生成砖块数据。

codeTypeScript

// common/data/千字文 DataManager.ets

import { Constants } from '../constants/Constants';import { GlobalContext } from '../utils/GlobalConte

export class 千字文 DataManager {

private static instance: 千字文 DataManager;

private 千字文 FullText: string $=$ '';

【已归档-不可直接执行】private千字文Sentences:string[]  $\equiv$  [];//每8个字一个元素 private constructor(){ public static getInstance():千字文 DataManager{ if(!千字文DataManager.instance){ 千字文 DataManager.instance  $=$  new千字文 DataManager(); } return千字文 DataManager.instance; } async load千字文(){ if(this.千字文FullText)return;//避免重复加载 const context  $=$  GlobalContext.getContext().的对象("entryAbility_context")as common.Context; if(!context){ console(error("Context is null, cannot load千字文.)); return; } try{ const rawfile  $\equiv$  await context.ResourceManager.getRawFileContent('resources/rawfile/千字文.txt'); const textDecoder  $\equiv$  new TextDecoder('utf-8'); this.千字文FullText  $\equiv$  textDecoderdecode(new AtomicInteger(rawfile.buffer); this.千字文FullText  $\equiv$  this.千字文FullText.replace(/[\s\n\r]/g, "", //移除所有空白字符、换行符

```typescript
// 将千字文分割成每 8 个字的句子（用于顶部展示）
for (let i = 0; i < this.千字文 FullText.length; i += Constants.CHARS_PER_SENTENCE) {
    this.千字文 Sentences.push(this.千字文 FullText.substring(i, i + Constants.CHARS_PER_SENTENCE));
}
console.log('Loaded 千字文, total characters: ${this.千字文FullText.length}, total 8-char sentences: ${this.千字文 Sentences.length})');
} catch (e) {
    console(error('Failed to load 千字文.txt: ${e}'));}
}
/**
* 根据关卡索引获取对应的千字文句子和砖块字符数据
* @param levelIndex 关卡索引 (0-999)
* @returns { sentence: string, bricks: string[]} */
*/
getLevelBricks(levelIndex: number): { sentence: string, bricks: string[]} {
if (!this.千字文 FullText || this.千字文 Sentences.length === 0) {
    console.error("千字文 not loaded yet or sentences not parsed!");
    return { sentence: "", bricks: [] };
}
const startCharIndex = levelIndex * Constants.CHARS_PER_LEVEL;
const endCharIndex = startCharIndex + Constants.CHARS_PER_LEVEL;
if (startCharIndex >= this.千字文 FullText.length) {
console.warn('Level index ${levelIndex} is out of bounds for 千字文.'] ;
return { sentence: '第 ${levelIndex + 1} 关 (完结)', bricks: [], }
}
```

```javascript
const currentChars = this.千字文 FullText.substring(startCharIndex, Math.min(endCharIndex, this.千字文 FullText.length)); // 每个关卡对应一个字 const sentenceIndex = Math.floor(startCharIndex / Constants.CHARS_PER_SENTENCE); const sentence = this.千字文 Sentences[sentenceIndex] || `第 ${levelIndex} + 1} 关;
```

```txt
return { sentence: sentence, bricks: currentChars.split("\\"); }   
}
```

# 4.4 存储服务 (StorageService)

存放位置：services/StorageService.ets

实现建议：使用 Preferences 模块存储最高分和当前关卡进度。

```typescript
codeTypeScript
// services/StorageService.ets
import data Preferences from "@ohos.data/preferences";
import { GlobalContext } from ".common/utilrs/GlobalContext";
class StorageService {
    private static instance: StorageService;
    private preferences: data PreferencesPreferences;
    private readonly PREF_NAME = 'gamePrefs';
    private readonly KEY_HIGHEST_SCORE = 'highest_score';
    private readonly KEY_CURRENT_LEVEL = 'current_level';
    private constructor() {
        this.initPreferences();
    }
public static getInstance(): StorageService {
```

```typescript
if (!StorageService.instance) {
StorageService.instance = new StorageService();
}
return StorageService.instance;
}
private async initPreferences() {
const context =
GlobalContext.getContext().getObject("entryAbility_context") as common.Context;
if (!context) {
console.error("Context is null, cannot initialize preferences.");
return;
}
thispreferences = await data Preferences.getPreferences(context,
this.PREF_NAME);
}
loadHighestScore(): number {
if (!thispreferences) {
console.warn("Preferences not initialized.")
return 0;
}
return this≫preferencesSync(this.Key_HIGHEST_SCORE, 0) as number;
}
saveHighestScore(score: number) {
if (!this≫preferences) {
console.warn("Preferences not initialized.")
return;
}
const currentHighest = this.loadHighestScore();
if (score > currentHighest) {
this≫preferences.putSync(this.key_HIGHEST_SCORE, score);
this≫preferences.flushSync();
}
}
loadCurrentLevel(): number {
if (!this≫preferences) {
console.warn("Preferences not initialized.")
return 0;
}
return this≫preferences.getSync(this.key_CURRENT_LEVEL, 0) as number;
```

```typescript
}   
saveCurrentLevel(level: number) { if (!thispreferences) { console.warn("Preferences not initialized."); return; } thispreferences.putSync(this_KEY_CURRENT_LEVEL, level); thispreferences.flushSync();   
}
```

// 导出单例

```typescript
export const StorageService = StorageService.getInstance();
```

# 4.5 常量定义 (Constants.ets)

```typescript
codeTypeScript   
// common/constants/Constants.ets   
export class Constants {
```

// 游戏数值

```typescript
static readonly INITIAL_LIVES: number = 3;  
static readonly BALL_RADIUS: number = 10;  
static readonly BALL_SPEED: number = 300; // 像素/秒  
static readonly PADDLE_WIDTH: number = 100;  
static readonly PADDLE_HEIGHT: number = 20;
```

```txt
static readonly PADDLE BOTTOM MARGIN: number = 50; // 挡板距离底部边
```

# 缘的距离

static readonly PADDLE_BOUNCE_FACTOR: number = 1.2; // 挡板对小球水平

# 速度的增益系数

```c
static readonly BRICK_WIDTH: number = 60;  
static readonly BRICK_HEIGHT: number = 30;  
static readonly BRICK:PADDING: number = 5;  
static readonly BRICK_START_Y: number = 80; // 砖块区域起始Y坐标
```

static readonly BRICK_COLS: number = 8; // 每行砖块数量（默认 8 列）

static readonly BRICK_ROWS: number = 1; // 每个关卡一行砖块

static readonly BRICK_INITIAL_HEALTH: number = 1; // 砖块初始生命值

// 千字文相关

static readonly TOTAL_CHARS_千字文: number $=$ 1000;

static readonly CHARS_PER_SENTENCE: number $= 8 ; / /$ 每 8 个字组成一个完整的句子

static readonly CHARS_PER_LEVEL: number = 1; // 每个关卡使用 1 个字

// 计分

static readonly SCORE_PER_BRICK_HIT: number = 10;

static readonly SCORE_PER_BRICK_DESTROY: number $= 5 0$ ;

// 道具相关

static readonly PROP_SIZE: number $= 2 5$

static readonly PROP_FALL_SPEED: number $= 1 5 0 ; / /$ $=$ 像素/秒

static readonly PROP_DROP_CHANCE: number = 0.2; // 道具掉落概率

// 道具类型 (与 prop_*.png 对应)

static readonly PROP_TYPES: string[] = [

'paddle_long', 'paddle_short', 'ball_speed_up', 'ball_speed_down',

'multi_ball', 'extra_life', 'score_bonus', 'reverse_control'

];

// 负面道具类型，用于在掉落时过滤

static readonly NEGATIVE_PROP_TYPES: string[] $=$ ['paddle_short','ball_speed_down', 'reverse_control'];

# // 道具效果参数

```c
static readonly PADDLE_LENGTH_FACTOR: number = 1.5;  
static readonly PADDLE SHORTEN-factor: number = 0.7;  
static readonly BALL_SPEED_factor_UP: number = 1.3;  
static readonly BALL_SPEED_factor_DOWN: number = 0.7;  
static readonly SCORE_bonus_prop: number = 500;  
static readonly REVERSE_CONTROL_duration: number = 5000; // 5秒反向
```

# // UI 常量

```typescript
static readonly PAGE[PADDING]: number = 20; // 页面内边距
```

# // 道具图标 (用于文字绘制备用)

```typescript
static readonly PROP Icons: Record<string, string> = {
    'paddle_long': ':',
    'paddle_short': '-',
    'ball_speed_up': '↑',
    'ball_speed_down': '↓',
    'multi_ball': '◎',
    'extra-Life': '♥',
    'score_bonus': '⓷',
    'reverse_control': '↔'
};
```

# // 道具颜色 (备用)

```typescript
static readonly PROP COLORS: Record<string, string> = {
'paddle_long': "#32CD32", // LimeGreen
'paddle_short': "#FF4500", // OrangeRed
'ball_speed_up': "#FFD700", // Gold
'ball_speed_down': "#1E90FF", // DodgerBlue
'multi_ball': "#BA55D3", // MediumPurple
'extra_life': "#FF1493", // DeepPink
'score_bonus': "#DAA520", // GoldenRod
'reverse_control': "#8B0000" // DarkRed
};
}
```

# 4.6 全局上下文 (GlobalContext.ets)

为了在不同模块（如 AudioService, StorageService, ResourceManager）中方便地获取Context，可以创建一个简单的全局上下文管理类。

```typescript
codeTypeScript
// common/util/GlobalContext.ets
import common from '@ohos.app ability/common';
class GlobalContext {
    private static instance: GlobalContext;
    private(contextMap: Map<String, Object> = new Map());
    private constructor() {}
    public static getContext(): GlobalContext {
        if (!GlobalContext.instance) {
            GlobalContext.instance = new GlobalContext();
        }
        return GlobalContext.instance;
    }
    public putObject(key: string, value: Object): void {
        this.contextMap.set(key, value);
    }
    public getObject(key: string): Object | undefined {
        return this.contextMap.get(key);
    }
    public hasObject(key: string): boolean {
        return this.contextMap.has(key);
    }
}
```

```javascript
//在entryability/EntryAbility.ets中设置context  
// import Ability from '@ohos.app ability.Ability';  
// import Want from '@ohos.app ability.Want';  
// import window from '@ohos.windows';  
// import { GlobalContext } from '.common/utilrs/GlobalContext';
```

```txt
// export default class EntryAbility extends Ability {
```

```txt
// onCreate(want: Want, launchParam: AbilityConstant.LaunchParam) {
// hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
// GlobalContext.getContext().putObject("entryAbility_context",
this.context);
// }
// // ...其他生命周期
//}
```

# 5. 测试与优化 (Testing & Optimization)

# 5.1 性能优化

减少对象创建：在游戏循环中避免new 对象，复用小球、粒子对象（对象池模式）。道具的生成和销毁也应考虑对象池。

脏矩形渲染：仅重绘画面变化区域（如小球移动轨迹、砖块破坏区域、道具掉落区域），而非全屏重绘（适用于复杂背景）。ArkUI Canvas 目前没有直接的脏矩形API，但可以通过在clearRect 之前保存和恢复画布状态，以及只draw 变化区域来模拟。

离屏渲染：对于静态背景或复杂的砖块布局（如背景卷轴），可预先绘制在离屏 Canvas 上，主循环中直接 drawImage。砖块上的《千字文》文字可以预渲染到砖块纹理中。

图像加载优化：使用 ImageBitmap 异步加载图像，避免阻塞 UI 线程。

物理计算优化：对于大量砖块，可以考虑使用四叉树或空间哈希等数据结构来加速碰撞检测。

# 5.2 兼容性测试

# 多设备适配：

o 使用百分比或相对布局，确保在折叠屏、平板和手机上显示正常。

o 监听屏幕尺寸变化 (onAreaChange)，动态调整游戏区域比例和实体位置。

# 不同分辨率：

o 确保物理计算基于逻辑坐标，而非物理像素，保证不同屏幕密度下的游戏速度一致。

o Canvas 绘制时，使用 vp 单位进行布局，内部绘制时根据 context.width 和 context.height 调整。

字体适配：确保《千字文》文字在不同设备和字体设置下都能清晰显示。

# 5.3 测试清单

# 1. 功能测试：

o 所有 1000 个关卡是否能正常加载和通关。

o 计分系统是否准确，最高分记录是否正确。

o 暂停/恢复功能是否生效，游戏状态是否正确保存。

o 生命值系统是否正常扣除和游戏结束。

o 道具掉落、拾取和效果是否全部正常（包括持续时间和负面效果）。

o 小球与挡板、砖块、边界的碰撞反弹是否符合预期，无穿透现象。

# 2. 边界测试：

o 小球高速运动下是否穿墙（隧道效应），需要优化碰撞检测逻辑。

o 挡板是否滑出屏幕边界。

o 道具掉落后是否超出屏幕范围并被清理。

o 最后一颗砖块被击碎后，是否正确触发关卡胜利。

# 3. 中断测试：

o 来电、切后台、分屏模式下的游戏状态保存与恢复。

o 应用被系统杀死后，是否能从上次保存的关卡继续。

# 4. 性能测试：

o 在不同设备上的帧率表现是否流畅。

o 内存占用是否合理，是否存在内存泄漏。

o 游戏运行时 CPU 占用情况。

# 5. UI/UX 测试：

o UI 布局在不同屏幕尺寸下是否正常。

o 字体大小、颜色、对比度是否易于阅读。

o 触控操作是否灵敏准确。

o 音效和背景音乐的播放是否正常，音量是否适中。

# 6. 发布准备

1. 图标与启动图：设计符合 HarmonyOS 规范的圆角图标

(app.media.icon) 和启动页。

2. 权限声明：检查 module.json5，确保未申请多余权限（本游戏通常无需特殊权限，除非涉及振动 ohos.permission.VIBRATE）。
3. 签名与打包：使用 DevEco Studio 生成 .hap 包，并进行真机签名验证。
4. 隐私政策：根据 HarmonyOS 平台要求，编写并声明游戏的隐私政策。
5. 适龄分级：根据游戏内容进行适龄分级。

## 2026-03 执行追加记录（后续）

### UI 第三轮（待指令启动）

- 当前状态：暂缓执行，不修改 UI。
- 待启动任务：微交互统一（按钮按压反馈、Tab 切换动效时长、卡片出现节奏），让动效完全一致。
- 启动条件：收到明确“启动第三轮 UI 微交互统一”指令后执行。

### I2 执行记录（道具规则收敛）

- 已完成规则统一：
  - 宽挡板效果不叠加，仅刷新持续时长；
  - 变速效果（减速/加速）互斥，后触发覆盖前效果并刷新时长；
  - 分裂球维持总量上限策略；
  - 生命道具保持上限保护。
- 已补充效果失效机制：
  - 宽挡板超时自动恢复默认宽度；
  - 变速超时自动恢复基础速度；
  - 关卡重置与失球重置时同步清理残留效果，避免状态污染。

### I3 执行记录（关卡结束与重开一致性）

- 已统一持久化入口：分数、关卡、生命值改为统一方法写入，避免分支遗漏。
- 已统一最高分更新入口：关卡结算与失败结算都走同一更新逻辑。
- 已完善通关分支：总关卡完成后统一重置进度并写回存档，避免越界关卡残留。
- 已完善失球/失败分支：失球即写入当前进度；失败后统一重置并写回初始值。

### 测试期临时规则（待回退）

- 每关分裂道具数量临时提升为 10 个，用于提升压力测试效率。
- 当前规则归档位置：`Constants.PROP_QUOTA_SPLIT = 10`。
- 回退约束：测试结束后需恢复为正式配额，并在本计划中同步回写。

### I4 执行记录（排行榜本地真实统计入口）

- 已移除排行榜页 Mock 数据，改为本地存储驱动。
- 已接入本地战绩记录：分数、关卡、连击、结果、时间戳，按分数排序保留前 50 条。
- 已接入本地统计指标：总局数、胜局数、最高分、最高关卡、最佳连击。
- 已完成榜单视图切换：最高分 / 最高关卡 / 最近记录。

### I5 执行记录（历史方案残留清理与命名统一）

- 已统一文档中的页面命名：移除 `ResultPage/MainMenuViewModel` 旧引用，统一为当前实现页面集合。
- 已统一资源命名：`GmaePage.png` 更正为 `GamePage.png`，并同步文档引用。
- 已统一工程路径文案：旧路径 `D:\\dev\\harmony\\Brick` 更正为 `D:\\dev\\project\\harmony\\Bricks`。
- 已统一版本口径：关卡总量文案调整为与实现一致（1100 关）。

### I5 第二小步（历史伪代码归档映射索引）

- 历史草稿区起点：`# 1. 项目概述 (Project Overview)` 前已加入“归档标记（历史草稿区）”。
- 当前实现映射索引（维护优先级从高到低）：
  - 页面实现：`entry/src/main/ets/pages/Index.ets`、`GamePage.ets`、`SettingsPage.ets`、`RankPage.ets`、`AboutPage.ets`
  - 游戏逻辑：`entry/src/main/ets/viewmodel/GameViewModel.ets`
  - 实体模型：`entry/src/main/ets/model/Ball.ets`、`Brick.ets`、`Paddle.ets`、`Prop.ets`
  - 配置常量：`entry/src/main/ets/common/constants/Constants.ets`
  - 数据生成：`entry/src/main/ets/common/utils/LevelGenerator.ets`
  - 音频能力：`entry/src/main/ets/common/utils/AudioUtils.ets`
  - 路由清单：`entry/src/main/resources/base/profile/main_pages.json`
- 维护约定：历史伪代码仅用于方案参考，不作为代码评审与回归依据。

### I5 第三小步（错误语法片段前缀化）

- 已对历史草稿区中明显错误语法片段统一添加前缀：`【已归档-不可直接执行】`。
- 覆盖范围：千字文数据草稿、碰撞与模型混排草稿、音频草稿等高风险误用片段。
- 目标：降低复制误用概率，明确“仅存档、不直接落码”边界。

### I5 收尾（历史风险片段目录）

| 序号 | 片段类型 | 行号索引 | 说明 |
| --- | --- | --- | --- |
| 1 | 千字文 DataManager 混排草稿 | L509 | 含乱码符号与不可执行拼接语法 |
| 2 | 碰撞/挡板逻辑混排草稿 | L1251 | 含数学符号替换与拼接残段 |
| 3 | Paddle/Brick 混排草稿 | L1268 | 含非 ArkTS 语法与格式破损 |
| 4 | AudioUtils 混排草稿 | L1584 | 含异常符号与不可执行拼接 |
| 5 | 千字文加载混排草稿（二） | L1616 | 含错误 API 名与符号污染 |

- 快速检索关键字：`【已归档-不可直接执行】`。
