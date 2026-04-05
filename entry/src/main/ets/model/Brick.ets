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
      ctx.fillStyle = '#475569';
      ctx.strokeStyle = '#94A3B8';
    } else {
      ctx.fillStyle = '#38BDF8';
      ctx.strokeStyle = '#D8F5FF';
    }
    ctx.lineWidth = 1.2;
    ctx.fillRect(this.x, this.y, this.width, this.height);
    ctx.strokeRect(this.x, this.y, this.width, this.height);
  }
}
