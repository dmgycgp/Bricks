import { Brick } from '../../model/Brick';
import { Constants } from '../constants/Constants';

export class LevelGenerator {
  static generateBricksForChar(char: string, gameWidth: number, gameHeight: number, levelIndex: number = 0): Brick[] {
    // Layout Calculation
    const cols = Constants.BRICK_COLS;
    const rows = Constants.BRICK_ROWS;
    const gap = Constants.BRICK_GAP;
    
    // Determine available width (considering padding)
    const availableWidth = gameWidth - (Constants.PAGE_PADDING * 2);
    
    // Calculate brick width
    // availableWidth = cols * brickWidth + (cols - 1) * gap
    // brickWidth = (availableWidth - (cols - 1) * gap) / cols
    const brickWidth = (availableWidth - (cols - 1) * gap) / cols;
    
    // Calculate brick height (try to keep aspect ratio or fit in a percentage of screen height)
    const brickHeight = brickWidth * 0.6; // 0.6 aspect ratio
    
    // Seed includes levelIndex to ensure repeated characters have different layouts
    const seed = char.charCodeAt(0) + levelIndex * 13;
    
    let bricks: Brick[] = [];
    let grid: number[][] = []; // 1: Gray, 0: Green, -1: Empty
    
    for (let r = 0; r < rows; r++) {
      let row: number[] = [];
      for (let c = 0; c < cols; c++) {
        // Simple shape logic: Border is usually Green, Center might be Gray
        // Use a pseudo-random function to determine brick type
        // 50% chance of brick, 10% chance of gray if brick exists
        
        // Enhance random logic to form characters (simulated)
        // Ideally we would use a font engine to get pixel data
        // For now, using sine wave interference to create patterns
        const val = Math.sin(seed * (r + 1) * 0.5) * Math.cos(seed * (c + 1) * 0.5);
        
        let type = -1; // Empty
        
        // Thresholds for "Ink"
        if (Math.abs(val) > 0.55) {
            type = 0; // Green
            if (Math.abs(val) > 0.9) {
                type = 1; // Gray
            }
        }
        
        // Ensure borders are not empty to frame the "paper" if desired?
        // Or just let it be random.
        
        row.push(type);
      }
      grid.push(row);
    }
    
    const startY = 60; // Top offset for header
    
    for (let r = 0; r < rows; r++) {
      for (let c = 0; c < cols; c++) {
        const type = grid[r][c];
        if (type === -1) continue;
        
        const isGray = type === 1;
        const x = Constants.PAGE_PADDING + c * (brickWidth + gap);
        const y = startY + r * (brickHeight + gap);
        
        const brick = new Brick(x, y, brickWidth, brickHeight, char, isGray);
        bricks.push(brick);
      }
    }
    
    return bricks;
  }
}
