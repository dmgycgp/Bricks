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

  build() {
    Stack() {
      Column() {
        // Top Info Bar (Glassmorphism)
        Column() {
          // Line 1: Sentence and Score
          Row() {
               Text() {
                   ForEach(this.currentSentence.split(''), (char: string) => {
                       Span(char)
                          .fontColor(char === this.currentChar ? '#FFFF00' : '#FFFFFF') // Highlight current char
                          .fontSize(24)
                          .fontWeight(char === this.currentChar ? FontWeight.Bold : FontWeight.Normal)
                   })
               }
               
               Blank()
               
               Column({ space: 4 }) {
                   Text("分数: " + this.score)
                      .fontColor(Color.White)
                      .fontSize(20)
                      .fontWeight(FontWeight.Bold)
                      
                  Text(this.combo > 1 ? `连击 x${this.combo}!` : ' ')
                     .fontColor(this.combo > 1 ? '#FFD700' : 'rgba(0,0,0,0)')
                     .fontSize(14)
                     .fontWeight(FontWeight.Bold)
                     .height(18)
               }
               .alignItems(HorizontalAlign.End)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 4 })
          
          // Line 2: Level Info and Lives
          Row() {
               Text(`第${this.currentLevelIndex + 1}关`)
                  .fontColor('#A855F7')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .margin({ right: 8 })
                  
              Text(`第${Math.floor(this.currentLevelIndex / 8) + 1}组 · 关卡进行中`)
                  .fontColor('rgba(255, 255, 255, 0.72)')
                  .fontSize(12)
              
              Blank()
              
              Row() {
                  // Life icons (Hearts)
                  Row() {
                      ForEach([1, 2, 3, 4], (index: number) => {
                          Text('❤️')
                              .fontSize(16)
                              .fontColor(this.lives >= index ? '#FF5252' : 'rgba(255, 255, 255, 0.2)')
                              .margin({ left: 4 })
                      })
                  }
              }
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 12 })
        }
        .width('100%')
        .backgroundColor('rgba(12, 14, 24, 0.72)')
        .backdropBlur(26)
        .border({ width: { bottom: 1 }, color: 'rgba(255, 255, 255, 0.1)' })
        .shadow({ radius: 12, color: 'rgba(0, 0, 0, 0.35)', offsetY: 3 })
        .zIndex(10)
  
        // Canvas
        Canvas(this.context)
          .width('100%')
          .layoutWeight(1)
          .backgroundImage($rawfile('background.png'))
          .backgroundImageSize(ImageSize.Cover)
          .onReady(() => {
            this.gameViewModel.initGame(this.context.width, this.context.height, this.context);
            this.context.fillStyle = '#FFFFFF';
            this.context.font = '30px sans-serif';
            this.context.textAlign = 'center';
            this.context.fillText("点击屏幕开始", this.context.width / 2, this.context.height / 2);
          })
          .onTouch((event: TouchEvent) => {
             if (event.type === TouchType.Down) {
                 if (!this.gameViewModel.isRunning) {
                    this.gameViewModel.startGame();
                    this.audioUtils.playBGM('bgm.mp3'); // 点击开始游戏时播放 BGM
                 }
             }
             if (event.type === TouchType.Move || event.type === TouchType.Down) {
               this.gameViewModel.movePaddle(event.touches[0].x);
             }
          })
      }
      .width('100%')
      .height('100%')
      
      // Pause Button (Top Right Overlay)
      Button({ type: ButtonType.Circle }) {
        Text(this.isPaused ? "▶" : "II")
          .fontSize(20)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .onClick(() => {
          this.gameViewModel.togglePause();
      })
      .width(46)
      .height(46)
      .backgroundColor('rgba(24, 24, 40, 0.55)')
      .backdropBlur(18)
      .position({ x: '83%', y: 82 })
      .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.28)', offsetY: 2 })
      .border({ width: 1, color: 'rgba(255, 255, 255, 0.25)' })

      // Pause Menu Overlay
      if (this.isPaused) {
          Column() {
              Column() {
                  Text("已暂停")
                      .fontSize(32)
                      .fontColor(Color.White)
                      .fontWeight(FontWeight.Bold)
                      .margin({ bottom: 30 })
                      .shadow({ radius: 10, color: '#A855F7', offsetY: 0 })
                  
                  Button("继续游戏")
                      .onClick(() => {
                          this.gameViewModel.togglePause();
                      })
                      .width(200)
                      .height(56)
                      .fontSize(20)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(Color.White)
                      .backgroundColor('#A855F7') // Purple
                      .borderRadius(28)
                      .shadow({ radius: 12, color: 'rgba(168, 85, 247, 0.4)', offsetY: 4 })
              }
              .width('80%')
              .padding(40)
              .backgroundColor('rgba(255, 255, 255, 0.1)')
              .backdropBlur(30)
              .borderRadius(24)
              .border({ width: 1, color: 'rgba(255, 255, 255, 0.2)' })
          }
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.6)')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .hitTestBehavior(HitTestMode.Transparent)
      }
    }
    .width('100%')
    .height('100%')
  }
}
