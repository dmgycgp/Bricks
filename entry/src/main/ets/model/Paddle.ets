import { Constants } from '../common/constants/Constants';
import { Rect } from './Rect';

export class Paddle implements Rect {
  x: number;
  y: number;
  width: number;
  height: number;

  constructor(x: number, y: number) {
    this.x = x;
    this.y = y;
    this.width = Constants.PADDLE_WIDTH;
    this.height = Constants.PADDLE_HEIGHT;
  }

  move(x: number, gameWidth: number) {
    this.x = x;
    // Boundary check
    if (this.x < 0) this.x = 0;
    if (this.x + this.width > gameWidth) this.x = gameWidth - this.width;
  }

  draw(ctx: CanvasRenderingContext2D) {
    ctx.save();
    
    // Paddle Glow
    ctx.shadowColor = 'rgba(0, 255, 255, 0.8)';
    ctx.shadowBlur = 15;
    
    // Gradient
    const grad = ctx.createLinearGradient(this.x, this.y, this.x, this.y + this.height);
    grad.addColorStop(0, '#00FFFF'); // Cyan
    grad.addColorStop(1, '#008080'); // Dark Cyan
    
    ctx.fillStyle = grad;
    
    // Rounded rectangle for paddle
    const radius = this.height / 2;
    ctx.beginPath();
    ctx.moveTo(this.x + radius, this.y);
    ctx.lineTo(this.x + this.width - radius, this.y);
    ctx.arcTo(this.x + this.width, this.y, this.x + this.width, this.y + radius, radius);
    ctx.arcTo(this.x + this.width, this.y + this.height, this.x + this.width - radius, this.y + this.height, radius);
    ctx.lineTo(this.x + radius, this.y + this.height);
    ctx.arcTo(this.x, this.y + this.height, this.x, this.y + radius, radius);
    ctx.arcTo(this.x, this.y, this.x + radius, this.y, radius);
    ctx.closePath();
    ctx.fill();
    
    // Inner highlight
    ctx.shadowBlur = 0;
    ctx.strokeStyle = 'rgba(255, 255, 255, 0.5)';
    ctx.lineWidth = 1.5;
    ctx.stroke();

    ctx.restore();
  }
  
  reset(x: number, y: number) {
    this.x = x;
    this.y = y;
  }
}
