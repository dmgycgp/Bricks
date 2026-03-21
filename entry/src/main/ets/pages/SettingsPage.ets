import router from '@ohos.router';
import { AudioUtils } from '../common/utils/AudioUtils';

@Component
struct SettingItem {
  label: string = ''
  @BuilderParam content: () => void = this.emptyBuilder

  @Builder emptyBuilder() {}

  build() {
    Column() {
      Text(this.label)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ bottom: 10 })
        .width('100%')
      
      this.content()
    }
    .width('100%')
    .backgroundColor('rgba(12, 14, 28, 0.38)')
    .padding({ left: 18, right: 18, top: 16, bottom: 16 })
    .borderRadius(16)
    .backdropBlur(24)
    .border({ width: 1, color: 'rgba(255, 255, 255, 0.12)' })
    .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.18)', offsetY: 3 })
  }
}

@Entry
@Component
struct SettingsPage {
  @State soundValue: number = 70
  @State musicValue: number = 100
  @State quality: string = 'high'
  @State isLandscape: boolean = false
  @State isCloudSave: boolean = true
  
  private audioUtils: AudioUtils = AudioUtils.getInstance();

  build() {
    Stack() {
      // Background Image
      Image($rawfile('background.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        
      // Dark Overlay
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')

      Column() {
        Row() {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Text('←').fontSize(22).fontColor(Color.White).fontWeight(FontWeight.Bold)
          }
          .width(46)
          .height(46)
          .backgroundColor('rgba(24, 24, 40, 0.55)')
          .backdropBlur(18)
          .border({ width: 1, color: 'rgba(255, 255, 255, 0.25)' })
          .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.28)', offsetY: 2 })
          .onClick(() => {
            router.back()
          })
          
          Text('游戏设置')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          
          Row()
            .width(46)
            .height(46)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 18, bottom: 18 })
        .backgroundColor('rgba(12, 14, 24, 0.72)')
        .backdropBlur(26)
        .border({ width: { bottom: 1 }, color: 'rgba(255, 255, 255, 0.1)' })
        .shadow({ radius: 12, color: 'rgba(0, 0, 0, 0.35)', offsetY: 3 })

        Scroll() {
          Column({ space: 14 }) {
            SettingItem({ label: '🔊 音效' }) {
              Row({ space: 15 }) {
                Slider({ value: this.soundValue, min: 0, max: 100 })
                  .layoutWeight(1)
                  .trackColor('rgba(255, 255, 255, 0.2)')
                  .selectedColor('#A855F7')
                  .onChange((value: number) => {
                    this.soundValue = value
                    this.audioUtils.setSoundEnabled(value > 0)
                  })
                Text(`${Math.round(this.soundValue)}%`)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#C4B5FD')
                  .width(54)
                  .textAlign(TextAlign.End)
              }
            }

            SettingItem({ label: '🎵 背景音乐' }) {
              Row({ space: 15 }) {
                Slider({ value: this.musicValue, min: 0, max: 100 })
                  .layoutWeight(1)
                  .trackColor('rgba(255, 255, 255, 0.2)')
                  .selectedColor('#A855F7')
                  .onChange((value: number) => {
                    this.musicValue = value
                    this.audioUtils.setMusicEnabled(value > 0)
                  })
                Text(`${Math.round(this.musicValue)}%`)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#C4B5FD')
                  .width(54)
                  .textAlign(TextAlign.End)
              }
            }

            SettingItem({ label: '🌓 画面质量' }) {
              Row({ space: 15 }) {
                this.RadioOption('high', '高')
                this.RadioOption('medium', '中')
                this.RadioOption('low', '低')
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)
            }

            SettingItem({ label: '📱 横屏模式' }) {
              Toggle({ type: ToggleType.Switch, isOn: this.isLandscape })
                .selectedColor('#A855F7')
                .switchPointColor(Color.White)
                .onChange((isOn: boolean) => {
                  this.isLandscape = isOn
                })
            }

            SettingItem({ label: '💾 云存档' }) {
              Column() {
                Toggle({ type: ToggleType.Switch, isOn: this.isCloudSave })
                  .selectedColor('#A855F7')
                  .switchPointColor(Color.White)
                  .onChange((isOn: boolean) => {
                    this.isCloudSave = isOn
                  })
                Text('需登录账号才能使用')
                  .fontSize(12)
                  .fontColor('rgba(255, 255, 255, 0.6)')
                  .margin({ top: 8 })
              }
              .alignItems(HorizontalAlign.Start)
            }

          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 22 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder RadioOption(value: string, label: string) {
    Row() {
      Text(label)
        .fontColor(Color.White)
        .fontWeight(FontWeight.Medium)
    }
    .padding({ left: 16, right: 16, top: 9, bottom: 9 })
    .backgroundColor(this.quality === value ? 'rgba(139, 92, 246, 0.9)' : 'rgba(255, 255, 255, 0.12)')
    .borderRadius(12)
    .border({ width: 1, color: this.quality === value ? 'rgba(224, 231, 255, 0.55)' : 'rgba(255, 255, 255, 0.16)' })
    .onClick(() => {
      this.quality = value
    })
  }
}
