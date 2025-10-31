import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, LessThan } from 'typeorm';
import { RevokedToken } from '../entities/revoked-token.entity';
import { JwtService } from '@nestjs/jwt';

@Injectable()
export class TokenBlacklistService {
  constructor(
    @InjectRepository(RevokedToken)
    private revokedTokenRepository: Repository<RevokedToken>,
    private jwtService: JwtService,
  ) {}

  async revokeToken(token: string, userId: string): Promise<void> {
    try {
      // Decodificar el token para obtener la fecha de expiración
      const decoded = this.jwtService.decode(token) as any;
      
      if (!decoded || !decoded.exp) {
        throw new Error('Token inválido');
      }

      const expiresAt = new Date(decoded.exp * 1000);

      // Verificar si el token ya está revocado
      const existingToken = await this.revokedTokenRepository.findOne({
        where: { token },
      });

      if (existingToken) {
        return; // Ya está revocado
      }

      // Guardar en la blacklist
      const revokedToken = this.revokedTokenRepository.create({
        token,
        userId,
        expiresAt,
      });

      await this.revokedTokenRepository.save(revokedToken);
    } catch (error) {
      console.error('Error al revocar token:', error);
      throw error;
    }
  }

  async isTokenRevoked(token: string): Promise<boolean> {
    const revokedToken = await this.revokedTokenRepository.findOne({
      where: { token },
    });

    return !!revokedToken;
  }

  async revokeAllUserTokens(userId: string): Promise<void> {
    // Obtener todos los tokens activos del usuario
    const userTokens = await this.revokedTokenRepository.find({
      where: { userId },
    });

    // Marcar todos como expirados inmediatamente
    for (const token of userTokens) {
      token.expiresAt = new Date();
      await this.revokedTokenRepository.save(token);
    }
  }

  // Limpieza automática de tokens expirados
  async cleanExpiredTokens(): Promise<number> {
    const result = await this.revokedTokenRepository.delete({
      expiresAt: LessThan(new Date()),
    });

    return result.affected || 0;
  }

  // Obtener estadísticas de tokens revocados
  async getStats(): Promise<any> {
    const total = await this.revokedTokenRepository.count();
    const expired = await this.revokedTokenRepository.count({
      where: { expiresAt: LessThan(new Date()) },
    });

    return {
      total,
      activos: total - expired,
      expirados: expired,
    };
  }
}