import { Injectable, Logger } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { TokenBlacklistService } from '../services/token-blacklist.service';

@Injectable()
export class CleanupTokensTask {
  private readonly logger = new Logger(CleanupTokensTask.name);

  constructor(private tokenBlacklistService: TokenBlacklistService) {}

  // Ejecutar cada día a la medianoche
  @Cron(CronExpression.EVERY_DAY_AT_MIDNIGHT)
  async handleCleanup() {
    this.logger.log('Iniciando limpieza de tokens expirados...');
    try {
      await this.tokenBlacklistService.cleanExpiredTokens();
      this.logger.log('Limpieza de tokens completada');
    } catch (error) {
      this.logger.error('Error al limpiar tokens', error);
    }
  }
}