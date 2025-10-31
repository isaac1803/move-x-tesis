import { Controller, Post, Body, Get, UseGuards, HttpCode, HttpStatus, Headers, BadRequestException } from '@nestjs/common';
import { AuthService } from './auth.service';
import { LoginDto } from './dto/login.dto';
import { RegisterConductorDto } from './dto/register-conductor.dto';
import { RegisterEmpresaDto } from './dto/register-empresa.dto';
import { RegisterUsuarioDto } from './dto/register-usuario.dto';
import { RegisterAdministradorDto } from './dto/register-administrador.dto';
import { JwtAuthGuard } from './guards/jwt-auth.guard';
import { CurrentUser } from './decorators/current-user.decorator';

@Controller('auth')
export class AuthController {
  constructor(private authService: AuthService) {}

  @Post('login')
  @HttpCode(HttpStatus.OK)
  async login(@Body() loginDto: LoginDto) {
    return this.authService.login(loginDto);
  }

  @Post('register/conductor')
  @HttpCode(HttpStatus.CREATED)
  async registerConductor(@Body() registerDto: RegisterConductorDto) {
    return this.authService.registerConductor(registerDto);
  }

  @Post('register/empresa')
  @HttpCode(HttpStatus.CREATED)
  async registerEmpresa(@Body() registerDto: RegisterEmpresaDto) {
    return this.authService.registerEmpresa(registerDto);
  }

  @Post('register/usuario')
  @HttpCode(HttpStatus.CREATED)
  async registerUsuario(@Body() registerDto: RegisterUsuarioDto) {
    return this.authService.registerUsuario(registerDto);
  }

  @Post('register/administrador')
  @HttpCode(HttpStatus.CREATED)
  async registerAdministrador(@Body() registerDto: RegisterAdministradorDto) {
    return this.authService.registerAdministrador(registerDto);
  }

  @Post('logout')
  @UseGuards(JwtAuthGuard)
  @HttpCode(HttpStatus.OK)
  async logout(
    @Headers('authorization') authHeader: string,
    @CurrentUser() user: any,
  ) {
    if (!authHeader) {
      throw new BadRequestException('No se proporcionó token de autorización');
    }

    // Extraer el token del header "Bearer TOKEN"
    const token = authHeader.replace('Bearer ', '').trim();
    
    if (!token) {
      throw new BadRequestException('Token inválido');
    }

    return this.authService.logout(token, user.userId);
  }

  @Post('logout-all')
  @UseGuards(JwtAuthGuard)
  @HttpCode(HttpStatus.OK)
  async logoutAll(@CurrentUser() user: any) {
    return this.authService.logoutAll(user.userId);
  }

  @Get('profile')
  @UseGuards(JwtAuthGuard)
  async getProfile(@CurrentUser() user: any) {
    return this.authService.getProfile(user.userId, user.role);
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  async getCurrentUser(@CurrentUser() user: any) {
    return {
      userId: user.userId,
      email: user.email,
      role: user.role,
    };
  }

  @Get('blacklist-stats')
  @UseGuards(JwtAuthGuard)
  async getBlacklistStats() {
    return this.authService.getBlacklistStats();
  }
}