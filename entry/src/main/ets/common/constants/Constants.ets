export enum PropType {
  SplitBall,    // ☮: Split Ball (White)
  LifeUp,       // ♡: Life Up (Red)
  WidePaddle,   // ↔: Widen Paddle (White)
  SlowBall,     // Θ: Slow Ball (Blue)
  FastBall      // ⊕: Fast Ball (Red)
}

export class Constants {
  static readonly TOTAL_CHARS: number = 1100
  static readonly CHARS_PER_SENTENCE: number = 8
  static readonly CHARS_PER_LEVEL: number = 1
  
  // Game Physics
  static readonly BALL_RADIUS: number = 4
  static readonly BALL_SPEED: number = 200 // Base speed
  static readonly BALL_SLOW_SPEED: number = 150 // 50% speed
  static readonly BALL_FAST_SPEED: number = 450 // 150% speed
  
  static readonly PADDLE_WIDTH: number = 100
  static readonly PADDLE_WIDTH_WIDE: number = 150 // 150% width
  static readonly PADDLE_HEIGHT: number = 20
  static readonly PADDLE_Y_OFFSET: number = 70 // Moved up by 20px (50 -> 70)
  
  // Prop Config
  static readonly PROP_SIZE: number = 20
  static readonly PROP_SPEED: number = 150
  
  // Prop Quotas (Per Level)
  static readonly PROP_QUOTA_SPLIT: number = 10
  static readonly PROP_QUOTA_LIFE: number = 1
  static readonly PROP_QUOTA_WIDE: number = 1
  static readonly PROP_QUOTA_SLOW: number = 1
  static readonly PROP_QUOTA_FAST: number = 2
  static readonly TOTAL_PROPS_PER_LEVEL: number = 15
  
  // Grid Config
  static readonly BRICK_ROWS: number = 28
  static readonly BRICK_COLS: number = 18
  static readonly BRICK_GAP: number = 2
  
  static readonly PADDLE_BOUNCE_FACTOR: number = 1.2
  
  // UI
  static readonly PAGE_PADDING: number = 10
  static readonly INITIAL_LIVES: number = 3
  static readonly MAX_LIVES: number = 4
  static readonly MAX_TOTAL_BALLS: number = 24
  static readonly EFFECT_DURATION_WIDE_MS: number = 12000
  static readonly EFFECT_DURATION_SPEED_MS: number = 8000
}
