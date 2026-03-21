import { Ball } from '../model/Ball';
import { Paddle } from '../model/Paddle';
import { Brick } from '../model/Brick';
import { Prop } from '../model/Prop';
import { Rect } from '../model/Rect';
import { Constants, PropType } from '../common/constants/Constants';
import { ThousandCharDataManager, LevelCharData } from '../common/data/ThousandCharDataManager';
import { LevelGenerator } from '../common/utils/LevelGenerator';
import { AudioUtils } from '../common/utils/AudioUtils';
import displaySync from '@ohos.graphics.displaySync';

export class FloatingText {
  x: number = 0;
  y: number = 0;
  text: string = "";
  alpha: number = 1.0;
}

class LocalRankRecord {
  score: number = 0;
  level: number = 1;
  combo: number = 0;
  result: string = 'game_over';
  ts: number = 0;
}

export enum GameState {
  Idle = 'Idle',
  Running = 'Running',
  Paused = 'Paused',
  LevelUp = 'LevelUp',
  GameOver = 'GameOver'
}

export class GameViewModel {
  ball: Ball; // Primary Ball
  extraBalls: Ball[] = []; // Split balls
  paddle: Paddle;
  bricks: Brick[] = [];
  props: Prop[] = [];
  floatingTexts: FloatingText[] = [];
  context: CanvasRenderingContext2D | null = null;
  gameWidth: number = 0;
  gameHeight: number = 0;
  lastFrameTime: number = 0;
  state: GameState = GameState.Idle;
  score: number = 0;
  combo: number = 0; // Combo counter
  lastBrickHitTime: number = 0; // For combo timing
  lives: number = Constants.INITIAL_LIVES;
  currentLevelIndex: number = 0;
  private runBestCombo: number = 0;
  private paddleWideExpireAt: number = 0;
  private speedEffectExpireAt: number = 0;
  private speedEffectMultiplier: number = 1;
  
  private backDisplaySync: displaySync.DisplaySync | undefined = undefined;
  
  // Prop Pool for current level
  propPool: PropType[] = [];
  
  // Level Data
  currentSentence: string = "";
  currentChar: string = "";
  
  private dataManager: ThousandCharDataManager;
  private audioUtils: AudioUtils;

  constructor() {
    this.ball = new Ball(0, 0);
    this.paddle = new Paddle(0, 0);
    this.dataManager = ThousandCharDataManager.getInstance();
    this.audioUtils = AudioUtils.getInstance();
    
    try {
        this.backDisplaySync = displaySync.create();
        this.backDisplaySync.on("frame", (frameInfo) => {
            this.gameLoop(frameInfo.timestamp);
        });
    } catch (e) {
        console.error("DisplaySync not supported, fallback to setTimeout. " + e);
    }
  }

  get isRunning(): boolean {
    return this.state === GameState.Running;
  }

  get isPaused(): boolean {
    return this.state === GameState.Paused;
  }

  private transitionTo(nextState: GameState): void {
    this.state = nextState;
  }

  private stopLoop(): void {
    if (this.backDisplaySync) {
      this.backDisplaySync.stop();
    }
  }

  private startLoop(): void {
    if (this.backDisplaySync) {
      this.lastFrameTime = 0;
      this.backDisplaySync.start();
    } else {
      this.lastFrameTime = Date.now();
      this.gameLoopFallback();
    }
  }

  stopGame(): void {
    this.stopLoop();
    this.transitionTo(GameState.Idle);
  }

  initGame(width: number, height: number, context: CanvasRenderingContext2D) {
    this.gameWidth = width;
    this.gameHeight = height;
    this.context = context;
    
    // Initial reset with valid dimensions
    if (this.currentLevelIndex === 0 && this.bricks.length === 0) {
        this.resetLevel();
    }
  }
  
  async loadData(context: Object): Promise<void> {
     // This method should be called from UI to load the text file
  }
  
  initData(text: string) {
      this.dataManager.loadFromText(text);
      
      // Load saved state
      this.currentLevelIndex = AppStorage.get<number>('savedLevelIndex') || 0;
      this.score = AppStorage.get<number>('savedScore') || 0;
      this.lives = AppStorage.get<number>('savedLives') || Constants.INITIAL_LIVES;
      // If gameWidth is set, we can reset. Otherwise wait for initGame
      if (this.gameWidth > 0) {
          this.resetLevel();
      }
  }

  private persistProgress(): void {
      AppStorage.setOrCreate('savedLevelIndex', this.currentLevelIndex);
      AppStorage.setOrCreate('savedScore', this.score);
      AppStorage.setOrCreate('savedLives', this.lives);
  }

  private persistHighScoreIfNeeded(): void {
      const highScore = AppStorage.get<number>('highScore') || 0;
      if (this.score > highScore) {
          AppStorage.setOrCreate('highScore', this.score);
      }
  }

  private resetProgressToInitial(): void {
      this.currentLevelIndex = 0;
      this.score = 0;
      this.lives = Constants.INITIAL_LIVES;
      this.persistProgress();
  }

  private getCurrentLevelNumber(): number {
      return Math.max(1, this.currentLevelIndex + 1);
  }

  private updateMaxLevelReached(levelNumber: number): void {
      const current = AppStorage.get<number>('maxLevelReached') || 1;
      if (levelNumber > current) {
          AppStorage.setOrCreate('maxLevelReached', levelNumber);
      }
  }

  private updateBestComboIfNeeded(): void {
      const current = AppStorage.get<number>('bestCombo') || 0;
      if (this.runBestCombo > current) {
          AppStorage.setOrCreate('bestCombo', this.runBestCombo);
      }
  }

  private appendLocalRankRecord(result: string): void {
      const raw = AppStorage.get<string>('localRankRecords') || '[]';
      let list: LocalRankRecord[] = [];
      try {
          const parsed: LocalRankRecord[] = JSON.parse(raw) as LocalRankRecord[];
          if (Array.isArray(parsed)) {
              list = parsed;
          }
      } catch (e) {
          list = [];
      }
      const item = new LocalRankRecord();
      item.score = this.score;
      item.level = this.getCurrentLevelNumber();
      item.combo = this.runBestCombo;
      item.result = result;
      item.ts = Date.now();
      list.push(item);
      list.sort((a, b) => b.score - a.score || b.level - a.level || b.ts - a.ts);
      if (list.length > 50) {
          list = list.slice(0, 50);
      }
      AppStorage.setOrCreate('localRankRecords', JSON.stringify(list));
  }

  private recordRunEnd(result: string): void {
      const games = AppStorage.get<number>('totalGames') || 0;
      AppStorage.setOrCreate('totalGames', games + 1);
      if (result === 'victory') {
          const wins = AppStorage.get<number>('totalWins') || 0;
          AppStorage.setOrCreate('totalWins', wins + 1);
      }
      this.updateMaxLevelReached(this.getCurrentLevelNumber());
      this.updateBestComboIfNeeded();
      this.appendLocalRankRecord(result);
      this.runBestCombo = 0;
  }

  resetLevel() {
    // Ensure we have dimensions
    if (this.gameWidth === 0) return;
    
    // Clear Props and Balls
    this.props = [];
    this.extraBalls = [];
    this.floatingTexts = [];
    this.resetPaddleEffects();
    this.resetBallEffects();
    
    // Initialize Prop Pool
    this.initPropPool();

    // Reset positions
    this.paddle.reset(
        this.gameWidth / 2 - Constants.PADDLE_WIDTH / 2,
        this.gameHeight - Constants.PADDLE_Y_OFFSET
    );
    
    // Initial ball position: Center of paddle, right above it
    this.ball.reset(
        this.gameWidth / 2,
        this.paddle.y - this.ball.radius - 1 // Sitting on top of paddle
    );
    
    // Load Level Bricks
    const levelData: LevelCharData = this.dataManager.getLevelBricks(this.currentLevelIndex);
    this.currentSentence = levelData.sentence;
    if (levelData.bricks.length > 0) {
        this.currentChar = levelData.bricks[0]; // Since CHARS_PER_LEVEL is 1
        this.bricks = LevelGenerator.generateBricksForChar(this.currentChar, this.gameWidth, this.gameHeight, this.currentLevelIndex);
    } else {
        // Game Completed or Invalid
        this.currentChar = "完";
        this.bricks = [];
        this.transitionTo(GameState.Idle);
    }
    
    this.transitionTo(GameState.Idle);
    this.combo = 0;
    this.lastBrickHitTime = 0;
    this.drawEntities();
  }
  
  initPropPool() {
      this.propPool = [];
      // Fill pool according to quota
      for(let i=0; i<Constants.PROP_QUOTA_SPLIT; i++) this.propPool.push(PropType.SplitBall);
      for(let i=0; i<Constants.PROP_QUOTA_LIFE; i++) this.propPool.push(PropType.LifeUp);
      for(let i=0; i<Constants.PROP_QUOTA_WIDE; i++) this.propPool.push(PropType.WidePaddle);
      for(let i=0; i<Constants.PROP_QUOTA_SLOW; i++) this.propPool.push(PropType.SlowBall);
      for(let i=0; i<Constants.PROP_QUOTA_FAST; i++) this.propPool.push(PropType.FastBall);
      
      // Shuffle pool (Fisher-Yates)
      for (let i = this.propPool.length - 1; i > 0; i--) {
          const j = Math.floor(Math.random() * (i + 1));
          const temp = this.propPool[i];
          this.propPool[i] = this.propPool[j];
          this.propPool[j] = temp;
      }
  }

  startGame() {
    if (this.state === GameState.Running) return;
    
    if (this.state === GameState.Paused) {
        this.transitionTo(GameState.Running);
        this.startLoop();
        return;
    }
    
    // If stopped, start
    if (this.bricks.length === 0 && this.currentLevelIndex < Constants.TOTAL_CHARS) {
         this.resetLevel();
    }
    this.transitionTo(GameState.Running);
    this.ball.launch();
    this.startLoop();
  }
  
  togglePause() {
      if (this.state !== GameState.Running && this.state !== GameState.Paused) return;
      
      if (this.state === GameState.Paused) {
          this.transitionTo(GameState.Running);
          this.startLoop();
      } else {
          this.transitionTo(GameState.Paused);
          this.stopLoop();
      }
  }

  gameLoop(timestamp: number): void {
    if (!this.isRunning || this.isPaused) return; // Stop loop if paused
    
    // timestamp is in nanoseconds from displaySync
    const now = timestamp / 1000000; 
    if (this.lastFrameTime <= 0) {
      this.lastFrameTime = now;
      return;
    }
    let deltaTime = (now - this.lastFrameTime) / 1000;
    if (deltaTime <= 0 || deltaTime > 0.1) deltaTime = 0.016; // Cap delta time to prevent large jumps
    this.lastFrameTime = now;

    this.updatePhysics(deltaTime);
    this.drawEntities();
    
    // Win Condition Check
    if (this.checkWinCondition()) {
        this.levelUp();
    }
  }
  
  gameLoopFallback(): void {
    if (!this.isRunning || this.isPaused) return; // Stop loop if paused
    
    const now = Date.now();
    if (this.lastFrameTime <= 0) {
      this.lastFrameTime = now;
      setTimeout(() => this.gameLoopFallback(), 16);
      return;
    }
    let deltaTime = (now - this.lastFrameTime) / 1000;
    if (deltaTime <= 0 || deltaTime > 0.1) deltaTime = 0.016;
    this.lastFrameTime = now;

    this.updatePhysics(deltaTime);
    this.drawEntities();
    
    // Win Condition Check
    if (this.checkWinCondition()) {
        this.levelUp();
    }
    
    setTimeout(() => this.gameLoopFallback(), 16); 
  }
  
  checkWinCondition(): boolean {
      // Win if all destructible (green) bricks are destroyed
      // Indestructible (gray) bricks don't count
      return this.bricks.every(b => b.isDestroyed || b.isIndestructible);
  }
  
  async levelUp() {
      this.transitionTo(GameState.LevelUp);
      this.stopLoop();
      
      // Stop only sound effects (keep BGM)
      await this.audioUtils.stopSoundEffectsOnly();

      // Clear balls and props
      this.extraBalls = [];
      this.props = [];
      
      // Play win sound
      this.audioUtils.playSound('win_level.mp3');
      
      this.currentLevelIndex++;
      this.persistHighScoreIfNeeded();
      
      if (this.currentLevelIndex >= Constants.TOTAL_CHARS) {
          // Victory!
          // Handle Game Completion
          this.currentSentence = "恭喜通关！";
          this.currentChar = "胜";
          this.recordRunEnd('victory');
          this.resetProgressToInitial();
          this.transitionTo(GameState.Idle);
      } else {
          this.updateMaxLevelReached(this.getCurrentLevelNumber());
          this.updateBestComboIfNeeded();
          this.persistProgress();
          // Next Level
          // Delay slightly or wait for user input? 
          // For now, auto reset and wait for start
          this.resetLevel();
          // Optionally auto-start:
          // this.startGame();
      }
      this.drawEntities(); // Draw new level
  }

  private updateTimedEffects(nowMs: number): void {
    if (this.paddleWideExpireAt > 0 && nowMs >= this.paddleWideExpireAt) {
      this.paddle.width = Constants.PADDLE_WIDTH;
      this.paddleWideExpireAt = 0;
    }
    if (this.speedEffectExpireAt > 0 && nowMs >= this.speedEffectExpireAt) {
      this.speedEffectExpireAt = 0;
      this.speedEffectMultiplier = 1;
      this.changeBallSpeed(1);
    }
  }

  updatePhysics(deltaTime: number) {
    this.updateTimedEffects(Date.now());
    // Update all balls
    this.updateBallPhysics(this.ball, deltaTime);
    for (let i = this.extraBalls.length - 1; i >= 0; i--) {
        const b = this.extraBalls[i];
        this.updateBallPhysics(b, deltaTime);
        
        // Remove extra ball if it hits floor
        if (b.y - b.radius > this.gameHeight) {
            this.extraBalls.splice(i, 1);
        }
    }
    
    // Update Props
    for (let i = this.props.length - 1; i >= 0; i--) {
        const prop = this.props[i];
        prop.update(deltaTime);
        
        // Remove if out of screen
        if (prop.y > this.gameHeight) {
            this.props.splice(i, 1);
            continue;
        }
        
        // Check collision with paddle
        if (this.checkCollision(this.paddle, prop)) { 
             this.audioUtils.playSound('prop_collect.mp3');
             this.applyPropEffect(prop);
             let ft = new FloatingText();
             ft.x = prop.x;
             ft.y = prop.y;
             ft.text = "+Prop!";
             ft.alpha = 1.0;
             this.floatingTexts.push(ft);
             this.props.splice(i, 1);
        }
    }
    
    // Update floating texts
    for (let i = this.floatingTexts.length - 1; i >= 0; i--) {
        let ft = this.floatingTexts[i];
        ft.y -= 50 * deltaTime; // move up
        ft.alpha -= 1.0 * deltaTime; // fade out over 1s
        if (ft.alpha <= 0) {
            this.floatingTexts.splice(i, 1);
        }
    }
    
    // Floor collision (Life lost check for main ball)
    // If main ball dies but extra balls exist, maybe switch main to one of extra?
    // Or just lose life if main ball drops? Usually if *all* balls drop.
    // Let's implement: Lose life only if ALL balls are lost.
    
    let allBallsLost = true;
    if (this.ball.y - this.ball.radius <= this.gameHeight) {
        allBallsLost = false;
    }
    if (this.extraBalls.length > 0) {
        // If extra balls exist, we consider game continues as long as at least one is alive
        // But logic above removes extra balls when they drop.
        // So we just check if main ball is out AND extra balls list is empty.
        // However, if main ball drops, we should probably respawn it if extras are alive?
        // Or just treat main ball as just another ball.
        
        // Simpler logic: If main ball drops, try to swap with an extra ball
        if (this.ball.y - this.ball.radius > this.gameHeight) {
            if (this.extraBalls.length > 0) {
                // Swap main with first extra
                const newMain = this.extraBalls.pop();
                if (newMain) {
                    this.ball = newMain; // Replace reference (works if updatePhysics uses this.ball)
                    allBallsLost = false;
                }
            }
        }
    }

    if (allBallsLost) {
        this.combo = 0; // Reset combo
        this.lives--;
        this.persistProgress();
        this.stopLoop();
        if (this.lives <= 0) {
            this.transitionTo(GameState.GameOver);
            // Game Over logic
            this.audioUtils.playSound('game_over.mp3');
            this.currentSentence = "游戏结束";
            this.persistHighScoreIfNeeded();
            this.recordRunEnd('game_over');
            this.resetProgressToInitial();
            
            this.resetLevel();
        } else {
            this.transitionTo(GameState.Idle);
            this.audioUtils.playSound('lose_life.mp3');
            this.extraBalls = []; // Clear extras on reset
            // Reset ball to center of paddle
            this.ball.reset(this.gameWidth / 2, this.paddle.y - this.ball.radius - 1);
            this.resetPaddleEffects();
            this.resetBallEffects();
        }
        this.drawEntities(); // Redraw to show reset state
    }
  }
  
  updateBallPhysics(ball: Ball, deltaTime: number) {
      ball.update(deltaTime);
      
      // Wall collisions
      if (ball.x - ball.radius < 0 || ball.x + ball.radius > this.gameWidth) {
          ball.vx *= -1;
      }
      if (ball.y - ball.radius < 0) {
          ball.vy *= -1;
      }
      
      // Paddle collision
      if (this.checkCollision(ball, this.paddle)) {
          this.audioUtils.playSound('hit_paddle.mp3');
          // Advanced paddle collision
          const paddleCenter = this.paddle.x + this.paddle.width / 2;
          const hitPoint = ball.x - paddleCenter;
          const normalizedHit = hitPoint / (this.paddle.width / 2);
          const bounceAngle = normalizedHit * (Math.PI / 3);
          
          const speed = Math.sqrt(ball.vx * ball.vx + ball.vy * ball.vy);
          
          ball.vx = speed * Math.sin(bounceAngle);
          ball.vy = -Math.abs(speed * Math.cos(bounceAngle));
          
          ball.y = this.paddle.y - ball.radius - 1;
      }
      
      // Brick collision
      for (let brick of this.bricks) {
        if (!brick.isDestroyed && this.checkCollision(ball, brick)) {
            const ballCenterX = ball.x;
            const ballCenterY = ball.y;
            const brickCenterX = brick.x + brick.width / 2;
            const brickCenterY = brick.y + brick.height / 2;
            
            const dx = ballCenterX - brickCenterX;
            const dy = ballCenterY - brickCenterY;
            
            const width = (brick.width + ball.radius * 2) / 2;
            const height = (brick.height + ball.radius * 2) / 2;
            
            const crossWidth = width * dy;
            const crossHeight = height * dx;
            
            if (Math.abs(dx) <= width && Math.abs(dy) <= height) {
                 if (crossWidth > crossHeight) {
                    if (crossWidth > -crossHeight) {
                        ball.vy = Math.abs(ball.vy); // Bottom
                    } else {
                        ball.vx = -Math.abs(ball.vx); // Left
                    }
                 } else {
                    if (crossWidth > -crossHeight) {
                        ball.vx = Math.abs(ball.vx); // Right
                    } else {
                        ball.vy = -Math.abs(ball.vy); // Top
                    }
                 }
            }

            if (!brick.isIndestructible) {
                brick.isDestroyed = true;
                
                // Combo logic
                const now = Date.now();
                if (now - this.lastBrickHitTime < 2000) {
                    this.combo++;
                } else {
                    this.combo = 1;
                }
                if (this.combo > this.runBestCombo) {
                    this.runBestCombo = this.combo;
                }
                this.lastBrickHitTime = now;
                
                // Add score with combo multiplier
                const gainedScore = 10 * this.combo;
                this.score += gainedScore;
                
                let ft = new FloatingText();
                ft.x = brick.x + brick.width / 2;
                ft.y = brick.y + brick.height / 2;
                ft.text = `+${gainedScore}`;
                ft.alpha = 1.0;
                this.floatingTexts.push(ft);
                
                this.audioUtils.playSound('hit_brick.mp3');
                this.spawnProp(brick.x, brick.y);
            }
            break; // Handle one collision per frame per ball
        }
      }
  }

  checkCollision(obj1: Rect | Ball, obj2: Rect | Prop): boolean {
    // Check if obj1 is Ball (has radius)
    const ball = obj1 as Ball;
    if (ball.radius !== undefined) {
         const rect = obj2 as Rect;
         const closestX = Math.max(rect.x, Math.min(ball.x, rect.x + rect.width));
         const closestY = Math.max(rect.y, Math.min(ball.y, rect.y + rect.height));
         
         const dx = ball.x - closestX;
         const dy = ball.y - closestY;
         
         return (dx * dx + dy * dy) < (ball.radius * ball.radius);
    } else {
        // Rect vs Rect (Paddle vs Prop)
        const r1 = obj1 as Rect;
        const r2 = obj2 as Rect;
        return r1.x < r2.x + r2.width &&
               r1.x + r1.width > r2.x &&
               r1.y < r2.y + r2.height &&
               r1.y + r1.height > r2.y;
    }
  }

  spawnProp(x: number, y: number) {
      if (this.propPool.length > 0) {
          // Check random chance first? Or ensure all 15 drop?
          // Requirement: "随机掉落". "每关道具共15个".
          // Let's assume there is a chance to drop from pool.
          // Since there are many bricks (~1000 total blocks in grid, maybe ~300-400 valid?),
          // and only 15 props. Chance should be low or dynamic.
          // Let's use simple chance, but pull from pool.
          
          if (Math.random() < 0.05) { // 5% chance
             const propType = this.propPool.pop();
             if (propType !== undefined) {
                 this.props.push(new Prop(x, y, propType));
             }
          }
      }
  }
  
  changeBallSpeed(multiplier: number) {
      const applySpeed = (b: Ball) => {
          const currentSpeed = Math.sqrt(b.vx * b.vx + b.vy * b.vy);
          if (currentSpeed > 0) {
              const newSpeed = Constants.BALL_SPEED * multiplier; 
              // We use Base Speed * Multiplier to avoid stacking speed infinitely if multiple props caught
              // Or simple scalar. Let's use target speed for stability.
              
              // Maintain direction
              b.vx = (b.vx / currentSpeed) * newSpeed;
              b.vy = (b.vy / currentSpeed) * newSpeed;
          }
      };
      
      applySpeed(this.ball);
      this.extraBalls.forEach(applySpeed);
  }

  private activateWidePaddle(): void {
      this.paddle.width = Constants.PADDLE_WIDTH_WIDE;
      this.paddleWideExpireAt = Date.now() + Constants.EFFECT_DURATION_WIDE_MS;
  }

  private activateSpeedEffect(multiplier: number): void {
      this.speedEffectMultiplier = multiplier;
      this.speedEffectExpireAt = Date.now() + Constants.EFFECT_DURATION_SPEED_MS;
      this.changeBallSpeed(multiplier);
  }

  applyPropEffect(prop: Prop) {
      switch (prop.type) {
          case PropType.WidePaddle:
              this.activateWidePaddle();
              break;
          case PropType.SlowBall:
              this.activateSpeedEffect(0.5);
              break;
          case PropType.FastBall:
              this.activateSpeedEffect(1.5);
              break;
          case PropType.LifeUp:
              if (this.lives < Constants.MAX_LIVES) {
                  this.lives++;
              }
              break;
          case PropType.SplitBall:
              const ballsToSplit: Ball[] = [this.ball, ...this.extraBalls.slice(0, 2)];
              ballsToSplit.forEach((b: Ball): void => {
                  this.splitBall(b);
              });
              break;
      }
  }
  
  splitBall(sourceBall: Ball) {
      if (this.extraBalls.length + 1 >= Constants.MAX_TOTAL_BALLS) return;

      // Create 2 new balls
      for (let angleOffset of [Math.PI / 6, -Math.PI / 6]) { // 30 degrees
          if (this.extraBalls.length + 1 >= Constants.MAX_TOTAL_BALLS) break;
          
          const newBall = new Ball(sourceBall.x, sourceBall.y);
          
          // Calculate new velocity vector based on source ball
          // If ball is not moving (speed ~ 0), launch it upwards
          let speed = Math.sqrt(sourceBall.vx * sourceBall.vx + sourceBall.vy * sourceBall.vy);
          if (speed < 1) speed = Constants.BALL_SPEED; // Default speed if static
          
          const currentAngle = (sourceBall.vx === 0 && sourceBall.vy === 0) 
              ? -Math.PI / 2 // Upwards if static
              : Math.atan2(sourceBall.vy, sourceBall.vx);
              
          const newAngle = currentAngle + angleOffset;
          
          newBall.vx = speed * Math.cos(newAngle);
          newBall.vy = speed * Math.sin(newAngle);
          // newBall.isMoving = true; // Property does not exist in Ball class
          
          this.extraBalls.push(newBall);
      }
  }
  
  resetPaddleEffects() {
      this.paddle.width = Constants.PADDLE_WIDTH;
      this.paddleWideExpireAt = 0;
  }
  
  resetBallEffects() {
      this.speedEffectExpireAt = 0;
      this.speedEffectMultiplier = 1;
      this.changeBallSpeed(1);
  }

  drawEntities(): void {
    if (!this.context) return;
    const ctx = this.context;
    
    // Clear canvas
    ctx.clearRect(0, 0, this.gameWidth, this.gameHeight);
    
    this.ball.draw(ctx);
    for(let b of this.extraBalls) b.draw(ctx);
    
    this.paddle.draw(ctx);
    for (let brick of this.bricks) {
        brick.draw(ctx);
    }
    for (let prop of this.props) {
        prop.draw(ctx);
    }
    
    // Draw floating texts
    ctx.textAlign = 'center';
    ctx.font = 'bold 16px sans-serif';
    for (let ft of this.floatingTexts) {
        ctx.fillStyle = `rgba(255, 215, 0, ${ft.alpha})`; // Gold color
        ctx.fillText(ft.text, ft.x, ft.y);
    }
  }
  
  movePaddle(x: number): void {
    if (this.paddle && !this.isPaused) { // Only move if not paused
        this.paddle.move(x - this.paddle.width / 2, this.gameWidth);
        
        // If ball is waiting (not moving), move it with paddle
        if (!this.isRunning && this.ball.vx === 0 && this.ball.vy === 0) {
             this.ball.x = this.paddle.x + this.paddle.width / 2;
        }
    }
  }
}
