import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { ConfigService } from '@nestjs/config';
import { UsersService } from '../../users/users.service';
import { TokenBlacklistService } from '../services/token-blacklist.service';
import { Request } from 'express';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(
    private configService: ConfigService,
    private usersService: UsersService,
    private tokenBlacklistService: TokenBlacklistService,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: configService.get('JWT_SECRET'),
      passReqToCallback: true,
    } as any);
  }

  async validate(req: Request, payload: any) {
    // Extraer el token del header
    const token = ExtractJwt.fromAuthHeaderAsBearerToken()(req);
    
    // Verificar si el token está en la blacklist
    if (token) {
      const isRevoked = await this.tokenBlacklistService.isTokenRevoked(token);
      if (isRevoked) {
        throw new UnauthorizedException('Token revocado. Por favor inicia sesión nuevamente');
      }
    }

    const user = await this.usersService.findById(payload.sub);
    
    if (!user || !user.isActive) {
      throw new UnauthorizedException('Usuario no válido o inactivo');
    }

    return { 
      userId: payload.sub, 
      email: payload.email, 
      role: payload.role 
    };
  }
}