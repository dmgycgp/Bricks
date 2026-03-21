import router from '@ohos.router';

class LocalRankRecord {
  score: number = 0
  level: number = 1
  combo: number = 0
  result: string = 'game_over'
  ts: number = 0
}

class RankItemData {
  rank: number = 0
  name: string = ''
  score: number = 0
  level: number = 1
  combo: number = 0
  result: string = 'game_over'
}

@Entry
@Component
struct RankPage {
  @State currentTab: number = 0
  @State rankList: RankItemData[] = []
  @State totalGames: number = 0
  @State totalWins: number = 0
  @State highScore: number = 0
  @State maxLevelReached: number = 1
  @State bestCombo: number = 0
  private tabs: string[] = ['最高分', '最高关卡', '最近记录']

  aboutToAppear() {
    this.loadLocalStats()
  }

  private loadLocalStats() {
    this.totalGames = AppStorage.get<number>('totalGames') || 0
    this.totalWins = AppStorage.get<number>('totalWins') || 0
    this.highScore = AppStorage.get<number>('highScore') || 0
    this.maxLevelReached = AppStorage.get<number>('maxLevelReached') || 1
    this.bestCombo = AppStorage.get<number>('bestCombo') || 0

    const raw = AppStorage.get<string>('localRankRecords') || '[]'
    let records: LocalRankRecord[] = []
    try {
      const parsed: LocalRankRecord[] = JSON.parse(raw) as LocalRankRecord[]
      if (Array.isArray(parsed)) {
        records = parsed as LocalRankRecord[]
      }
    } catch (e) {
      records = []
    }

    const base: RankItemData[] = []
    for (let i = 0; i < records.length; i++) {
      const r = records[i]
      const item = new RankItemData()
      item.rank = i + 1
      item.name = i === 0 ? '你 👤' : `本机玩家 ${i + 1}`
      item.score = r.score || 0
      item.level = r.level || 1
      item.combo = r.combo || 0
      item.result = r.result || 'game_over'
      base.push(item)
    }

    const byScore: RankItemData[] = base.slice()
    byScore.sort((a: RankItemData, b: RankItemData) => {
      return b.score - a.score || b.level - a.level
    })
    for (let i = 0; i < byScore.length; i++) {
      byScore[i].rank = i + 1
    }

    const byLevel: RankItemData[] = base.slice()
    byLevel.sort((a: RankItemData, b: RankItemData) => {
      return b.level - a.level || b.score - a.score
    })
    for (let i = 0; i < byLevel.length; i++) {
      byLevel[i].rank = i + 1
    }

    const byRecent: RankItemData[] = base.slice()

    if (this.currentTab === 0) {
      this.rankList = byScore.slice(0, 20)
    } else if (this.currentTab === 1) {
      this.rankList = byLevel.slice(0, 20)
    } else {
      this.rankList = byRecent.slice(0, 20)
    }
  }

  private getResultText(result: string): string {
    return result === 'victory' ? '通关' : '失败'
  }

  private getWinRateText(): string {
    if (this.totalGames <= 0) {
      return '0%'
    }
    return `${Math.round((this.totalWins / this.totalGames) * 100)}%`
  }

  build() {
    Stack() {
      Image($rawfile('background.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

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

          Text('本地排行榜')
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

        Row({ space: 15 }) {
          ForEach(this.tabs, (item: string, index: number) => {
            Text(item)
              .padding({ left: 18, right: 18, top: 9, bottom: 9 })
              .borderRadius(12)
              .backgroundColor(this.currentTab === index ? 'rgba(139, 92, 246, 0.92)' : 'rgba(255, 255, 255, 0.12)')
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
              .onClick(() => {
                this.currentTab = index
                this.loadLocalStats()
              })
              .animation({ duration: 280, curve: Curve.EaseOut })
              .backdropBlur(16)
              .border({ width: 1, color: this.currentTab === index ? 'rgba(224, 231, 255, 0.55)' : 'rgba(255, 255, 255, 0.16)' })
          })
        }
        .margin({ top: 16, bottom: 14 })

        if (this.rankList.length <= 0) {
          Column() {
            Text('暂无本地战绩')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ bottom: 8 })
            Text('先去游戏里打一局，战绩会自动进入本地排行榜')
              .fontSize(13)
              .fontColor('rgba(255,255,255,0.7)')
          }
          .width('92%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .backgroundColor('rgba(12, 14, 28, 0.38)')
          .borderRadius(16)
          .backdropBlur(24)
          .border({ width: 1, color: 'rgba(255, 255, 255, 0.12)' })
        } else {
          List() {
            ForEach(this.rankList, (item: RankItemData) => {
              ListItem() {
                this.RankItem(item)
              }
            })
          }
          .width('92%')
          .layoutWeight(1)
          .backgroundColor('rgba(12, 14, 28, 0.38)')
          .borderRadius(16)
          .backdropBlur(24)
          .border({ width: 1, color: 'rgba(255, 255, 255, 0.12)' })
          .padding({ top: 10, bottom: 10 })
        }

        Column({ space: 8 }) {
          Row() {
            Text(`局数 ${this.totalGames}`)
              .fontSize(13)
              .fontColor('rgba(255,255,255,0.88)')
            Blank()
            Text(`胜率 ${this.getWinRateText()}`)
              .fontSize(13)
              .fontColor('rgba(255,255,255,0.88)')
          }
          .width('100%')

          Row() {
            Text(`最高分 ${this.highScore}`)
              .fontSize(13)
              .fontColor('rgba(255,255,255,0.88)')
            Blank()
            Text(`最高关卡 第${this.maxLevelReached}关`)
              .fontSize(13)
              .fontColor('rgba(255,255,255,0.88)')
          }
          .width('100%')

          Text(`最佳连击 x${this.bestCombo}`)
            .fontSize(13)
            .fontColor('rgba(255,255,255,0.88)')
            .width('100%')
        }
        .width('92%')
        .padding({ left: 20, right: 20, top: 14, bottom: 14 })
        .margin({ top: 14, bottom: 18 })
        .borderRadius(16)
        .linearGradient({
          angle: 135,
          colors: [[0x6C5CE7, 0.0], [0xA29BFE, 1.0]]
        })
        .shadow({ radius: 12, color: 'rgba(108, 92, 231, 0.3)', offsetY: 4 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder RankItem(item: RankItemData) {
    Row() {
      Row() {
        Text(item.rank.toString())
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(item.rank <= 3 ? Color.White : '#E2E8F0')
      }
      .width(36)
      .height(36)
      .borderRadius(18)
      .justifyContent(FlexAlign.Center)
      .margin({ right: 15 })
      .backgroundColor(item.rank <= 3 ? '#7C3AED' : 'rgba(255, 255, 255, 0.1)')

      Column() {
        Text(item.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(item.rank === 1 ? '#DDD6FE' : Color.White)
          .margin({ bottom: 4 })
        Text(`分数 ${item.score} · 第${item.level}关 · 连击x${item.combo} · ${this.getResultText(item.result)}`)
          .fontSize(13)
          .fontColor('rgba(255, 255, 255, 0.7)')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 14, bottom: 14 })
    .border({ width: { bottom: 1 }, color: 'rgba(255, 255, 255, 0.08)' })
  }
}
