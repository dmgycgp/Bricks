import { Rect } from './Rect';
import { Constants, PropType } from '../common/constants/Constants';

export class Prop implements Rect {
  x: number;
  y: number;
  width: number;
  height: number;
  type: PropType;
  active: boolean = true;

  constructor(x: number, y: number, type: PropType) {
    this.x = x;
    this.y = y;
    this.width = Constants.PROP_SIZE;
    this.height = Constants.PROP_SIZE;
    this.type = type;
  }

  update(deltaTime: number) {
    if (!this.active) return;
    this.y += Constants.PROP_SPEED * deltaTime;
  }

  draw(ctx: CanvasRenderingContext2D) {
    if (!this.active) return;
    
    // Draw based on type
    // SplitBall: White, LifeUp: Red, WidePaddle: White, SlowBall: Blue, FastBall: Red
    let bgColor = '#FFFFFF';
    let symbol = '';
    
    switch (this.type) {
      case PropType.SplitBall:
        bgColor = '#FFFFFF';
        symbol = '☮';
        break;
      case PropType.LifeUp:
        bgColor = '#FF0000';
        symbol = '♡';
        break;
      case PropType.WidePaddle:
        bgColor = '#FFFFFF';
        symbol = '↔';
        break;
      case PropType.SlowBall:
        bgColor = '#0000FF';
        symbol = 'Θ';
        break;
      case PropType.FastBall:
        bgColor = '#FF0000';
        symbol = '⊕';
        break;
    }
    
    // Circle Background
    ctx.fillStyle = bgColor;
    ctx.beginPath();
    ctx.arc(this.x + this.width/2, this.y + this.height/2, this.width/2, 0, Math.PI * 2);
    ctx.fill();
    
    // Draw Symbol (Black for White BG, White for others)
    ctx.fillStyle = (bgColor === '#FFFFFF') ? '#000000' : '#FFFFFF';
    ctx.font = '16px sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(symbol, this.x + this.width/2, this.y + this.height/2);
  }
}
