# API Endpoints - MoveX Backend

**Base URL:** `http://localhost:3000/api`

**Autenticación:** Todos los endpoints marcados con 🔒 requieren JWT en el header: `Authorization: Bearer <token>`

---

## 📑 Índice

- [Autenticación](#autenticación)
- [Usuarios](#usuarios)
- [Cargas](#cargas)
- [Disponibilidad](#disponibilidad)
- [Viajes](#viajes)
- [Chat](#chat)

---

## 🔐 Autenticación

### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "conductor@example.com",
  "password": "password123"
}
```

**Respuesta:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "userId": "uuid",
    "email": "conductor@example.com",
    "role": "conductor"
  }
}
```

### Registro Conductor
```http
POST /api/auth/register/conductor
Content-Type: application/json

{
  "email": "conductor@example.com",
  "password": "password123",
  "nombre": "Juan",
  "apellido": "Pérez",
  "cedula": "123456789",
  "celular": "+57 300 123 4567",
  "licenciaConduccion": "12345678",
  "tipoLicencia": "C2",
  "experiencia": 5
}
```

### Registro Empresa
```http
POST /api/auth/register/empresa
Content-Type: application/json

{
  "email": "empresa@example.com",
  "password": "password123",
  "nombreEmpresa": "Transportes ABC",
  "razonSocial": "Transportes ABC S.A.S",
  "nit": "900123456-7",
  "celular": "+57 300 111 2222",
  "direccion": "Calle 123 #45-67"
}
```

### Recuperar Contraseña
```http
POST /api/auth/forgot-password
Content-Type: application/json

{
  "email": "usuario@example.com"
}
```

### Restablecer Contraseña
```http
POST /api/auth/reset-password
Content-Type: application/json

{
  "token": "reset_token_from_email",
  "newPassword": "newpassword123"
}
```

### Obtener Perfil 🔒
```http
GET /api/auth/profile
Authorization: Bearer <token>
```

### Obtener Info Básica 🔒
```http
GET /api/auth/me
Authorization: Bearer <token>
```

---

## 👤 Usuarios

### Obtener Perfil de Conductor 🔒
```http
GET /api/users/conductor/profile
Authorization: Bearer <token>
```

### Actualizar Perfil de Conductor 🔒
```http
PUT /api/users/conductor/profile
Authorization: Bearer <token>
Content-Type: application/json

{
  "nombre": "Juan",
  "apellido": "Pérez",
  "celular": "+57 300 123 4567",
  "ciudad": "Bogotá",
  "experiencia": 5,
  "tipoVehiculo": "Camión"
}
```

### Subir Foto de Perfil 🔒
```http
POST /api/users/conductor/foto-perfil
Authorization: Bearer <token>
Content-Type: multipart/form-data

foto: [archivo]
```

### Obtener Info Resumida de Empresa 🔒
```http
GET /api/users/empresa/:id/info-resumida
Authorization: Bearer <token>
```

**Respuesta:**
```json
{
  "id": "uuid",
  "userId": "uuid",
  "nombreEmpresa": "Transportes ABC",
  "razonSocial": "Transportes ABC S.A.S",
  "nit": "900123456-7",
  "calificacion": 4.5,
  "totalViajes": 150,
  "verificado": true,
  "contacto": {
    "celular": "+57 300 111 2222",
    "email": "empresa@example.com",
    "direccion": "Calle 123 #45-67"
  },
  "logoUrl": "/uploads/logos/logo.jpg"
}
```

### Subir Logo de Empresa 🔒
```http
POST /api/users/empresa/logo
Authorization: Bearer <token>
Content-Type: multipart/form-data

logo: [archivo]
```

---

## 📦 Cargas

### Crear Carga 🔒
```http
POST /api/cargas
Authorization: Bearer <token>
Content-Type: application/json

{
  "ciudadOrigen": "Bogotá",
  "ciudadDestino": "Medellín",
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Estacas",
  "tipoCarga": "Granos",
  "peso": 5000,
  "fechaViaje": "2025-11-01",
  "valorEstimado": 2000000
}
```

### Listar Cargas 🔒
```http
GET /api/cargas?page=1&limit=10
Authorization: Bearer <token>
```

### Obtener Cargas Disponibles 🔒
```http
GET /api/cargas/disponibles
Authorization: Bearer <token>
```

### Mis Cargas 🔒
```http
GET /api/cargas/mis-cargas
Authorization: Bearer <token>
```

### Obtener Detalle de Carga 🔒
```http
GET /api/cargas/:id
Authorization: Bearer <token>
```

### Asignar Conductor a Carga 🔒
```http
PATCH /api/cargas/:id/asignar/:conductorId
Authorization: Bearer <token>
```

### Cancelar Carga 🔒
```http
PATCH /api/cargas/:id/cancelar
Authorization: Bearer <token>
Content-Type: application/json

{
  "motivo": "Cliente canceló el pedido"
}
```

### Eliminar Carga 🔒
```http
DELETE /api/cargas/:id
Authorization: Bearer <token>
```

---

## 🚛 Disponibilidad

### Crear Disponibilidad 🔒
```http
POST /api/disponibilidad
Authorization: Bearer <token>
Content-Type: application/json

{
  "ciudadOrigen": "Medellín",
  "ciudadDestino": "Bogotá",
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Estacas",
  "capacidadCarga": 10000,
  "fechaInicio": "2025-11-01",
  "fechaFin": "2025-11-05"
}
```

### Listar Disponibilidades 🔒
```http
GET /api/disponibilidad?page=1&limit=10
Authorization: Bearer <token>
```

### Disponibilidades Activas 🔒
```http
GET /api/disponibilidad/disponibles
Authorization: Bearer <token>
```

### Mis Disponibilidades 🔒
```http
GET /api/disponibilidad/mis-disponibilidades
Authorization: Bearer <token>
```

### Desactivar Disponibilidad 🔒
```http
PATCH /api/disponibilidad/:id/desactivar
Authorization: Bearer <token>
```

---

## 🛣️ Viajes

### Buscar Viajes 🔒
```http
GET /api/viajes/buscar?ciudadOrigen=Bogotá&ciudadDestino=Medellín
Authorization: Bearer <token>
```

### Mis Viajes 🔒
```http
GET /api/viajes/mis-viajes
Authorization: Bearer <token>
```

### Obtener Detalle de Viaje 🔒
```http
GET /api/viajes/:id
Authorization: Bearer <token>
```

### Solicitar Viaje 🔒
```http
POST /api/viajes/:id/solicitar
Authorization: Bearer <token>
```

### Confirmar Viaje 🔒
```http
PATCH /api/viajes/:id/confirmar
Authorization: Bearer <token>
```

### Asignar Conductor 🔒
```http
PATCH /api/viajes/:id/asignar
Authorization: Bearer <token>
Content-Type: application/json

{
  "conductorId": "uuid-conductor"
}
```

**IMPORTANTE:** Al asignar un conductor, se deben bloquear las conversaciones de otros conductores:

```http
POST /api/chat/viaje/:id/bloquear-conversaciones
Authorization: Bearer <token>
Content-Type: application/json

{
  "conductorAsignadoId": "uuid-conductor"
}
```

### Iniciar Viaje 🔒
```http
PATCH /api/viajes/:id/iniciar
Authorization: Bearer <token>
```

### Completar Viaje 🔒
```http
PATCH /api/viajes/:id/completar
Authorization: Bearer <token>
Content-Type: application/json

{
  "calificacion": 5,
  "comentario": "Excelente servicio"
}
```

### Cancelar Viaje 🔒
```http
PATCH /api/viajes/:id/cancelar
Authorization: Bearer <token>
Content-Type: application/json

{
  "motivo": "Problema con el vehículo"
}
```

---

## 💬 Chat

> 📖 Para documentación detallada del chat, ver [CHAT_API_DOCUMENTATION.md](./CHAT_API_DOCUMENTATION.md)

### Iniciar Conversación 🔒
```http
POST /api/chat/conversacion/iniciar
Authorization: Bearer <token>
Content-Type: application/json

{
  "viajeId": "uuid-viaje",
  "empresaId": "uuid-empresa",
  "empresaNombre": "Transportes ABC",
  "conductorId": "uuid-conductor",
  "conductorNombre": "Juan Pérez"
}
```

**NOTA:** `conductorId` es **requerido** (v2.0). Cada combinación viaje+conductor crea una conversación única.

### Enviar Mensaje de Texto 🔒
```http
POST /api/chat/mensaje
Authorization: Bearer <token>
Content-Type: application/json

{
  "viajeId": "uuid-viaje",
  "destinatarioId": "uuid-destinatario",
  "contenido": "¿A qué hora recojo la carga?"
}
```

### Enviar Mensaje con Imágenes 🔒
```http
POST /api/chat/mensaje/con-imagenes
Authorization: Bearer <token>
Content-Type: multipart/form-data

viajeId: uuid-viaje
destinatarioId: uuid-destinatario
contenido: Mira la carga
imagenes: [archivo1, archivo2, ...] (max 5, 10MB c/u)
```

### Obtener Mensajes de un Viaje 🔒
```http
GET /api/chat/viaje/:viajeId/mensajes?limit=50&skip=0
Authorization: Bearer <token>
```

**Respuesta:**
```json
[
  {
    "_id": "mongodb-id",
    "viajeId": "uuid-viaje",
    "remitenteId": "uuid-conductor",
    "remitenteNombre": "Juan Pérez",
    "remitenteTipo": "conductor",
    "destinatarioId": "uuid-empresa",
    "destinatarioNombre": "Transportes ABC",
    "destinatarioTipo": "empresa",
    "tipo": "texto",
    "contenido": "¿A qué hora recojo?",
    "archivos": [],
    "leido": false,
    "createdAt": "2025-10-28T10:30:00Z"
  }
]
```

### Marcar Mensajes como Leídos 🔒
```http
PATCH /api/chat/mensajes/marcar-leido
Authorization: Bearer <token>
Content-Type: application/json

{
  "mensajeIds": ["mongodb-id-1", "mongodb-id-2"]
}
```

### Obtener Mis Conversaciones 🔒
```http
GET /api/chat/mis-conversaciones
Authorization: Bearer <token>
```

**Respuesta:**
```json
[
  {
    "_id": "conv-id",
    "viajeId": "uuid-viaje",
    "empresaId": "uuid-empresa",
    "empresaNombre": "Transportes ABC",
    "conductorId": "uuid-conductor",
    "conductorNombre": "Juan Pérez",
    "mensajesNoLeidosEmpresa": 2,
    "mensajesNoLeidosConductor": 0,
    "ultimoMensaje": "Perfecto, nos vemos mañana",
    "ultimoMensajeFecha": "2025-10-28T15:30:00Z",
    "activa": true,
    "bloqueada": false
  }
]
```

### Obtener Conversación Específica 🔒
```http
GET /api/chat/conversacion/:viajeId
Authorization: Bearer <token>
```

### Cerrar Conversación 🔒
```http
PATCH /api/chat/conversacion/:viajeId/cerrar
Authorization: Bearer <token>
```

### Bloquear Conversaciones No Asignadas 🔒
```http
POST /api/chat/viaje/:viajeId/bloquear-conversaciones
Authorization: Bearer <token>
Content-Type: application/json

{
  "conductorAsignadoId": "uuid-conductor"
}
```

**Uso:** Llamar este endpoint cuando se asigna un conductor a un viaje. Bloqueará todas las conversaciones de conductores NO asignados.

### Obtener Todas las Conversaciones de un Viaje 🔒
```http
GET /api/chat/viaje/:viajeId/conversaciones
Authorization: Bearer <token>
```

**Uso:** Útil para que la empresa vea todos los conductores que preguntaron sobre un viaje.

### Estadísticas del Chat 🔒
```http
GET /api/chat/viaje/:viajeId/estadisticas
Authorization: Bearer <token>
```

**Respuesta:**
```json
{
  "totalMensajes": 45,
  "mensajesConImagenes": 8,
  "mensajesTexto": 37
}
```

---

## 📊 Códigos de Respuesta HTTP

| Código | Significado |
|--------|-------------|
| 200 | OK - Solicitud exitosa |
| 201 | Created - Recurso creado exitosamente |
| 400 | Bad Request - Datos inválidos |
| 401 | Unauthorized - Token JWT inválido o ausente |
| 403 | Forbidden - No tienes permisos |
| 404 | Not Found - Recurso no encontrado |
| 409 | Conflict - Conflicto (ej: conversación bloqueada) |
| 500 | Internal Server Error - Error del servidor |

---

## 🔧 Ejemplos con cURL

### Login
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "conductor@example.com",
    "password": "password123"
  }'
```

### Enviar Mensaje
```bash
curl -X POST http://localhost:3000/api/chat/mensaje \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "viajeId": "uuid-viaje",
    "destinatarioId": "uuid-empresa",
    "contenido": "¿A qué hora recojo la carga?"
  }'
```

### Enviar Mensaje con Imagen
```bash
curl -X POST http://localhost:3000/api/chat/mensaje/con-imagenes \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -F "viajeId=uuid-viaje" \
  -F "destinatarioId=uuid-empresa" \
  -F "contenido=Mira la carga" \
  -F "imagenes=@/ruta/a/imagen1.jpg" \
  -F "imagenes=@/ruta/a/imagen2.jpg"
```

---

## 📚 Recursos Adicionales

- **Documentación Completa**: [README.md](./README.md)
- **Documentación del Chat**: [CHAT_API_DOCUMENTATION.md](./CHAT_API_DOCUMENTATION.md)
- **Guía de Migración**: [CHAT_MIGRATION_GUIDE.md](./CHAT_MIGRATION_GUIDE.md)

---

**Última actualización:** 28 de Octubre de 2025
**Versión del API:** 2.0.0
