import { Constants } from '../constants/Constants'

export interface LevelCharData {
  sentence: string
  bricks: string[]
}

export class ThousandCharDataManager {
  private static instance: ThousandCharDataManager | null = null
  private fullText: string = ''
  private sentences: string[] = []

  static getInstance(): ThousandCharDataManager {
    if (!ThousandCharDataManager.instance) {
      ThousandCharDataManager.instance = new ThousandCharDataManager()
    }
    return ThousandCharDataManager.instance
  }

  loadFromText(text: string): void {
    // Remove whitespace and standard punctuation (Chinese and English)
    // Punctuation includes: ，。！？、；：""''（）《》【】,.!?;:()[]{}
    this.fullText = text.replace(/[\s\u3000-\u303F\uFF00-\uFFEF\u2000-\u206F\u0021-\u002F\u003A-\u0040\u005B-\u0060\u007B-\u007E]+/g, '')
    this.sentences = []
    for (let i = 0; i < this.fullText.length; i += Constants.CHARS_PER_SENTENCE) {
      this.sentences.push(this.fullText.substring(i, i + Constants.CHARS_PER_SENTENCE))
    }
  }

  getLevelBricks(levelIndex: number): LevelCharData {
    if (!this.fullText || this.sentences.length === 0) {
      return { sentence: '', bricks: [] }
    }
    
    // Support looping for extra levels
    const effectiveIndex = levelIndex % this.fullText.length
    const startCharIndex = effectiveIndex * Constants.CHARS_PER_LEVEL
    
    const char = this.fullText.charAt(effectiveIndex)
    
    // Determine sentence
    let sentence = ''
    if (levelIndex >= this.fullText.length) {
        sentence = `挑战关 ${levelIndex - this.fullText.length + 1}`
    } else {
        const sentenceIndex = Math.floor(startCharIndex / Constants.CHARS_PER_SENTENCE)
        sentence = this.sentences[sentenceIndex] ?? `第${levelIndex + 1}关`
    }
    
    return { sentence, bricks: char ? [char] : [] }
  }
}
