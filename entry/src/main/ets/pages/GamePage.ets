import { GameViewModel } from '../viewmodel/GameViewModel';
import { Constants } from '../common/constants/Constants';
import { AudioUtils } from '../common/utils/AudioUtils';
import common from '@ohos.app.ability.common';
import util from '@ohos.util';

@Entry
@Component
struct GamePage {
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private readonly surfaceColor: string = 'rgba(8, 14, 28, 0.88)';
  private readonly surfaceBorderColor: string = 'rgba(148, 163, 184, 0.18)';
  private readonly primaryTextColor: string = '#F8FAFC';
  private readonly secondaryTextColor: string = 'rgba(226, 232, 240, 0.72)';
  private readonly accentColor: string = '#67E8F9';
  private readonly highlightColor: string = '#FFD166';
  private readonly dangerColor: string = '#FB7185';
  
  @State score: number = 0;
  @State combo: number = 0;
  @State lives: number = Constants.INITIAL_LIVES;
  @State currentSentence: string = "";
  @State currentChar: string = "";
  @State currentLevelIndex: number = 0;
  @State isPaused: boolean = false;
  
  private gameViewModel: GameViewModel = new GameViewModel();
  private uiTimer: number = -1;
  private audioUtils: AudioUtils = AudioUtils.getInstance();

  async aboutToAppear() {
      // Load text data
      try {
          const context = getContext(this) as common.UIAbilityContext;
          const resourceManager = context.resourceManager;
          const content = await resourceManager.getRawFileContent("千字文.txt");
          const text = new util.TextDecoder("utf-8").decodeWithStream(content);
          this.gameViewModel.initData(text);
          this.syncUI();
          
          // Initialize AudioUtils
          this.audioUtils.init(context);
          // 移除 aboutToAppear 中的自动播放，改为点击开始后播放
          // this.audioUtils.playBGM('bgm.mp3'); 
      } catch (e) {
          console.error("Failed to load text: " + e);
          // Fallback if file load fails
          this.gameViewModel.initData("天地玄黄宇宙洪荒"); 
      }
      
      // Start UI sync timer
      this.uiTimer = setInterval(() => {
          this.syncUI();
      }, 200);
  }
  
  aboutToDisappear() {
      clearInterval(this.uiTimer);
      this.gameViewModel.stopGame();
      this.audioUtils.stopBGM();
  }
  
  syncUI() {
      if (this.score !== this.gameViewModel.score) this.score = this.gameViewModel.score;
      if (this.combo !== this.gameViewModel.combo) this.combo = this.gameViewModel.combo;
      if (this.lives !== this.gameViewModel.lives) this.lives = this.gameViewModel.lives;
      if (this.currentSentence !== this.gameViewModel.currentSentence) this.currentSentence = this.gameViewModel.currentSentence;
      if (this.currentChar !== this.gameViewModel.currentChar) this.currentChar = this.gameViewModel.currentChar;
      if (this.currentLevelIndex !== this.gameViewModel.currentLevelIndex) this.currentLevelIndex = this.gameViewModel.currentLevelIndex;
      if (this.isPaused !== this.gameViewModel.isPaused) this.isPaused = this.gameViewModel.isPaused;
  }

  @Builder PageBackdrop() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[0x07101F, 0.0], [0x0B1834, 0.45], [0x050812, 1.0]]
        })

      Image($rawfile('background.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.24)

      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(3, 8, 20, 0.72)')

      Column()
        .width(360)
        .height(360)
        .borderRadius(180)
        .linearGradient({
          angle: 135,
          colors: [[0x1D4ED8, 0.0], [0x0F172A, 1.0]]
        })
        .opacity(0.34)
        .shadow({ radius: 42, color: 'rgba(29, 78, 216, 0.28)' })
        .position({ x: '-12%', y: '18%' })

      Column()
        .width(340)
        .height(340)
        .borderRadius(170)
        .linearGradient({
          angle: 135,
          colors: [[0x7C3AED, 0.0], [0x111827, 1.0]]
        })
        .opacity(0.28)
        .shadow({ radius: 48, color: 'rgba(124, 58, 237, 0.24)' })
        .position({ x: '58%', y: '52%' })

      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[0x000000, 0.0], [0x04070F, 0.72], [0x02040A, 1.0]]
        })
        .opacity(0.84)
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Stack() {
      this.PageBackdrop()

      Column() {
        Column() {
          Row() {
               Text() {
                   ForEach(this.currentSentence.split(''), (char: string) => {
                       Span(char)
                          .fontColor(char === this.currentChar ? this.highlightColor : this.primaryTextColor)
                          .fontSize(23)
                          .fontWeight(char === this.currentChar ? FontWeight.Bold : FontWeight.Normal)
                   })
               }
               .maxLines(1)
               
               Blank()
               
               Column({ space: 4 }) {
                   Text('分数')
                      .fontColor(this.secondaryTextColor)
                      .fontSize(11)
                      .fontWeight(FontWeight.Medium)

                  Text(this.score.toString())
                      .fontColor(this.primaryTextColor)
                      .fontSize(22)
                      .fontWeight(FontWeight.Bold)
                      
                  Text(this.combo > 1 ? `连击 x${this.combo}!` : ' ')
                     .fontColor(this.combo > 1 ? this.accentColor : 'rgba(0,0,0,0)')
                     .fontSize(13)
                     .fontWeight(FontWeight.Bold)
                     .height(18)
               }
               .alignItems(HorizontalAlign.End)
               .padding({ left: 14, right: 14, top: 10, bottom: 10 })
               .backgroundColor('rgba(15, 23, 42, 0.72)')
               .borderRadius(18)
               .border({ width: 1, color: 'rgba(103, 232, 249, 0.14)' })
          }
          .width('100%')
          .padding({ left: 18, right: 18, top: 14, bottom: 8 })
          
          Row() {
              Text(`第${this.currentLevelIndex + 1}关`)
                  .fontColor(this.accentColor)
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor('rgba(14, 165, 233, 0.14)')
                  .borderRadius(999)
                  .border({ width: 1, color: 'rgba(103, 232, 249, 0.18)' })
                  .margin({ right: 10 })
                  
              Text(`第${Math.floor(this.currentLevelIndex / 8) + 1}组 · 关卡进行中`)
                  .fontColor(this.secondaryTextColor)
                  .fontSize(12)
              
              Blank()
              
              Row() {
                  Row() {
                      ForEach([1, 2, 3, 4], (index: number) => {
                          Text('❤️')
                              .fontSize(16)
                              .fontColor(this.lives >= index ? this.dangerColor : 'rgba(248, 250, 252, 0.18)')
                              .margin({ left: 4 })
                      })
                  }
              }
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })
              .backgroundColor('rgba(15, 23, 42, 0.52)')
              .borderRadius(999)
              .border({ width: 1, color: 'rgba(248, 250, 252, 0.08)' })
          }
          .width('100%')
          .padding({ left: 18, right: 18, bottom: 16 })
        }
        .width('100%')
        .linearGradient({
          angle: 180,
          colors: [[0x0D1529, 0.0], [0x091120, 1.0]]
        })
        .backgroundColor(this.surfaceColor)
        .backdropBlur(30)
        .border({ width: { bottom: 1 }, color: this.surfaceBorderColor })
        .shadow({ radius: 18, color: 'rgba(2, 6, 23, 0.46)', offsetY: 6 })
        .zIndex(10)
  
        Stack() {
          Canvas(this.context)
            .width('100%')
            .height('100%')
            .onReady(() => {
              this.gameViewModel.initGame(this.context.width, this.context.height, this.context);
              this.context.fillStyle = '#F8FAFC';
              this.context.font = '28px sans-serif';
              this.context.textAlign = 'center';
              this.context.fillText("点击屏幕开始", this.context.width / 2, this.context.height / 2);
            })
            .onTouch((event: TouchEvent) => {
               if (event.type === TouchType.Down) {
                   if (!this.gameViewModel.isRunning) {
                      this.gameViewModel.startGame();
                      this.audioUtils.playBGM('bgm.mp3');
                   }
               }
               if (event.type === TouchType.Move || event.type === TouchType.Down) {
                 this.gameViewModel.movePaddle(event.touches[0].x);
               }
            })

          Column()
            .width('100%')
            .height('100%')
            .linearGradient({
              angle: 180,
              colors: [[0x000000, 0.0], [0x030712, 0.54], [0x020617, 1.0]]
            })
            .opacity(0.32)
            .hitTestBehavior(HitTestMode.Transparent)
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      
      // Pause Button (Top Right Overlay)
      Button({ type: ButtonType.Circle }) {
        Text(this.isPaused ? "▶" : "II")
          .fontSize(20)
          .fontColor(this.primaryTextColor)
          .fontWeight(FontWeight.Bold)
      }
      .onClick(() => {
          this.gameViewModel.togglePause();
      })
      .width(46)
      .height(46)
      .backgroundColor('rgba(8, 14, 28, 0.72)')
      .backdropBlur(24)
      .position({ x: '83%', y: 82 })
      .shadow({ radius: 16, color: 'rgba(2, 6, 23, 0.32)', offsetY: 4 })
      .border({ width: 1, color: 'rgba(103, 232, 249, 0.22)' })

      if (this.isPaused) {
          Column() {
              Column() {
                  Text("已暂停")
                      .fontSize(32)
                      .fontColor(this.primaryTextColor)
                      .fontWeight(FontWeight.Bold)
                      .margin({ bottom: 30 })
                      .shadow({ radius: 12, color: 'rgba(103, 232, 249, 0.2)', offsetY: 0 })
                  
                  Button("继续游戏")
                      .onClick(() => {
                          this.gameViewModel.togglePause();
                      })
                      .width(200)
                      .height(56)
                      .fontSize(20)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#082032')
                      .backgroundColor(this.accentColor)
                      .borderRadius(28)
                      .shadow({ radius: 14, color: 'rgba(103, 232, 249, 0.36)', offsetY: 6 })
              }
              .width('80%')
              .padding(40)
              .backgroundColor('rgba(8, 14, 28, 0.82)')
              .backdropBlur(36)
              .borderRadius(24)
              .border({ width: 1, color: 'rgba(148, 163, 184, 0.16)' })
          }
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(2, 6, 23, 0.7)')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .hitTestBehavior(HitTestMode.Transparent)
      }
    }
    .width('100%')
    .height('100%')
  }
}
