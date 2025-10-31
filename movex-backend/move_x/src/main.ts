import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { AppModule } from './app.module';
import { ConfigService } from '@nestjs/config';
import { NestExpressApplication } from '@nestjs/platform-express';
import { join } from 'path';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);

  const configService = app.get(ConfigService);

  // ✅ Servir archivos estáticos
  app.useStaticAssets(join(__dirname, '..', 'uploads'), {
    prefix: '/uploads/',
  });

  // Habilitar CORS
  app.enableCors({
    origin: true,
    credentials: true,
  });

  // Validación global
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  // Prefijo global
  app.setGlobalPrefix('api');

  const port = configService.get('PORT', 3000);
  await app.listen(port);

  console.log(`🚀 Aplicación corriendo en: http://localhost:${port}/api`);
  console.log(`📁 Archivos estáticos en: http://localhost:${port}/uploads`);
  console.log(`📖 Ver documentación completa en README.md`);
  console.log(`💬 Ver documentación del chat en CHAT_API_DOCUMENTATION.md`);
}
bootstrap();

/**
 * ========================================
 * 📋 ENDPOINTS DISPONIBLES - MoveX API
 * ========================================
 *
 * Base URL: http://localhost:3000/api
 *
 * NOTA: Ver README.md para documentación completa
 *
 * 🔐 Autenticación (/api/auth):
 * POST   /api/auth/login
 * POST   /api/auth/register/conductor
 * POST   /api/auth/register/empresa
 * POST   /api/auth/register/usuario
 * POST   /api/auth/forgot-password
 * POST   /api/auth/reset-password
 * POST   /api/auth/logout
 * POST   /api/auth/logout-all
 * GET    /api/auth/profile
 * GET    /api/auth/me
 * GET    /api/auth/blacklist-stats
 *
 * 👤 Usuarios - Conductor (/api/users/conductor):
 * GET    /api/users/conductor/profile
 * PUT    /api/users/conductor/profile
 * GET    /api/users/conductor/:id/public
 * GET    /api/users/conductor/:id/info-resumida
 * PATCH  /api/users/conductor/:id/verificar
 * PATCH  /api/users/conductor/:id/desverificar
 * PATCH  /api/users/conductor/:id/cambiar-verificacion
 * POST   /api/users/conductor/foto-perfil
 * POST   /api/users/conductor/foto-vehiculo
 * GET    /api/users/conductores/por-verificacion?verificado=true|false
 *
 * 👤 Usuarios - Empresa (/api/users/empresa):
 * GET    /api/users/empresa/profile
 * PUT    /api/users/empresa/profile
 * GET    /api/users/empresa/:id/public
 * GET    /api/users/empresa/:id/info-resumida
 * PATCH  /api/users/empresa/:id/verificar
 * PATCH  /api/users/empresa/:id/desverificar
 * PATCH  /api/users/empresa/:id/cambiar-verificacion
 * POST   /api/users/empresa/logo
 * PATCH  /api/users/empresa/:id/calificacion
 * PATCH  /api/users/empresa/:id/incrementar-viajes
 * GET    /api/users/empresas/por-verificacion?verificado=true|false
 *
 * 👤 Usuarios - Usuario (/api/users/usuario):
 * GET    /api/users/usuario/profile
 * PUT    /api/users/usuario/profile
 * GET    /api/users/usuario/:id/public
 * GET    /api/users/usuario/:id/info-resumida
 * PATCH  /api/users/usuario/:id/verificar
 * PATCH  /api/users/usuario/:id/desverificar
 * PATCH  /api/users/usuario/:id/cambiar-verificacion
 * POST   /api/users/usuario/foto-perfil
 * PATCH  /api/users/usuario/:id/calificacion
 * PATCH  /api/users/usuario/:id/incrementar-viajes
 * GET    /api/users/usuarios/por-verificacion?verificado=true|false
 *
 * 📊 Estadísticas de Verificación:
 * GET    /api/users/verificacion/estadisticas
 *
 * 🔍 Info Resumida General (detecta tipo automáticamente):
 * GET    /api/users/:id/info-resumida
 *
 * 📦 Cargas (/api/cargas):
 * POST   /api/cargas
 * GET    /api/cargas
 * GET    /api/cargas/disponibles
 * GET    /api/cargas/mis-cargas
 * GET    /api/cargas/estadisticas
 * GET    /api/cargas/:id
 * PUT    /api/cargas/:id
 * PATCH  /api/cargas/:id/asignar/:conductorId
 * PATCH  /api/cargas/:id/estado
 * PATCH  /api/cargas/:id/cancelar
 * DELETE /api/cargas/:id
 *
 * 🚛 Disponibilidad (/api/disponibilidad):
 * POST   /api/disponibilidad
 * GET    /api/disponibilidad
 * GET    /api/disponibilidad/disponibles
 * GET    /api/disponibilidad/mis-disponibilidades
 * GET    /api/disponibilidad/estadisticas
 * GET    /api/disponibilidad/:id
 * GET    /api/disponibilidad/:id/dias
 * PUT    /api/disponibilidad/:id
 * PATCH  /api/disponibilidad/:id/estado
 * PATCH  /api/disponibilidad/:id/desactivar
 * DELETE /api/disponibilidad/:id
 *
 * 🛣️ Viajes (/api/viajes):
 * GET    /api/viajes/buscar
 * GET    /api/viajes/mis-viajes
 * GET    /api/viajes/:id
 * POST   /api/viajes/:id/solicitar
 * PATCH  /api/viajes/:id/confirmar
 * PATCH  /api/viajes/:id/asignar
 * PATCH  /api/viajes/:id/iniciar
 * PATCH  /api/viajes/:id/completar
 * PATCH  /api/viajes/:id/cancelar
 * POST   /api/viajes/sync
 *
 * 💬 Chat (/api/chat) - Sistema de Mensajería:
 * POST   /api/chat/mensaje
 * POST   /api/chat/mensaje/con-imagenes (multipart, max 5 imágenes)
 * GET    /api/chat/viaje/:viajeId/mensajes
 * PATCH  /api/chat/mensajes/marcar-leido
 * GET    /api/chat/mis-conversaciones
 * GET    /api/chat/conversacion/:viajeId
 * POST   /api/chat/conversacion/iniciar
 * PATCH  /api/chat/conversacion/:viajeId/cerrar
 * POST   /api/chat/viaje/:viajeId/bloquear-conversaciones
 * GET    /api/chat/viaje/:viajeId/conversaciones
 * GET    /api/chat/viaje/:viajeId/estadisticas
 *
 * Ver CHAT_API_DOCUMENTATION.md para documentación detallada del chat
 *
 * ========================================
 */