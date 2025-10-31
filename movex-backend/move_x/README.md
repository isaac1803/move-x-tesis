# Move X - API Backend

API REST desarrollada con NestJS para la aplicación Move X.

## Descripción

Proyecto backend construido con [NestJS](https://github.com/nestjs/nest) que proporciona autenticación JWT y gestión de usuarios utilizando MySQL como base de datos.

## Tecnologías

- **Framework**: NestJS 11
- **Base de datos**:
  - MySQL 8.0 (PostgreSQL compatible) - Datos relacionales
  - MongoDB 7.0 - Mensajería y chat
- **ORM**: TypeORM (MySQL/PostgreSQL) + Mongoose (MongoDB)
- **Autenticación**: JWT (JSON Web Tokens)
- **Almacenamiento**: Multer (imágenes y archivos)
- **Lenguaje**: TypeScript

## Requisitos previos

Antes de comenzar, asegúrate de tener instalado:

- [Node.js](https://nodejs.org/) (versión 18 o superior)
- [npm](https://www.npmjs.com/) (viene con Node.js)
- [Docker](https://www.docker.com/) y [Docker Compose](https://docs.docker.com/compose/) (para la base de datos)

## Instalación

### 1. Clonar el repositorio

```bash
git clone <url-del-repositorio>
cd move_x
```

### 2. Instalar dependencias

```bash
npm install
```

### 3. Configurar variables de entorno

El proyecto ya incluye un archivo `.env` con la configuración por defecto. Si necesitas modificar algún valor, edita el archivo `.env`:

```env
# Database Configuration (MySQL/PostgreSQL)
DB_HOST=localhost
DB_PORT=3306
DB_USERNAME=root
DB_PASSWORD=tu_password
DB_DATABASE=move_x

# MongoDB Configuration
MONGODB_URI=mongodb://move_x_admin:tu_password_mongo@localhost:27017/move_x_chat?authSource=admin

# JWT Configuration
JWT_SECRET=tu_secret_key_super_segura_aqui_cambiar_en_produccion
JWT_EXPIRATION=7d

# App Configuration
PORT=3000
NODE_ENV=development

# File Upload Configuration
MAX_FILE_SIZE=10485760
UPLOAD_DEST=./uploads
```

**IMPORTANTE**: En producción, cambia los valores de `JWT_SECRET`, `DB_PASSWORD` y las credenciales de MongoDB por valores seguros.

## Base de datos

### Iniciar Bases de Datos con Docker

El proyecto incluye una configuración de Docker Compose para levantar MySQL y MongoDB:

```bash
# Navegar al directorio docker
cd docker

# Levantar todos los contenedores (MySQL + MongoDB)
docker-compose up -d

# Verificar que los contenedores están corriendo
docker-compose ps
```

Esto creará:

**MySQL:**
- Contenedor: `move_x_db`
- Base de datos: `move_x`
- Usuario: `move_x_user` / Password: `tu_password`
- Puerto: `3306`

**MongoDB:**
- Contenedor: `move_x_mongodb`
- Base de datos: `move_x_chat`
- Usuario: `move_x_admin` / Password: `tu_password_mongo`
- Puerto: `27017`

### Comandos útiles de Docker

```bash
# Ver logs del contenedor
docker-compose logs -f

# Detener el contenedor
docker-compose stop

# Detener y eliminar el contenedor (los datos se mantienen en el volumen)
docker-compose down

# Detener y eliminar el contenedor junto con los datos
docker-compose down -v
```

### Acceder a las Bases de Datos

**MySQL:**
```bash
# Desde el contenedor
docker exec -it move_x_db mysql -u root -p
# Password: tu_password

# O usar cualquier cliente MySQL apuntando a:
# Host: localhost
# Port: 3306
# User: root (o move_x_user)
# Password: tu_password
# Database: move_x
```

**MongoDB:**
```bash
# Desde el contenedor
docker exec -it move_x_mongodb mongosh -u move_x_admin -p tu_password_mongo

# Dentro de mongosh
use move_x_chat
db.conversacions.find().limit(5)
db.mensajes.find().limit(5)

# O usar MongoDB Compass apuntando a:
# URI: mongodb://move_x_admin:tu_password_mongo@localhost:27017/move_x_chat?authSource=admin
```

### Migraciones y esquema

Las tablas se crean automáticamente gracias a TypeORM con `synchronize: true` en modo desarrollo. Esto significa que:
- Las entidades definidas en el código se sincronizan automáticamente con la base de datos
- Los cambios en las entidades se reflejan automáticamente en las tablas
- **NOTA**: En producción, `synchronize` debe estar en `false` y usar migraciones

## Ejecutar la aplicación

Una vez que la base de datos está corriendo, puedes iniciar el servidor:

```bash
# Modo desarrollo (con recarga automática)
npm run start:dev

# Modo desarrollo (sin recarga automática)
npm run start

# Modo producción
npm run build
npm run start:prod

# Modo debug
npm run start:debug
```

La API estará disponible en: `http://localhost:3000`

## Probar la aplicación

```bash
# Tests unitarios
npm run test

# Tests unitarios con watch mode
npm run test:watch

# Tests e2e
npm run test:e2e

# Cobertura de tests
npm run test:cov
```

## API Endpoints

> 📖 **Referencia rápida**: Ver [API_ENDPOINTS.md](./API_ENDPOINTS.md) para ejemplos detallados con cURL y Postman

La API está organizada en los siguientes módulos:

### 🔐 Autenticación (`/api/auth`)
Gestión de autenticación y registro de usuarios.

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| POST | `/api/auth/login` | Iniciar sesión (obtener JWT) | No |
| POST | `/api/auth/register/conductor` | Registrar nuevo conductor | No |
| POST | `/api/auth/register/empresa` | Registrar nueva empresa | No |
| POST | `/api/auth/forgot-password` | Solicitar recuperación de contraseña | No |
| POST | `/api/auth/reset-password` | Restablecer contraseña con token | No |
| GET | `/api/auth/profile` | Obtener perfil completo del usuario | JWT |
| GET | `/api/auth/me` | Obtener información básica del usuario | JWT |

### 👤 Usuarios (`/api/users`)
Gestión de perfiles de usuarios.

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| GET | `/api/users/conductor/profile` | Obtener perfil del conductor | JWT |
| GET | `/api/users/empresa/profile` | Obtener perfil de la empresa | JWT |
| GET | `/api/users/empresa/:id/info-resumida` | Obtener información resumida de empresa | JWT |
| PUT | `/api/users/conductor/profile` | Actualizar perfil del conductor | JWT |
| PUT | `/api/users/empresa/profile` | Actualizar perfil de la empresa | JWT |
| POST | `/api/users/empresa/logo` | Subir logo de empresa (multipart) | JWT |
| POST | `/api/users/conductor/foto` | Subir foto de conductor (multipart) | JWT |

### 📦 Cargas (`/api/cargas`)
Gestión de cargas para empresas y asignación a conductores.

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| POST | `/api/cargas` | Crear nueva carga | JWT |
| GET | `/api/cargas` | Listar todas las cargas (con filtros) | JWT |
| GET | `/api/cargas/disponibles` | Obtener cargas disponibles | JWT |
| GET | `/api/cargas/mis-cargas` | Obtener cargas del usuario (empresa/conductor) | JWT |
| GET | `/api/cargas/estadisticas` | Obtener estadísticas de cargas | JWT |
| GET | `/api/cargas/:id` | Obtener detalle de una carga | JWT |
| PUT | `/api/cargas/:id` | Actualizar una carga | JWT |
| PATCH | `/api/cargas/:id/asignar/:conductorId` | Asignar conductor a una carga | JWT |
| PATCH | `/api/cargas/:id/estado` | Cambiar estado de una carga | JWT |
| PATCH | `/api/cargas/:id/cancelar` | Cancelar una carga con motivo | JWT |
| DELETE | `/api/cargas/:id` | Eliminar una carga | JWT |

### 🚛 Disponibilidad (`/api/disponibilidad`)
Gestión de disponibilidad de conductores.

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| POST | `/api/disponibilidad` | Crear nueva disponibilidad | JWT |
| GET | `/api/disponibilidad` | Listar todas las disponibilidades (con filtros) | JWT |
| GET | `/api/disponibilidad/disponibles` | Obtener disponibilidades activas | JWT |
| GET | `/api/disponibilidad/mis-disponibilidades` | Obtener disponibilidades del conductor | JWT |
| GET | `/api/disponibilidad/estadisticas` | Obtener estadísticas de disponibilidad | JWT |
| GET | `/api/disponibilidad/:id` | Obtener detalle de una disponibilidad | JWT |
| GET | `/api/disponibilidad/:id/dias` | Obtener días disponibles | JWT |
| PUT | `/api/disponibilidad/:id` | Actualizar una disponibilidad | JWT |
| PATCH | `/api/disponibilidad/:id/estado` | Cambiar estado de disponibilidad | JWT |
| PATCH | `/api/disponibilidad/:id/desactivar` | Desactivar una disponibilidad | JWT |
| DELETE | `/api/disponibilidad/:id` | Eliminar una disponibilidad | JWT |

### 🛣️ Viajes (`/api/viajes`)
Gestión de viajes y matching entre cargas y disponibilidad.

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| GET | `/api/viajes/buscar` | Buscar viajes compatibles (con filtros) | JWT |
| GET | `/api/viajes/mis-viajes` | Obtener viajes del usuario | JWT |
| GET | `/api/viajes/:id` | Obtener detalle de un viaje | JWT |
| POST | `/api/viajes/:id/solicitar` | Solicitar un viaje | JWT |
| PATCH | `/api/viajes/:id/confirmar` | Confirmar un viaje | JWT |
| PATCH | `/api/viajes/:id/asignar` | Asignar conductor a un viaje | JWT |
| PATCH | `/api/viajes/:id/iniciar` | Iniciar un viaje | JWT |
| PATCH | `/api/viajes/:id/completar` | Completar un viaje | JWT |
| PATCH | `/api/viajes/:id/cancelar` | Cancelar un viaje con motivo | JWT |
| POST | `/api/viajes/sync` | Sincronizar viajes desde cargas | JWT |

### 💬 Chat (`/api/chat`) - **NUEVO**
Sistema de mensajería entre empresas y conductores.

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| POST | `/api/chat/mensaje` | Enviar mensaje de texto | JWT |
| POST | `/api/chat/mensaje/con-imagenes` | Enviar mensaje con imágenes (multipart, max 5) | JWT |
| GET | `/api/chat/viaje/:viajeId/mensajes` | Obtener mensajes de un viaje | JWT |
| PATCH | `/api/chat/mensajes/marcar-leido` | Marcar mensajes como leídos | JWT |
| GET | `/api/chat/mis-conversaciones` | Obtener conversaciones del usuario | JWT |
| GET | `/api/chat/conversacion/:viajeId` | Obtener conversación específica | JWT |
| POST | `/api/chat/conversacion/iniciar` | Iniciar/obtener conversación | JWT |
| PATCH | `/api/chat/conversacion/:viajeId/cerrar` | Cerrar una conversación | JWT |
| POST | `/api/chat/viaje/:viajeId/bloquear-conversaciones` | Bloquear chats al asignar conductor | JWT |
| GET | `/api/chat/viaje/:viajeId/conversaciones` | Obtener todas las conversaciones de un viaje | JWT |
| GET | `/api/chat/viaje/:viajeId/estadisticas` | Obtener estadísticas del chat | JWT |

> 📖 **Documentación detallada del Chat**: Ver [CHAT_API_DOCUMENTATION.md](./CHAT_API_DOCUMENTATION.md)
>
> 🔧 **Guía de migración del Chat**: Ver [CHAT_MIGRATION_GUIDE.md](./CHAT_MIGRATION_GUIDE.md)

## Scripts disponibles

```bash
npm run build          # Compilar el proyecto
npm run format         # Formatear código con Prettier
npm run lint           # Ejecutar ESLint
npm start              # Iniciar aplicación
npm run start:dev      # Iniciar en modo desarrollo con watch
npm run start:debug    # Iniciar en modo debug
npm run start:prod     # Iniciar en modo producción
npm test               # Ejecutar tests
```

## Estructura del proyecto

```
move_x/
├── src/
│   ├── auth/                    # Módulo de autenticación y registro
│   ├── users/                   # Gestión de perfiles (conductor/empresa)
│   ├── cargas/                  # Gestión de cargas
│   ├── disponibilidad/          # Gestión de disponibilidad de conductores
│   ├── viajes/                  # Matching y gestión de viajes
│   ├── chat/                    # Sistema de mensajería (MongoDB)
│   │   ├── schemas/            # Schemas de Mongoose (Conversacion, Mensaje)
│   │   ├── dto/                # DTOs de chat
│   │   ├── migrations/         # Scripts de migración de MongoDB
│   │   ├── chat.controller.ts
│   │   ├── chat.service.ts
│   │   └── chat.module.ts
│   ├── common/                  # Configuraciones compartidas
│   │   ├── config/             # Multer, validaciones
│   │   └── guards/             # Guards de autenticación
│   ├── app.module.ts           # Módulo principal
│   └── main.ts                 # Punto de entrada
├── uploads/                     # Archivos subidos
│   ├── logos/                  # Logos de empresas
│   ├── fotos/                  # Fotos de conductores
│   └── chat/                   # Imágenes de chat
├── docker/
│   ├── docker-compose.yml      # MySQL + MongoDB
│   └── init.sql                # Script de inicialización
├── test/                        # Tests e2e
├── .env                         # Variables de entorno
├── CHAT_API_DOCUMENTATION.md    # Documentación detallada del chat
├── CHAT_MIGRATION_GUIDE.md      # Guía de migración del chat
└── package.json                 # Dependencias y scripts
```

## Características Principales

### 🔐 Autenticación y Autorización
- Sistema de autenticación JWT con refresh tokens
- Registro diferenciado para conductores y empresas
- Recuperación de contraseña por email
- Guards de protección por rol

### 💼 Gestión de Usuarios
- Perfiles completos para conductores (licencia, experiencia, vehículos)
- Perfiles de empresa (NIT, razón social, contacto)
- Carga de imágenes (logos, fotos de perfil)
- Verificación de cuentas

### 📦 Sistema de Cargas y Viajes
- Publicación de cargas por empresas
- Declaración de disponibilidad por conductores
- Matching automático basado en compatibilidad
- Estados de viaje: disponible, solicitado, confirmado, en progreso, completado
- Sistema de calificaciones

### 💬 Sistema de Chat (v2.0)
- Mensajería en tiempo real entre empresa y conductores
- Soporte para texto e imágenes (hasta 5 por mensaje)
- **Múltiples conductores pueden preguntar sobre el mismo viaje**
- **Bloqueo automático de conversaciones** al asignar conductor
- Indicadores de mensajes leídos/no leídos
- Historial de conversaciones
- Almacenamiento en MongoDB para alto rendimiento

### 📊 Estadísticas y Reportes
- Estadísticas de cargas y viajes
- Historial de transacciones
- Métricas de desempeño

## Desarrollo

### Orden de inicio recomendado

1. **Iniciar las bases de datos** (Docker)
```bash
cd docker
docker-compose up -d

# Verificar que ambos contenedores estén corriendo
docker ps
```

2. **Instalar dependencias** (si no lo has hecho)
```bash
npm install
```

3. **Configurar variables de entorno**
```bash
# Verificar que .env tenga las credenciales correctas
cat .env
```

4. **Iniciar el servidor en modo desarrollo**
```bash
npm run start:dev
```

5. **Verificar que la API esté corriendo**
```bash
curl http://localhost:3000/api
# Debería retornar: {"message":"MoveX API is running"}
```

### Hot Reload

En modo desarrollo (`npm run start:dev`), el servidor se reiniciará automáticamente cuando detecte cambios en los archivos.

## Solución de problemas

### La aplicación no puede conectarse a MySQL

1. Verifica que el contenedor de Docker esté corriendo:
```bash
docker ps
```

2. Verifica que MySQL esté listo:
```bash
docker logs move_x_db
```

3. Verifica las credenciales en el archivo `.env`

### La aplicación no puede conectarse a MongoDB

1. Verifica que MongoDB esté corriendo:
```bash
docker logs move_x_mongodb
```

2. Prueba la conexión manualmente:
```bash
docker exec -it move_x_mongodb mongosh -u move_x_admin -p tu_password_mongo
```

3. Verifica la URI en `.env`:
```env
MONGODB_URI=mongodb://move_x_admin:tu_password_mongo@localhost:27017/move_x_chat?authSource=admin
```

### Error de puerto en uso

Si los puertos 3000, 3306 o 27017 ya están en uso:

- Para cambiar el puerto de la aplicación, modifica `PORT` en `.env`
- Para cambiar el puerto de MySQL, modifica el `docker-compose.yml`
- Para cambiar el puerto de MongoDB, modifica el `docker-compose.yml`

### Error al subir imágenes

1. Verifica que la carpeta `uploads/` exista:
```bash
mkdir -p uploads/logos uploads/fotos uploads/chat
```

2. Verifica permisos:
```bash
chmod -R 755 uploads/
```

### Error en migración del chat

Si tienes problemas al ejecutar la migración de MongoDB, consulta [CHAT_MIGRATION_GUIDE.md](./CHAT_MIGRATION_GUIDE.md)

## Licencia

Este proyecto es privado y sin licencia específica.
