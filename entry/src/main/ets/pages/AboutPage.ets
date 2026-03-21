import router from '@ohos.router';
import { AudioUtils } from '../common/utils/AudioUtils';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct AboutPage {
  private audioUtils: AudioUtils = AudioUtils.getInstance();

  aboutToAppear() {
      // Initialize AudioUtils if not already initialized (though it likely is from main page, safer to ensure context)
      const context = getContext(this) as common.UIAbilityContext;
      this.audioUtils.init(context);
      
      // Play 千字文.mp3
      this.audioUtils.playBGM('千字文.mp3');
  }

  aboutToDisappear() {
      // Stop playback when leaving page
      this.audioUtils.stopBGM();
  }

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
          
          Text('关于游戏')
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
          Column() {
            Column() {
              Image($r('app.media.logo'))
                .width(80)
                .height(80)
                .borderRadius(20)
                .margin({ bottom: 20 })
                .shadow({ radius: 12, color: 'rgba(168, 85, 247, 0.5)', offsetY: 4 })

              Text('砖块千字文 v2.3.1')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
                .margin({ bottom: 15 })

              Text('✨ 以砖为媒，传承千年文脉')
                .fontSize(16)
                .fontColor('rgba(255, 255, 255, 0.8)')
                .margin({ bottom: 15 })
                .textAlign(TextAlign.Center)

              Column() {
                Text('📖 游戏简介')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                  .margin({ bottom: 12 })
                  .alignSelf(ItemAlign.Start)

                Text('《千字文》乃南朝梁代周兴嗣奉皇命编纂的千古奇文，全文千字无一重复，四字成句，对仗工整，韵律铿锵。自梁武帝时期（502—549年）问世以来，它被誉为“中国蒙学书之祖”，千余年来作为启蒙经典，滋养了无数华夏学子。')
                  .fontSize(14)
                  .fontColor('rgba(255, 255, 255, 0.7)')
                  .lineHeight(24)
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 15 })

                Text('🧱 一字一砖：每一块砖镌刻《千字文》中一字，击碎即识一字\n📜 韵律关卡：砖块排列暗合原文四字句式，通关自然习得“天地玄黄，宇宙洪荒”等经典\n📖 边玩边学：内置全文注解、拼音与释义，轻松掌握天文、地理、历史、伦理等传统文化精髓\n✅ 完整覆盖：1000个不重复汉字全覆盖，夯实汉字识读根基')
                  .fontSize(14)
                  .fontColor('rgba(255, 255, 255, 0.7)')
                  .lineHeight(24)
                  .alignSelf(ItemAlign.Start)
              }
              .width('100%')
              .margin({ top: 15, bottom: 25 })
              .backgroundColor('rgba(255, 255, 255, 0.08)')
              .padding(15)
              .borderRadius(12)
              .border({ width: 1, color: 'rgba(255, 255, 255, 0.14)' })

              Text('寓教于乐，古今相融。在指尖跃动间，让千年文脉焕发新生——这不仅是一场游戏，更是一次穿越1500年文化长河的奇妙旅程。')
                 .fontSize(14)
                 .fontColor('#A855F7')
                 .fontStyle(FontStyle.Italic)
                 .textAlign(TextAlign.Center)
                 .margin({ bottom: 20 })

              Column() {
                Text('👥 制作团队')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                  .margin({ bottom: 12 })
                  .alignSelf(ItemAlign.Start)

                Text('• 主程序：Eric Chen\n• 美术设计：Eric Chen\n• 音效：Eric Chen')
                  .fontSize(14)
                  .fontColor('rgba(255, 255, 255, 0.6)')
                  .lineHeight(24)
                  .alignSelf(ItemAlign.Start)
              }
              .width('100%')
              .margin({ top: 25, bottom: 25 })

              Column() {
                Text('⭐⭐⭐⭐⭐')
                  .fontSize(32)
                  .fontColor('#FFD700')
                  .margin({ bottom: 10 })
                Text('4.9分 (基于12,345个评价)')
                  .fontSize(16)
                  .fontColor('rgba(255, 255, 255, 0.6)')
              }
              .margin({ bottom: 25 })

              Row() {
                this.LinkBtn('🌐', '官网')
                this.LinkBtn('💬', '社区')
                this.LinkBtn('🔒', '隐私')
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceAround)
              .border({ width: { top: 1 }, color: 'rgba(255, 255, 255, 0.14)' })
              .padding({ top: 20 })

            }
            .width('92%')
            .backgroundColor('rgba(12, 14, 28, 0.38)')
            .backdropBlur(24)
            .padding({ left: 24, right: 24, top: 24, bottom: 24 })
            .borderRadius(16)
            .border({ width: 1, color: 'rgba(255, 255, 255, 0.12)' })
            .shadow({ radius: 10, color: 'rgba(0, 0, 0, 0.18)', offsetY: 3 })
          }
          .width('100%')
          .padding({ top: 16, bottom: 20 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder LinkBtn(icon: string, text: string) {
    Column({ space: 8 }) {
      Text(icon).fontSize(24)
      Text(text).fontSize(12).fontColor('rgba(255, 255, 255, 0.6)')
    }
  }
}
