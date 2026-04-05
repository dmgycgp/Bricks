import { Constants } from '../common/constants/Constants';

export class Ball {
  x: number;
  y: number;
  radius: number;
  vx: number;
  vy: number;
  speed: number;

  constructor(x: number, y: number) {
    this.x = x;
    this.y = y;
    this.radius = Constants.BALL_RADIUS;
    this.speed = Constants.BALL_SPEED;
    this.vx = 0;
    this.vy = 0;
  }

  reset(x: number, y: number) {
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
  }

  launch() {
    this.vx = this.speed * (Math.random() > 0.5 ? 1 : -1);
    this.vy = -this.speed;
  }

  update(deltaTime: number) {
    this.x += this.vx * deltaTime;
    this.y += this.vy * deltaTime;
  }

  draw(ctx: CanvasRenderingContext2D) {
    ctx.save();
    
    // Ball Glow
    ctx.shadowColor = 'rgba(255, 209, 102, 0.88)';
    ctx.shadowBlur = 12;

    // Ball Gradient
    const grad = ctx.createRadialGradient(this.x - this.radius/3, this.y - this.radius/3, this.radius/4, this.x, this.y, this.radius);
    grad.addColorStop(0, '#FFF7ED');
    grad.addColorStop(1, '#FFD166');
    
    ctx.beginPath();
    ctx.arc(this.x, this.y, this.radius, 0, Math.PI * 2);
    ctx.fillStyle = grad;
    ctx.fill();
    ctx.closePath();
    
    ctx.restore();
  }
}
