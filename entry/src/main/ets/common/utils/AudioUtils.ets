import media from '@ohos.multimedia.media';
import common from '@ohos.app.ability.common';
import fs from '@ohos.file.fs';
import audio from '@ohos.multimedia.audio';

export class AudioUtils {
  private static instance: AudioUtils;
  private context: common.UIAbilityContext | null = null;
  private bgmPlayer: media.AVPlayer | null = null;
  private currentBgmFile: string = "";
  private soundPlayers: Map<string, media.AVPlayer> = new Map();
  private isBgmPlaying: boolean = false;
  private isSoundEnabled: boolean = true;
  private isMusicEnabled: boolean = true;
  private audioSessionManager: audio.AudioSessionManager | null = null;
  private audioStrategy: audio.AudioSessionStrategy;

  private constructor() {
    // 初始化音频策略 - 允许与其他应用混播
    this.audioStrategy = {
      concurrencyMode: audio.AudioConcurrencyMode.CONCURRENCY_MIX_WITH_OTHERS
    };
  }

  public static getInstance(): AudioUtils {
    if (!AudioUtils.instance) {
      AudioUtils.instance = new AudioUtils();
    }
    return AudioUtils.instance;
  }

  public async init(context: common.UIAbilityContext) {
    this.context = context;
    
    // 初始化音频会话管理器
    await this.initAudioSession();
  }

  private async initAudioSession(): Promise<void> {
    try {
      const audioManager = audio.getAudioManager();
      this.audioSessionManager = audioManager.getSessionManager();
      
      if (this.audioSessionManager) {
        await this.audioSessionManager.activateAudioSession(this.audioStrategy);
        console.info('Audio session activated successfully');
      }
    } catch (error) {
      console.error('Failed to initialize audio session:', error);
    }
  }

  private async deactivateAudioSession(): Promise<void> {
    try {
      if (this.audioSessionManager) {
        await this.audioSessionManager.deactivateAudioSession();
        console.info('Audio session deactivated');
      }
    } catch (error) {
      console.error('Failed to deactivate audio session:', error);
    }
  }

  public async playBGM(filename: string) {
    if (!this.context || !this.isMusicEnabled) return;
    
    // 检查设备音量状态
    if (!await this.checkAudioOutput()) {
      console.warn('Audio output not available, skipping BGM playback');
      return;
    }

    // Switch track if requested filename is different
    if (this.bgmPlayer && this.currentBgmFile !== filename) {
        await this.stopBGM();
        await this.bgmPlayer.release();
        this.bgmPlayer = null;
        this.isBgmPlaying = false;
    }

    if (this.bgmPlayer) {
      if (this.isBgmPlaying) return; // Already playing
      await this.bgmPlayer.play();
      this.isBgmPlaying = true;
      return;
    }

    try {
      this.currentBgmFile = filename;
      this.bgmPlayer = await media.createAVPlayer();
      
      // 设置音频中断监听
      this.setupAudioInterruptListener(this.bgmPlayer);
      
      const fileDescriptor = await this.context.resourceManager.getRawFd(filename);
      this.bgmPlayer.fdSrc = {
        fd: fileDescriptor.fd,
        offset: fileDescriptor.offset,
        length: fileDescriptor.length
      };
      
      this.bgmPlayer.on('stateChange', async (state: media.AVPlayerState, reason: media.StateChangeReason) => {
        console.info(`BGM state change: ${state}, reason: ${reason}`);
        if (state === 'initialized') {
          await this.bgmPlayer?.prepare();
        } else if (state === 'prepared') {
          console.info('BGM prepared, starting play');
          this.bgmPlayer!.loop = true; // Loop BGM
          await this.bgmPlayer?.play();
          this.isBgmPlaying = true;
        } else if (state === 'error') {
          console.error('BGM error state');
          await this.handlePlaybackError('BGM', filename);
        }
      });
      
      this.bgmPlayer.on('error', (err: Error) => {
         console.error(`BGM player error: ${JSON.stringify(err)}`);
         this.handlePlaybackError('BGM', filename);
      });
    } catch (error) {
      console.error(`Failed to play BGM ${filename}:`, error);
      await this.handlePlaybackError('BGM', filename);
    }
  }

  public async stopBGM() {
    if (this.bgmPlayer && this.isBgmPlaying) {
      await this.bgmPlayer.pause();
      this.isBgmPlaying = false;
    }
  }

  public async stopSoundEffectsOnly() {
    // Stop all active sound effects, but KEEP BGM playing
    this.soundPlayers.forEach(async (player) => {
      try {
        await player.stop();
        await player.release();
      } catch (e) {
        console.error('Error stopping sound player:', e);
      }
    });
    this.soundPlayers.clear();
  }

  public async stopAllSounds() {
    // Stop BGM
    await this.stopBGM();

    // Stop all active sound effects
    this.soundPlayers.forEach(async (player) => {
      try {
        await player.stop();
        await player.release();
      } catch (e) {
        console.error('Error stopping sound player:', e);
      }
    });
    this.soundPlayers.clear();
  }

  public async playSound(filename: string) {
    if (!this.context || !this.isSoundEnabled) return;

    // 检查设备音量状态
    if (!await this.checkAudioOutput()) {
      console.warn('Audio output not available, skipping sound playback');
      return;
    }

    try {
      const player = await media.createAVPlayer();
      const playerId = Date.now().toString() + Math.random().toString();
      this.soundPlayers.set(playerId, player);
      
      // 设置音频中断监听
      this.setupAudioInterruptListener(player);
      
      const fileDescriptor = await this.context.resourceManager.getRawFd(filename);
      player.fdSrc = {
        fd: fileDescriptor.fd,
        offset: fileDescriptor.offset,
        length: fileDescriptor.length
      };

      player.on('stateChange', async (state: media.AVPlayerState, reason: media.StateChangeReason) => {
        console.info(`Sound ${filename} state change: ${state}`);
        if (state === 'initialized') {
          await player.prepare();
        } else if (state === 'prepared') {
          await player.play();
        } else if (state === 'completed') {
          await player.release();
          this.soundPlayers.delete(playerId);
        } else if (state === 'error') {
            console.error(`Sound ${filename} error state`);
            await this.handlePlaybackError('Sound', filename);
            await player.release();
            this.soundPlayers.delete(playerId);
        }
      });
      
      player.on('error', (err: Error) => {
         console.error(`Sound ${filename} player error: ${JSON.stringify(err)}`);
         this.handlePlaybackError('Sound', filename);
         player.release();
         this.soundPlayers.delete(playerId);
      });
      
    } catch (error) {
      console.error(`Failed to play sound ${filename}:`, error);
      await this.handlePlaybackError('Sound', filename);
    }
  }

  public async stopAll() {
    await this.stopBGM();
    
    // Stop all active sound effects
    this.soundPlayers.forEach(async (player) => {
      try {
        await player.stop();
        await player.release();
      } catch (e) {
        console.error('Error stopping sound player:', e);
      }
    });
    this.soundPlayers.clear();
  }

  private setupAudioInterruptListener(player: media.AVPlayer): void {
    player.on('audioInterrupt', (interruptEvent: audio.InterruptEvent) => {
      console.info(`Audio interrupt event: ${JSON.stringify(interruptEvent)}`);
      
      if (interruptEvent.forceType === audio.InterruptForceType.INTERRUPT_FORCE) {
        // 系统强制暂停（如来电）
        console.info('Audio interrupted by system, pausing playback');
        player.pause();
      } else if (interruptEvent.hintType === audio.InterruptHint.INTERRUPT_HINT_RESUME) {
        // 恢复播放
        console.info('Audio interruption ended, resuming playback');
        if (this.isMusicEnabled) {
          player.play();
        }
      }
    });
  }

  private async checkAudioOutput(): Promise<boolean> {
    try {
      const audioManager = audio.getAudioManager();
      const audioRoutingManager = audioManager.getRoutingManager();
      const devices = await audioRoutingManager.getDevices(audio.DeviceFlag.OUTPUT_DEVICES_FLAG);
      
      return devices.length > 0; // 有音频输出设备
    } catch (error) {
      console.error('Failed to check audio output devices:', error);
      return false;
    }
  }

  private async handlePlaybackError(type: string, filename: string): Promise<void> {
    console.error(`${type} playback error for file: ${filename}`);
    
    // 尝试重新激活音频会话
    await this.initAudioSession();
  }

  public setMusicEnabled(enabled: boolean) {
    this.isMusicEnabled = enabled;
    if (enabled) {
      if (this.bgmPlayer && !this.isBgmPlaying) {
        this.bgmPlayer.play();
        this.isBgmPlaying = true;
      }
    } else {
      this.stopBGM();
    }
  }

  public setSoundEnabled(enabled: boolean) {
    this.isSoundEnabled = enabled;
  }

  public async release() {
    if (this.bgmPlayer) {
      await this.bgmPlayer.release();
      this.bgmPlayer = null;
    }
    
    await this.deactivateAudioSession();
    this.isBgmPlaying = false;
  }
}