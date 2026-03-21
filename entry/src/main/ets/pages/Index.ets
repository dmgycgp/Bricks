import router from '@ohos.router';

PersistentStorage.persistProp('savedLevelIndex', 0);
PersistentStorage.persistProp('savedScore', 0);
PersistentStorage.persistProp('highScore', 0);
PersistentStorage.persistProp('savedLives', 3);
PersistentStorage.persistProp('localRankRecords', '[]');
PersistentStorage.persistProp('totalGames', 0);
PersistentStorage.persistProp('totalWins', 0);
PersistentStorage.persistProp('maxLevelReached', 1);
PersistentStorage.persistProp('bestCombo', 0);

@Entry
@Component
struct Index {
  @State showResetDialog: boolean = false
  @StorageLink('savedLevelIndex') savedLevelIndex: number = 0;
  @StorageLink('highScore') highScore: number = 0;

  build() {
    Stack() {
      // Background Image
      Image($rawfile('background.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        
      // Dark Overlay for readability
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')

      Column() {
        // Logo Area
        Column() {
          Image($r('app.media.logo')) // Use app icon
            .width(100)
            .height(100)
            .borderRadius(24)
            .margin({ bottom: 20 })
            .shadow({ radius: 20, color: 'rgba(168, 85, 247, 0.5)', offsetY: 8 })

          Text('砖块千字文')
            .fontSize(34)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ bottom: 10 })
            .shadow({ radius: 10, color: 'rgba(0,0,0,0.5)', offsetY: 2 })
            
          Text('探索宇宙 · 传承文脉')
            .fontSize(15)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .letterSpacing(1.2)
        }
        .margin({ top: 72, bottom: 36 })

        Row() {
          Text(`进度 · 第 ${this.savedLevelIndex + 1} 关`)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#EDE9FE')
        }
        .padding({ left: 14, right: 14, top: 8, bottom: 8 })
        .backgroundColor('rgba(168, 85, 247, 0.25)')
        .borderRadius(999)
        .border({ width: 1, color: 'rgba(196, 181, 253, 0.45)' })
        .margin({ bottom: 24 })

        // Buttons
        Column({ space: 16 }) {
          this.MenuBtn('🎮', '开始游戏', true, () => {
            router.pushUrl({ url: 'pages/GamePage' })
          })

          this.MenuBtn('🏆', '排行榜', false, () => {
            router.pushUrl({ url: 'pages/RankPage' })
          })
          
          this.MenuBtn('⚙️', '游戏设置', false, () => {
            router.pushUrl({ url: 'pages/SettingsPage' })
          })

          this.MenuBtn('ℹ️', '关于游戏', false, () => {
            router.pushUrl({ url: 'pages/AboutPage' })
          })
          
          this.MenuBtn('🔄', '重置游戏', false, () => {
            AlertDialog.show({
              title: '⚠️ 确认重置？',
              message: '重置游戏将清除所有进度和数据，\n此操作无法撤销！',
              autoCancel: true,
              alignment: DialogAlignment.Center,
              primaryButton: {
                value: '取消',
                action: () => {},
                fontColor: '#2D3436',
                backgroundColor: '#F0F0F0'
              },
              secondaryButton: {
                value: '确认重置',
                action: () => {
                  AppStorage.setOrCreate('savedLevelIndex', 0);
                  AppStorage.setOrCreate('savedScore', 0);
                  AlertDialog.show({ message: '⚠️ 游戏已重置！\n所有进度和数据已被清除。' })
                },
                fontColor: '#FFFFFF',
                backgroundColor: '#FF7675'
              }
            })
          })
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 20, bottom: 20 })
        .backgroundColor('rgba(12, 14, 28, 0.38)')
        .borderRadius(24)
        .border({ width: 1, color: 'rgba(255, 255, 255, 0.12)' })
        .backdropBlur(28)
        .margin({ left: 20, right: 20 })

        // Stats Row
        Row() {
            this.StatItem('最高分', this.highScore.toString())
            Divider().vertical(true).height(30).color('rgba(255, 255, 255, 0.2)')
            this.StatItem('当前关卡', `第 ${this.savedLevelIndex + 1} 关`)
        }
        .width('88%')
        .margin({ top: 18 })
        .padding({ left: 18, right: 18, top: 14, bottom: 14 })
        .backgroundColor('rgba(255, 255, 255, 0.08)')
        .borderRadius(16)
        .border({ width: 1, color: 'rgba(255, 255, 255, 0.1)' })
        .backdropBlur(16)
        .justifyContent(FlexAlign.SpaceEvenly)

        Blank() 
        
        // Copyright/Version
        Text('v2.3.1')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.4)')
            .margin({ bottom: 20 })

      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder MenuBtn(icon: string, text: string, isPrimary: boolean, action: () => void) {
    Button() {
      Row() {
        Text(icon).fontSize(20).margin({ right: 10 })
        Text(text)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height(56)
    .backgroundColor(isPrimary ? 'rgba(139, 92, 246, 0.92)' : 'rgba(255, 255, 255, 0.12)')
    .type(ButtonType.Normal)
    .borderRadius(14)
    .backdropBlur(18)
    .shadow({ radius: 10, color: isPrimary ? 'rgba(124, 58, 237, 0.45)' : 'rgba(0, 0, 0, 0.16)', offsetY: 3 })
    .onClick(action)
    .border({ width: 1, color: isPrimary ? 'rgba(224, 231, 255, 0.55)' : 'rgba(255, 255, 255, 0.16)' })
  }

  @Builder StatItem(label: string, value: string) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(12)
        .fontColor('rgba(255, 255, 255, 0.6)')
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#A855F7')
    }
  }
}
