import { Constants } from '../common/constants/Constants';
import { Rect } from './Rect';

export class Brick implements Rect {
  x: number;
  y: number;
  width: number;
  height: number;
  char: string;
  isDestroyed: boolean = false;
  isIndestructible: boolean = false; // Gray bricks

  constructor(x: number, y: number, width: number, height: number, char: string, isIndestructible: boolean = false) {
    this.x = x;
    this.y = y;
    this.width = width;
    this.height = height;
    this.char = char;
    this.isIndestructible = isIndestructible;
  }

  draw(ctx: CanvasRenderingContext2D) {
    if (this.isDestroyed) return;
    if (this.isIndestructible) {
      ctx.fillStyle = '#6B7280';
      ctx.strokeStyle = '#9CA3AF';
    } else {
      ctx.fillStyle = '#7C3AED';
      ctx.strokeStyle = '#A78BFA';
    }
    ctx.lineWidth = 1;
    ctx.fillRect(this.x, this.y, this.width, this.height);
    ctx.strokeRect(this.x, this.y, this.width, this.height);
  }
}
