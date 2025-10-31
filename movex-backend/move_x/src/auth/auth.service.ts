import { Injectable, UnauthorizedException, BadRequestException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { UsersService } from '../users/users.service';
import { TokenBlacklistService } from './services/token-blacklist.service';
import * as bcrypt from 'bcrypt';
import { LoginDto } from './dto/login.dto';
import { RegisterConductorDto } from './dto/register-conductor.dto';
import { RegisterEmpresaDto } from './dto/register-empresa.dto';
import { RegisterUsuarioDto } from './dto/register-usuario.dto';
import { RegisterAdministradorDto } from './dto/register-administrador.dto';

@Injectable()
export class AuthService {
  constructor(
    private usersService: UsersService,
    private jwtService: JwtService,
    private tokenBlacklistService: TokenBlacklistService,
  ) {}

  async validateUser(email: string, password: string): Promise<any> {
    const user = await this.usersService.findByEmail(email);
    
    if (!user) {
      throw new UnauthorizedException('Credenciales inválidas');
    }

    if (!user.isActive) {
      throw new UnauthorizedException('Usuario inactivo');
    }

    const isPasswordValid = await bcrypt.compare(password, user.password);
    
    if (!isPasswordValid) {
      throw new UnauthorizedException('Credenciales inválidas');
    }

    const { password: _, ...result } = user;
    return result;
  }

  async login(loginDto: LoginDto) {
    const user = await this.validateUser(loginDto.email, loginDto.password);

    const payload = { 
      email: user.email, 
      sub: user.id, 
      role: user.role 
    };

    return {
      access_token: this.jwtService.sign(payload),
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
    };
  }

  async logout(token: string, userId: string): Promise<{ message: string }> {
    try {
      if (!token) {
        throw new BadRequestException('Token no proporcionado');
      }

      await this.tokenBlacklistService.revokeToken(token, userId);
      return { message: 'Sesión cerrada exitosamente' };
    } catch (error) {
      console.error('Error en logout:', error);
      throw new BadRequestException('Error al cerrar sesión');
    }
  }

  async logoutAll(userId: string): Promise<{ message: string }> {
    try {
      await this.tokenBlacklistService.revokeAllUserTokens(userId);
      return { message: 'Todas las sesiones cerradas exitosamente' };
    } catch (error) {
      console.error('Error en logout-all:', error);
      throw new BadRequestException('Error al cerrar todas las sesiones');
    }
  }

  async registerConductor(registerDto: RegisterConductorDto) {
    if (registerDto.password !== registerDto.confirmarPassword) {
      throw new BadRequestException('Las contraseñas no coinciden');
    }

    const user = await this.usersService.createConductor(registerDto);

    const payload = { 
      email: user.email, 
      sub: user.id, 
      role: user.role 
    };

    return {
      access_token: this.jwtService.sign(payload),
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
      message: 'Conductor registrado exitosamente',
    };
  }

  async registerEmpresa(registerDto: RegisterEmpresaDto) {
    if (registerDto.password !== registerDto.confirmarPassword) {
      throw new BadRequestException('Las contraseñas no coinciden');
    }

    const user = await this.usersService.createEmpresa(registerDto);

    const payload = {
      email: user.email,
      sub: user.id,
      role: user.role
    };

    return {
      access_token: this.jwtService.sign(payload),
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
      message: 'Empresa registrada exitosamente',
    };
  }

  async registerUsuario(registerDto: RegisterUsuarioDto) {
    if (registerDto.password !== registerDto.confirmarPassword) {
      throw new BadRequestException('Las contraseñas no coinciden');
    }

    const user = await this.usersService.createUsuario(registerDto);

    const payload = {
      email: user.email,
      sub: user.id,
      role: user.role
    };

    return {
      access_token: this.jwtService.sign(payload),
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
      message: 'Usuario registrado exitosamente',
    };
  }

  async registerAdministrador(registerDto: RegisterAdministradorDto) {
    if (registerDto.password !== registerDto.confirmarPassword) {
      throw new BadRequestException('Las contraseñas no coinciden');
    }

    const user = await this.usersService.createAdministrador(registerDto);

    const payload = {
      email: user.email,
      sub: user.id,
      role: user.role
    };

    return {
      access_token: this.jwtService.sign(payload),
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
      message: 'Administrador registrado exitosamente',
    };
  }

  async getProfile(userId: string, role: string) {
    if (role === 'conductor') {
      return this.usersService.getConductorProfilePublic(userId, userId);
    } else if (role === 'empresa') {
      return this.usersService.getEmpresaProfilePublic(userId, userId);
    } else if (role === 'usuario') {
      return this.usersService.getUsuarioProfilePublic(userId, userId);
    } else if (role === 'administrador') {
      return this.usersService.getAdministradorProfilePublic(userId, userId);
    }
    throw new BadRequestException('Rol inválido');
  }

  async getBlacklistStats() {
    return this.tokenBlacklistService.getStats();
  }
}