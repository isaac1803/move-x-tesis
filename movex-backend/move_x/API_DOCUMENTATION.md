# Documentación de API - Move X

## Tabla de Contenidos
- [Información General](#información-general)
- [Autenticación](#autenticación)
- [Módulo de Autenticación (Auth)](#módulo-de-autenticación-auth)
- [Módulo de Usuarios (Users)](#módulo-de-usuarios-users)
- [Módulo de Cargas](#módulo-de-cargas)
- [Módulo de Disponibilidad](#módulo-de-disponibilidad)
- [Módulo de Viajes](#módulo-de-viajes)
- [Códigos de Estado HTTP](#códigos-de-estado-http)
- [Modelos de Datos](#modelos-de-datos)

---

## Información General

**Base URL:** `http://localhost:3000/api`

**Formato de Respuestas:** JSON

**Autenticación:** JWT (JSON Web Tokens) vía Bearer token

**Versión:** 1.0.0

---

## Autenticación

La mayoría de los endpoints requieren autenticación mediante JWT. Para autenticarte:

1. Obtén un token mediante el endpoint `/api/auth/login`
2. Incluye el token en el header `Authorization` de tus peticiones:

```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

---

# Módulo de Autenticación (Auth)

## 1. Login

Autentica un usuario y obtiene un token JWT.

**Endpoint:** `POST /api/auth/login`

**Autenticación:** No requerida

**Body:**
```json
{
  "email": "conductor@example.com",
  "password": "password123"
}
```

**Respuesta Exitosa (200):**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c",
  "user": {
    "id": "uuid-123",
    "email": "conductor@example.com",
    "role": "conductor"
  }
}
```

**Errores:**
- `401 Unauthorized`: Credenciales inválidas

---

## 2. Registrar Conductor

Registra un nuevo conductor en el sistema.

**Endpoint:** `POST /api/auth/register/conductor`

**Autenticación:** No requerida

**Body:**
```json
{
  "nombres": "Juan",
  "apellidos": "Pérez García",
  "fechaNacimiento": "1990-05-15",
  "numeroDocumento": "1234567890",
  "email": "juan.perez@example.com",
  "lugarResidencia": "Bogotá",
  "celular": "3001234567",
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Sencillo",
  "peso": 10.5,
  "volumen": 40,
  "dimensiones": "6.1m x 2.44m x 2.59m",
  "password": "password123",
  "confirmarPassword": "password123"
}
```

**Campos Opcionales:**
- `tipoVehiculo`
- `tipoCarroceria`
- `peso`
- `volumen`
- `dimensiones`

**Respuesta Exitosa (201):**
```json
{
  "message": "Conductor registrado exitosamente",
  "user": {
    "id": "uuid-conductor-123",
    "email": "juan.perez@example.com",
    "role": "conductor"
  },
  "conductor": {
    "id": "uuid-cond-profile-123",
    "nombres": "Juan",
    "apellidos": "Pérez García",
    "numeroDocumento": "1234567890",
    "verificado": false,
    "calificacion": 0,
    "totalViajes": 0
  }
}
```

**Errores:**
- `400 Bad Request`: Datos inválidos o contraseñas no coinciden
- `409 Conflict`: El email ya está registrado

---

## 3. Registrar Empresa

Registra una nueva empresa en el sistema.

**Endpoint:** `POST /api/auth/register/empresa`

**Autenticación:** No requerida

**Body:**
```json
{
  "nombreEmpresa": "Transportes ABC S.A.S",
  "razonSocial": "Transportes ABC Sociedad por Acciones Simplificada",
  "nit": "900123456-1",
  "fechaMatricula": "2020-03-15",
  "email": "contacto@transportesabc.com",
  "direccion": "Calle 100 #15-20, Bogotá",
  "celular": "3101234567",
  "tipoSociedad": "S.A.S",
  "nombreRepresentanteLegal": "María López",
  "cedulaRepresentanteLegal": "52123456",
  "password": "password123",
  "confirmarPassword": "password123"
}
```

**Respuesta Exitosa (201):**
```json
{
  "message": "Empresa registrada exitosamente",
  "user": {
    "id": "uuid-empresa-123",
    "email": "contacto@transportesabc.com",
    "role": "empresa"
  },
  "empresa": {
    "id": "uuid-emp-profile-123",
    "nombreEmpresa": "Transportes ABC S.A.S",
    "nit": "900123456-1",
    "verificado": false
  }
}
```

**Errores:**
- `400 Bad Request`: Datos inválidos o contraseñas no coinciden
- `409 Conflict`: El email o NIT ya está registrado

---

## 4. Logout

Cierra la sesión del usuario actual agregando el token a la lista negra.

**Endpoint:** `POST /api/auth/logout`

**Autenticación:** Requerida (JWT)

**Body:** Vacío

**Respuesta Exitosa (200):**
```json
{
  "message": "Sesión cerrada exitosamente"
}
```

---

## 5. Logout de Todos los Dispositivos

Cierra todas las sesiones del usuario en todos los dispositivos.

**Endpoint:** `POST /api/auth/logout-all`

**Autenticación:** Requerida (JWT)

**Body:** Vacío

**Respuesta Exitosa (200):**
```json
{
  "message": "Se cerraron todas las sesiones exitosamente",
  "tokensRevocados": 5
}
```

---

## 6. Obtener Perfil Completo

Obtiene el perfil completo del usuario autenticado (incluye información detallada según el rol).

**Endpoint:** `GET /api/auth/profile`

**Autenticación:** Requerida (JWT)

**Respuesta Exitosa para Conductor (200):**
```json
{
  "id": "uuid-123",
  "email": "juan.perez@example.com",
  "role": "conductor",
  "conductor": {
    "id": "uuid-cond-123",
    "nombres": "Juan",
    "apellidos": "Pérez García",
    "fechaNacimiento": "1990-05-15",
    "numeroDocumento": "1234567890",
    "lugarResidencia": "Bogotá",
    "celular": "3001234567",
    "tipoVehiculo": "Camión",
    "tipoCarroceria": "Sencillo",
    "peso": 10.5,
    "volumen": 40,
    "dimensiones": "6.1m x 2.44m x 2.59m",
    "totalViajes": 15,
    "calificacion": 4.5,
    "verificado": true,
    "fotoPerfil": null,
    "fotoVehiculo": null,
    "createdAt": "2024-01-15T10:30:00.000Z",
    "updatedAt": "2024-10-19T14:20:00.000Z"
  }
}
```

**Respuesta Exitosa para Empresa (200):**
```json
{
  "id": "uuid-456",
  "email": "contacto@transportesabc.com",
  "role": "empresa",
  "empresa": {
    "id": "uuid-emp-123",
    "nombreEmpresa": "Transportes ABC S.A.S",
    "razonSocial": "Transportes ABC Sociedad por Acciones Simplificada",
    "nit": "900123456-1",
    "fechaMatricula": "2020-03-15",
    "direccion": "Calle 100 #15-20, Bogotá",
    "celular": "3101234567",
    "tipoSociedad": "S.A.S",
    "nombreRepresentanteLegal": "María López",
    "cedulaRepresentanteLegal": "52123456",
    "verificado": true,
    "createdAt": "2024-01-10T08:00:00.000Z",
    "updatedAt": "2024-10-19T14:20:00.000Z"
  }
}
```

---

## 7. Obtener Información Básica del Usuario

Obtiene información básica del usuario autenticado.

**Endpoint:** `GET /api/auth/me`

**Autenticación:** Requerida (JWT)

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-123",
  "email": "juan.perez@example.com",
  "role": "conductor"
}
```

---

## 8. Estadísticas de Tokens en Lista Negra

Obtiene estadísticas sobre tokens revocados.

**Endpoint:** `GET /api/auth/blacklist-stats`

**Autenticación:** Requerida (JWT)

**Respuesta Exitosa (200):**
```json
{
  "totalTokensRevocados": 125,
  "tokensActivosEnLista": 45,
  "tokensExpirados": 80
}
```

---

# Módulo de Usuarios (Users)

## 9. Obtener Perfil de Conductor

Obtiene el perfil del conductor autenticado.

**Endpoint:** `GET /api/users/conductor/profile`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-cond-123",
  "nombres": "Juan",
  "apellidos": "Pérez García",
  "fechaNacimiento": "1990-05-15",
  "numeroDocumento": "1234567890",
  "lugarResidencia": "Bogotá",
  "celular": "3001234567",
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Sencillo",
  "peso": 10.5,
  "volumen": 40,
  "dimensiones": "6.1m x 2.44m x 2.59m",
  "totalViajes": 15,
  "calificacion": 4.5,
  "verificado": true,
  "fotoPerfil": "https://example.com/foto.jpg",
  "fotoVehiculo": "https://example.com/vehiculo.jpg"
}
```

**Errores:**
- `403 Forbidden`: El usuario no es un conductor

---

## 10. Obtener Perfil de Empresa

Obtiene el perfil de la empresa autenticada.

**Endpoint:** `GET /api/users/empresa/profile`

**Autenticación:** Requerida (JWT - Rol: empresa)

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-emp-123",
  "nombreEmpresa": "Transportes ABC S.A.S",
  "razonSocial": "Transportes ABC Sociedad por Acciones Simplificada",
  "nit": "900123456-1",
  "fechaMatricula": "2020-03-15",
  "direccion": "Calle 100 #15-20, Bogotá",
  "celular": "3101234567",
  "tipoSociedad": "S.A.S",
  "nombreRepresentanteLegal": "María López",
  "cedulaRepresentanteLegal": "52123456",
  "verificado": true
}
```

**Errores:**
- `403 Forbidden`: El usuario no es una empresa

---

## 11. Obtener Perfil Público de Conductor

Obtiene el perfil público de un conductor por su ID.

**Endpoint:** `GET /api/users/conductor/:id/public`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID del conductor

**Ejemplo:** `GET /api/users/conductor/uuid-cond-123/public`

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-cond-123",
  "nombres": "Juan",
  "apellidos": "Pérez García",
  "lugarResidencia": "Bogotá",
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Sencillo",
  "peso": 10.5,
  "volumen": 40,
  "dimensiones": "6.1m x 2.44m x 2.59m",
  "totalViajes": 15,
  "calificacion": 4.5,
  "verificado": true,
  "fotoPerfil": "https://example.com/foto.jpg",
  "fotoVehiculo": "https://example.com/vehiculo.jpg"
}
```

**Errores:**
- `404 Not Found`: Conductor no encontrado

---

## 12. Obtener Perfil Público de Empresa

Obtiene el perfil público de una empresa por su ID.

**Endpoint:** `GET /api/users/empresa/:id/public`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID de la empresa

**Ejemplo:** `GET /api/users/empresa/uuid-emp-123/public`

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-emp-123",
  "nombreEmpresa": "Transportes ABC S.A.S",
  "razonSocial": "Transportes ABC Sociedad por Acciones Simplificada",
  "nit": "900123456-1",
  "direccion": "Calle 100 #15-20, Bogotá",
  "celular": "3101234567",
  "verificado": true
}
```

**Errores:**
- `404 Not Found`: Empresa no encontrada

---

## 13. Actualizar Perfil de Conductor

Actualiza el perfil del conductor autenticado.

**Endpoint:** `PUT /api/users/conductor/profile`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Body:**
```json
{
  "nombres": "Juan Carlos",
  "apellidos": "Pérez García",
  "lugarResidencia": "Medellín",
  "celular": "3009876543",
  "tipoVehiculo": "Tracto-camión",
  "tipoCarroceria": "Contenedor",
  "peso": 15,
  "volumen": 60,
  "dimensiones": "12m x 2.5m x 3m"
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Perfil actualizado exitosamente",
  "conductor": {
    "id": "uuid-cond-123",
    "nombres": "Juan Carlos",
    "apellidos": "Pérez García",
    "lugarResidencia": "Medellín",
    "celular": "3009876543",
    "tipoVehiculo": "Tracto-camión",
    "tipoCarroceria": "Contenedor",
    "peso": 15,
    "volumen": 60,
    "dimensiones": "12m x 2.5m x 3m"
  }
}
```

---

## 14. Verificar Conductor

Marca un conductor como verificado.

**Endpoint:** `PATCH /api/users/conductor/:id/verificar`

**Autenticación:** Requerida (JWT - Rol: admin o empresa)

**Parámetros de URL:**
- `id`: UUID del conductor

**Ejemplo:** `PATCH /api/users/conductor/uuid-cond-123/verificar`

**Respuesta Exitosa (200):**
```json
{
  "message": "Conductor verificado exitosamente",
  "conductor": {
    "id": "uuid-cond-123",
    "nombres": "Juan",
    "apellidos": "Pérez García",
    "verificado": true
  }
}
```

---

## 15. Desverificar Conductor

Marca un conductor como no verificado.

**Endpoint:** `PATCH /api/users/conductor/:id/desverificar`

**Autenticación:** Requerida (JWT - Rol: admin o empresa)

**Parámetros de URL:**
- `id`: UUID del conductor

**Ejemplo:** `PATCH /api/users/conductor/uuid-cond-123/desverificar`

**Respuesta Exitosa (200):**
```json
{
  "message": "Conductor desverificado exitosamente",
  "conductor": {
    "id": "uuid-cond-123",
    "verificado": false
  }
}
```

---

## 16. Cambiar Estado de Verificación de Conductor

Alterna el estado de verificación de un conductor.

**Endpoint:** `PATCH /api/users/conductor/:id/cambiar-verificacion`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID del conductor

**Ejemplo:** `PATCH /api/users/conductor/uuid-cond-123/cambiar-verificacion`

**Respuesta Exitosa (200):**
```json
{
  "message": "Estado de verificación actualizado",
  "conductor": {
    "id": "uuid-cond-123",
    "verificado": true
  }
}
```

---

## 17. Verificar Empresa

Marca una empresa como verificada.

**Endpoint:** `PATCH /api/users/empresa/:id/verificar`

**Autenticación:** Requerida (JWT - Rol: admin)

**Parámetros de URL:**
- `id`: UUID de la empresa

**Ejemplo:** `PATCH /api/users/empresa/uuid-emp-123/verificar`

**Respuesta Exitosa (200):**
```json
{
  "message": "Empresa verificada exitosamente",
  "empresa": {
    "id": "uuid-emp-123",
    "nombreEmpresa": "Transportes ABC S.A.S",
    "verificado": true
  }
}
```

---

## 18. Desverificar Empresa

Marca una empresa como no verificada.

**Endpoint:** `PATCH /api/users/empresa/:id/desverificar`

**Autenticación:** Requerida (JWT - Rol: admin)

**Parámetros de URL:**
- `id`: UUID de la empresa

**Ejemplo:** `PATCH /api/users/empresa/uuid-emp-123/desverificar`

**Respuesta Exitosa (200):**
```json
{
  "message": "Empresa desverificada exitosamente",
  "empresa": {
    "id": "uuid-emp-123",
    "verificado": false
  }
}
```

---

## 19. Cambiar Estado de Verificación de Empresa

Alterna el estado de verificación de una empresa.

**Endpoint:** `PATCH /api/users/empresa/:id/cambiar-verificacion`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID de la empresa

**Ejemplo:** `PATCH /api/users/empresa/uuid-emp-123/cambiar-verificacion`

**Respuesta Exitosa (200):**
```json
{
  "message": "Estado de verificación actualizado",
  "empresa": {
    "id": "uuid-emp-123",
    "verificado": false
  }
}
```

---

## 20. Obtener Estadísticas de Verificación

Obtiene estadísticas sobre usuarios verificados.

**Endpoint:** `GET /api/users/verificacion/estadisticas`

**Autenticación:** Requerida (JWT)

**Respuesta Exitosa (200):**
```json
{
  "conductores": {
    "total": 150,
    "verificados": 120,
    "noVerificados": 30,
    "porcentajeVerificacion": 80
  },
  "empresas": {
    "total": 50,
    "verificadas": 45,
    "noVerificadas": 5,
    "porcentajeVerificacion": 90
  }
}
```

---

## 21. Listar Conductores por Estado de Verificación

Lista conductores filtrados por su estado de verificación.

**Endpoint:** `GET /api/users/conductores/por-verificacion`

**Autenticación:** Requerida (JWT)

**Query Parameters:**
- `verificado`: `true` o `false`

**Ejemplo:** `GET /api/users/conductores/por-verificacion?verificado=true`

**Respuesta Exitosa (200):**
```json
{
  "total": 120,
  "conductores": [
    {
      "id": "uuid-cond-1",
      "nombres": "Juan",
      "apellidos": "Pérez",
      "verificado": true,
      "totalViajes": 15,
      "calificacion": 4.5
    },
    {
      "id": "uuid-cond-2",
      "nombres": "María",
      "apellidos": "González",
      "verificado": true,
      "totalViajes": 23,
      "calificacion": 4.8
    }
  ]
}
```

---

## 22. Listar Empresas por Estado de Verificación

Lista empresas filtradas por su estado de verificación.

**Endpoint:** `GET /api/users/empresas/por-verificacion`

**Autenticación:** Requerida (JWT)

**Query Parameters:**
- `verificado`: `true` o `false`

**Ejemplo:** `GET /api/users/empresas/por-verificacion?verificado=false`

**Respuesta Exitosa (200):**
```json
{
  "total": 5,
  "empresas": [
    {
      "id": "uuid-emp-1",
      "nombreEmpresa": "Transportes XYZ",
      "nit": "900123456-1",
      "verificado": false
    },
    {
      "id": "uuid-emp-2",
      "nombreEmpresa": "Logística del Sur",
      "nit": "900654321-2",
      "verificado": false
    }
  ]
}
```

---

# Módulo de Cargas

## 23. Crear Carga

Crea una nueva carga (publicación de carga por parte de una empresa).

**Endpoint:** `POST /api/cargas`

**Autenticación:** Requerida (JWT - Rol: empresa)

**Body:**
```json
{
  "ciudadOrigen": "Bogotá",
  "latitudOrigen": 4.710989,
  "longitudOrigen": -74.072092,
  "ciudadDestino": "Medellín",
  "latitudDestino": 6.244203,
  "longitudDestino": -75.581215,
  "distanciaKm": 415.5,
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Sencillo",
  "tipoCarga": "general",
  "peso": 5000,
  "ancho": 2.4,
  "alto": 2.5,
  "largo": 6.0,
  "fechaViaje": "2024-11-15",
  "valorEstimado": 2500000,
  "observaciones": "Carga frágil, manejar con cuidado"
}
```

**Valores permitidos para `tipoCarga`:**
- `general`
- `fragil`
- `refrigerada`
- `peligrosa`
- `a_granel`

**Campos Opcionales:**
- `latitudOrigen`
- `longitudOrigen`
- `latitudDestino`
- `longitudDestino`
- `distanciaKm`
- `ancho`
- `alto`
- `largo`
- `observaciones`

**Respuesta Exitosa (201):**
```json
{
  "message": "Carga creada exitosamente",
  "carga": {
    "id": "uuid-carga-123",
    "ciudadOrigen": "Bogotá",
    "ciudadDestino": "Medellín",
    "tipoVehiculo": "Camión",
    "tipoCarroceria": "Sencillo",
    "tipoCarga": "general",
    "peso": 5000,
    "fechaViaje": "2024-11-15",
    "valorEstimado": 2500000,
    "estado": "publicada",
    "publicadoPor": {
      "id": "uuid-emp-123",
      "email": "contacto@transportesabc.com"
    },
    "createdAt": "2024-10-19T15:30:00.000Z"
  }
}
```

**Errores:**
- `403 Forbidden`: Solo las empresas pueden crear cargas

---

## 24. Listar Todas las Cargas

Lista todas las cargas con filtros opcionales.

**Endpoint:** `GET /api/cargas`

**Autenticación:** Requerida (JWT)

**Query Parameters (todos opcionales):**
- `ciudadOrigen`: Filtrar por ciudad de origen
- `ciudadDestino`: Filtrar por ciudad de destino
- `tipoVehiculo`: Filtrar por tipo de vehículo
- `tipoCarga`: Filtrar por tipo de carga
- `estado`: Filtrar por estado (publicada, en_proceso, asignada, en_transito, entregada, cancelada)
- `fechaDesde`: Fecha mínima (formato: YYYY-MM-DD)
- `fechaHasta`: Fecha máxima (formato: YYYY-MM-DD)
- `pesoMin`: Peso mínimo en kg
- `pesoMax`: Peso máximo en kg
- `limit`: Cantidad de resultados (por defecto: 50)
- `offset`: Offset para paginación (por defecto: 0)

**Ejemplo:** `GET /api/cargas?ciudadOrigen=Bogotá&estado=publicada&limit=10`

**Respuesta Exitosa (200):**
```json
{
  "total": 25,
  "cargas": [
    {
      "id": "uuid-carga-1",
      "ciudadOrigen": "Bogotá",
      "ciudadDestino": "Medellín",
      "tipoVehiculo": "Camión",
      "tipoCarga": "general",
      "peso": 5000,
      "fechaViaje": "2024-11-15",
      "valorEstimado": 2500000,
      "estado": "publicada",
      "publicadoPor": {
        "id": "uuid-emp-1",
        "nombreEmpresa": "Transportes ABC"
      },
      "createdAt": "2024-10-19T15:30:00.000Z"
    },
    {
      "id": "uuid-carga-2",
      "ciudadOrigen": "Bogotá",
      "ciudadDestino": "Cali",
      "tipoVehiculo": "Camión",
      "tipoCarga": "refrigerada",
      "peso": 8000,
      "fechaViaje": "2024-11-20",
      "valorEstimado": 3500000,
      "estado": "publicada",
      "publicadoPor": {
        "id": "uuid-emp-2",
        "nombreEmpresa": "Logística del Sur"
      },
      "createdAt": "2024-10-19T16:00:00.000Z"
    }
  ]
}
```

---

## 25. Obtener Cargas Disponibles

Obtiene las cargas disponibles para ser tomadas por conductores.

**Endpoint:** `GET /api/cargas/disponibles`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Query Parameters (opcionales):**
- `ciudadOrigen`: Filtrar por ciudad de origen
- `ciudadDestino`: Filtrar por ciudad de destino
- `limit`: Cantidad de resultados

**Ejemplo:** `GET /api/cargas/disponibles?ciudadDestino=Medellín&limit=10`

**Respuesta Exitosa (200):**
```json
{
  "total": 15,
  "cargas": [
    {
      "id": "uuid-carga-1",
      "ciudadOrigen": "Bogotá",
      "ciudadDestino": "Medellín",
      "tipoVehiculo": "Camión",
      "tipoCarga": "general",
      "peso": 5000,
      "fechaViaje": "2024-11-15",
      "valorEstimado": 2500000,
      "estado": "publicada",
      "distanciaKm": 415.5,
      "empresa": {
        "nombreEmpresa": "Transportes ABC",
        "calificacion": 4.5,
        "verificado": true
      }
    }
  ]
}
```

---

## 26. Obtener Mis Cargas

Obtiene las cargas del usuario autenticado (empresa: cargas publicadas, conductor: cargas asignadas).

**Endpoint:** `GET /api/cargas/mis-cargas`

**Autenticación:** Requerida (JWT)

**Query Parameters (opcionales):**
- `estado`: Filtrar por estado

**Ejemplo:** `GET /api/cargas/mis-cargas?estado=asignada`

**Respuesta Exitosa para Empresa (200):**
```json
{
  "total": 10,
  "cargas": [
    {
      "id": "uuid-carga-1",
      "ciudadOrigen": "Bogotá",
      "ciudadDestino": "Medellín",
      "estado": "asignada",
      "conductorAsignado": {
        "id": "uuid-cond-1",
        "nombres": "Juan",
        "apellidos": "Pérez",
        "calificacion": 4.5
      },
      "valorEstimado": 2500000,
      "fechaViaje": "2024-11-15"
    }
  ]
}
```

**Respuesta Exitosa para Conductor (200):**
```json
{
  "total": 5,
  "cargas": [
    {
      "id": "uuid-carga-2",
      "ciudadOrigen": "Cali",
      "ciudadDestino": "Bogotá",
      "estado": "en_transito",
      "empresa": {
        "nombreEmpresa": "Logística del Sur",
        "celular": "3101234567"
      },
      "valorEstimado": 3000000,
      "fechaViaje": "2024-10-20"
    }
  ]
}
```

---

## 27. Obtener Estadísticas de Cargas

Obtiene estadísticas de cargas del usuario autenticado.

**Endpoint:** `GET /api/cargas/estadisticas`

**Autenticación:** Requerida (JWT)

**Respuesta Exitosa para Empresa (200):**
```json
{
  "totalCargas": 50,
  "cargasPorEstado": {
    "publicada": 15,
    "asignada": 10,
    "en_transito": 8,
    "entregada": 12,
    "cancelada": 5
  },
  "valorTotalPublicado": 125000000,
  "valorTotalEntregado": 30000000
}
```

**Respuesta Exitosa para Conductor (200):**
```json
{
  "totalCargasAsignadas": 25,
  "cargasPorEstado": {
    "asignada": 5,
    "en_transito": 3,
    "entregada": 15,
    "cancelada": 2
  },
  "valorTotalGanado": 50000000,
  "calificacionPromedio": 4.5
}
```

---

## 28. Obtener Detalles de una Carga

Obtiene los detalles completos de una carga específica.

**Endpoint:** `GET /api/cargas/:id`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID de la carga

**Ejemplo:** `GET /api/cargas/uuid-carga-123`

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-carga-123",
  "ciudadOrigen": "Bogotá",
  "latitudOrigen": 4.710989,
  "longitudOrigen": -74.072092,
  "ciudadDestino": "Medellín",
  "latitudDestino": 6.244203,
  "longitudDestino": -75.581215,
  "distanciaKm": 415.5,
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Sencillo",
  "tipoCarga": "general",
  "peso": 5000,
  "ancho": 2.4,
  "alto": 2.5,
  "largo": 6.0,
  "fechaViaje": "2024-11-15",
  "valorEstimado": 2500000,
  "observaciones": "Carga frágil, manejar con cuidado",
  "estado": "asignada",
  "publicadoPor": {
    "id": "uuid-emp-123",
    "email": "contacto@transportesabc.com",
    "nombreEmpresa": "Transportes ABC S.A.S",
    "celular": "3101234567",
    "verificado": true
  },
  "conductorAsignado": {
    "id": "uuid-cond-123",
    "nombres": "Juan",
    "apellidos": "Pérez García",
    "celular": "3001234567",
    "calificacion": 4.5,
    "totalViajes": 15,
    "verificado": true
  },
  "createdAt": "2024-10-19T15:30:00.000Z",
  "updatedAt": "2024-10-19T16:00:00.000Z"
}
```

**Errores:**
- `404 Not Found`: Carga no encontrada

---

## 29. Actualizar Carga

Actualiza los datos de una carga existente.

**Endpoint:** `PUT /api/cargas/:id`

**Autenticación:** Requerida (JWT - Rol: empresa, propietario de la carga)

**Parámetros de URL:**
- `id`: UUID de la carga

**Body:**
```json
{
  "ciudadDestino": "Cartagena",
  "latitudDestino": 10.391049,
  "longitudDestino": -75.479426,
  "valorEstimado": 3000000,
  "observaciones": "Cambio de destino"
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Carga actualizada exitosamente",
  "carga": {
    "id": "uuid-carga-123",
    "ciudadOrigen": "Bogotá",
    "ciudadDestino": "Cartagena",
    "valorEstimado": 3000000,
    "estado": "publicada",
    "updatedAt": "2024-10-19T17:00:00.000Z"
  }
}
```

**Errores:**
- `403 Forbidden`: No tienes permiso para actualizar esta carga
- `404 Not Found`: Carga no encontrada

---

## 30. Solicitar una Carga

Permite a un conductor solicitar o aplicar para una carga.

**Endpoint:** `PATCH /api/cargas/:id/solicitar`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Parámetros de URL:**
- `id`: UUID de la carga

**Ejemplo:** `PATCH /api/cargas/uuid-carga-123/solicitar`

**Body:** Vacío

**Respuesta Exitosa (200):**
```json
{
  "message": "Solicitud enviada exitosamente",
  "carga": {
    "id": "uuid-carga-123",
    "estado": "en_proceso"
  }
}
```

**Errores:**
- `400 Bad Request`: La carga no está disponible
- `404 Not Found`: Carga no encontrada

---

## 31. Asignar Conductor a una Carga

Asigna un conductor específico a una carga.

**Endpoint:** `PATCH /api/cargas/:id/asignar/:conductorId`

**Autenticación:** Requerida (JWT - Rol: empresa, propietario de la carga)

**Parámetros de URL:**
- `id`: UUID de la carga
- `conductorId`: UUID del conductor

**Ejemplo:** `PATCH /api/cargas/uuid-carga-123/asignar/uuid-cond-456`

**Body:** Vacío

**Respuesta Exitosa (200):**
```json
{
  "message": "Conductor asignado exitosamente",
  "carga": {
    "id": "uuid-carga-123",
    "estado": "asignada",
    "conductorAsignado": {
      "id": "uuid-cond-456",
      "nombres": "Juan",
      "apellidos": "Pérez"
    }
  }
}
```

**Errores:**
- `403 Forbidden`: No tienes permiso para asignar conductores
- `404 Not Found`: Carga o conductor no encontrado

---

## 32. Cambiar Estado de una Carga

Cambia el estado de una carga.

**Endpoint:** `PATCH /api/cargas/:id/estado`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID de la carga

**Body:**
```json
{
  "estado": "en_transito"
}
```

**Estados permitidos:**
- `publicada`
- `en_proceso`
- `asignada`
- `en_transito`
- `entregada`
- `cancelada`

**Respuesta Exitosa (200):**
```json
{
  "message": "Estado actualizado exitosamente",
  "carga": {
    "id": "uuid-carga-123",
    "estado": "en_transito",
    "updatedAt": "2024-10-19T18:00:00.000Z"
  }
}
```

**Errores:**
- `403 Forbidden`: No tienes permiso para cambiar el estado
- `404 Not Found`: Carga no encontrada

---

## 33. Eliminar Carga

Elimina una carga del sistema.

**Endpoint:** `DELETE /api/cargas/:id`

**Autenticación:** Requerida (JWT - Rol: empresa, propietario de la carga)

**Parámetros de URL:**
- `id`: UUID de la carga

**Ejemplo:** `DELETE /api/cargas/uuid-carga-123`

**Respuesta Exitosa (200):**
```json
{
  "message": "Carga eliminada exitosamente"
}
```

**Errores:**
- `403 Forbidden`: No tienes permiso para eliminar esta carga
- `404 Not Found`: Carga no encontrada

---

# Módulo de Disponibilidad

## 34. Crear Disponibilidad

Crea una nueva disponibilidad (oferta de ruta por parte de un conductor).

**Endpoint:** `POST /api/disponibilidad`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Body:**
```json
{
  "puntoInicio": "Bogotá",
  "latitudInicio": 4.710989,
  "longitudInicio": -74.072092,
  "puntoFinal": "Medellín",
  "latitudFinal": 6.244203,
  "longitudFinal": -75.581215,
  "distanciaKm": 415.5,
  "horarioDesde": "08:00",
  "horarioHasta": "18:00",
  "lunes": true,
  "martes": true,
  "miercoles": true,
  "jueves": true,
  "viernes": true,
  "sabado": false,
  "domingo": false,
  "todos": false,
  "valorEstimadoFlete": 2000000,
  "tipoVehiculo": "Camión",
  "caracteristicasVehiculo": "Camión refrigerado con capacidad de 10 toneladas",
  "observaciones": "Disponible para carga refrigerada"
}
```

**Campos Opcionales:**
- `latitudInicio`
- `longitudInicio`
- `latitudFinal`
- `longitudFinal`
- `distanciaKm`
- `horarioDesde`
- `horarioHasta`
- `lunes`, `martes`, `miercoles`, `jueves`, `viernes`, `sabado`, `domingo`
- `todos` (si es true, disponible todos los días)
- `caracteristicasVehiculo`
- `observaciones`

**Respuesta Exitosa (201):**
```json
{
  "message": "Disponibilidad creada exitosamente",
  "disponibilidad": {
    "id": "uuid-disp-123",
    "puntoInicio": "Bogotá",
    "puntoFinal": "Medellín",
    "distanciaKm": 415.5,
    "horarioDesde": "08:00",
    "horarioHasta": "18:00",
    "lunes": true,
    "martes": true,
    "miercoles": true,
    "jueves": true,
    "viernes": true,
    "valorEstimadoFlete": 2000000,
    "tipoVehiculo": "Camión",
    "activo": true,
    "conductor": {
      "id": "uuid-cond-123",
      "nombres": "Juan",
      "apellidos": "Pérez"
    },
    "createdAt": "2024-10-19T15:30:00.000Z"
  }
}
```

**Errores:**
- `403 Forbidden`: Solo los conductores pueden crear disponibilidades

---

## 35. Listar Todas las Disponibilidades

Lista todas las disponibilidades con filtros opcionales.

**Endpoint:** `GET /api/disponibilidad`

**Autenticación:** Requerida (JWT)

**Query Parameters (todos opcionales):**
- `puntoInicio`: Filtrar por punto de inicio
- `puntoFinal`: Filtrar por punto final
- `tipoVehiculo`: Filtrar por tipo de vehículo
- `activo`: Filtrar por estado activo (true/false)
- `fechaDisponible`: Fecha específica (formato: YYYY-MM-DD)
- `limit`: Cantidad de resultados (por defecto: 50)
- `offset`: Offset para paginación (por defecto: 0)

**Ejemplo:** `GET /api/disponibilidad?puntoInicio=Bogotá&activo=true&limit=10`

**Respuesta Exitosa (200):**
```json
{
  "total": 30,
  "disponibilidades": [
    {
      "id": "uuid-disp-1",
      "puntoInicio": "Bogotá",
      "puntoFinal": "Medellín",
      "tipoVehiculo": "Camión",
      "valorEstimadoFlete": 2000000,
      "horarioDesde": "08:00",
      "horarioHasta": "18:00",
      "activo": true,
      "conductor": {
        "id": "uuid-cond-1",
        "nombres": "Juan",
        "apellidos": "Pérez",
        "calificacion": 4.5,
        "verificado": true
      },
      "createdAt": "2024-10-19T15:30:00.000Z"
    }
  ]
}
```

---

## 36. Obtener Disponibilidades Activas

Obtiene las disponibilidades activas (para que empresas las vean).

**Endpoint:** `GET /api/disponibilidad/disponibles`

**Autenticación:** Requerida (JWT - Rol: empresa)

**Query Parameters (opcionales):**
- `puntoInicio`: Filtrar por punto de inicio
- `puntoFinal`: Filtrar por punto final
- `tipoVehiculo`: Filtrar por tipo de vehículo
- `limit`: Cantidad de resultados

**Ejemplo:** `GET /api/disponibilidad/disponibles?puntoFinal=Medellín&limit=10`

**Respuesta Exitosa (200):**
```json
{
  "total": 15,
  "disponibilidades": [
    {
      "id": "uuid-disp-1",
      "puntoInicio": "Bogotá",
      "puntoFinal": "Medellín",
      "tipoVehiculo": "Camión",
      "valorEstimadoFlete": 2000000,
      "distanciaKm": 415.5,
      "conductor": {
        "nombres": "Juan",
        "apellidos": "Pérez",
        "calificacion": 4.5,
        "totalViajes": 15,
        "verificado": true,
        "tipoVehiculo": "Camión",
        "peso": 10.5,
        "volumen": 40
      }
    }
  ]
}
```

---

## 37. Obtener Mis Disponibilidades

Obtiene las disponibilidades del conductor autenticado.

**Endpoint:** `GET /api/disponibilidad/mis-disponibilidades`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Query Parameters (opcionales):**
- `activo`: Filtrar por estado activo (true/false)

**Ejemplo:** `GET /api/disponibilidad/mis-disponibilidades?activo=true`

**Respuesta Exitosa (200):**
```json
{
  "total": 5,
  "disponibilidades": [
    {
      "id": "uuid-disp-1",
      "puntoInicio": "Bogotá",
      "puntoFinal": "Medellín",
      "valorEstimadoFlete": 2000000,
      "activo": true,
      "horarioDesde": "08:00",
      "horarioHasta": "18:00",
      "lunes": true,
      "martes": true,
      "createdAt": "2024-10-19T15:30:00.000Z"
    }
  ]
}
```

---

## 38. Obtener Estadísticas de Disponibilidad

Obtiene estadísticas de disponibilidades del conductor autenticado.

**Endpoint:** `GET /api/disponibilidad/estadisticas`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Respuesta Exitosa (200):**
```json
{
  "totalDisponibilidades": 10,
  "disponibilidadesActivas": 5,
  "disponibilidadesInactivas": 5,
  "valorEstimadoTotal": 20000000,
  "rutaMasComun": {
    "origen": "Bogotá",
    "destino": "Medellín",
    "frecuencia": 3
  }
}
```

---

## 39. Obtener Detalles de una Disponibilidad

Obtiene los detalles completos de una disponibilidad específica.

**Endpoint:** `GET /api/disponibilidad/:id`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID de la disponibilidad

**Ejemplo:** `GET /api/disponibilidad/uuid-disp-123`

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-disp-123",
  "puntoInicio": "Bogotá",
  "latitudInicio": 4.710989,
  "longitudInicio": -74.072092,
  "puntoFinal": "Medellín",
  "latitudFinal": 6.244203,
  "longitudFinal": -75.581215,
  "distanciaKm": 415.5,
  "horarioDesde": "08:00",
  "horarioHasta": "18:00",
  "lunes": true,
  "martes": true,
  "miercoles": true,
  "jueves": true,
  "viernes": true,
  "sabado": false,
  "domingo": false,
  "valorEstimadoFlete": 2000000,
  "tipoVehiculo": "Camión",
  "caracteristicasVehiculo": "Camión refrigerado con capacidad de 10 toneladas",
  "observaciones": "Disponible para carga refrigerada",
  "activo": true,
  "conductor": {
    "id": "uuid-cond-123",
    "nombres": "Juan",
    "apellidos": "Pérez García",
    "celular": "3001234567",
    "calificacion": 4.5,
    "totalViajes": 15,
    "verificado": true,
    "tipoVehiculo": "Camión",
    "peso": 10.5,
    "volumen": 40
  },
  "createdAt": "2024-10-19T15:30:00.000Z",
  "updatedAt": "2024-10-19T15:30:00.000Z"
}
```

**Errores:**
- `404 Not Found`: Disponibilidad no encontrada

---

## 40. Obtener Días Disponibles

Obtiene los días de la semana en que la disponibilidad está activa.

**Endpoint:** `GET /api/disponibilidad/:id/dias`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID de la disponibilidad

**Ejemplo:** `GET /api/disponibilidad/uuid-disp-123/dias`

**Respuesta Exitosa (200):**
```json
{
  "disponibilidadId": "uuid-disp-123",
  "diasActivos": ["lunes", "martes", "miercoles", "jueves", "viernes"],
  "horario": {
    "desde": "08:00",
    "hasta": "18:00"
  }
}
```

---

## 41. Actualizar Disponibilidad

Actualiza los datos de una disponibilidad existente.

**Endpoint:** `PUT /api/disponibilidad/:id`

**Autenticación:** Requerida (JWT - Rol: conductor, propietario de la disponibilidad)

**Parámetros de URL:**
- `id`: UUID de la disponibilidad

**Body:**
```json
{
  "puntoFinal": "Cartagena",
  "latitudFinal": 10.391049,
  "longitudFinal": -75.479426,
  "valorEstimadoFlete": 3000000,
  "sabado": true,
  "observaciones": "Ahora también disponible los sábados"
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Disponibilidad actualizada exitosamente",
  "disponibilidad": {
    "id": "uuid-disp-123",
    "puntoInicio": "Bogotá",
    "puntoFinal": "Cartagena",
    "valorEstimadoFlete": 3000000,
    "sabado": true,
    "updatedAt": "2024-10-19T17:00:00.000Z"
  }
}
```

**Errores:**
- `403 Forbidden`: No tienes permiso para actualizar esta disponibilidad
- `404 Not Found`: Disponibilidad no encontrada

---

## 42. Cambiar Estado de Disponibilidad

Cambia el estado activo/inactivo de una disponibilidad.

**Endpoint:** `PATCH /api/disponibilidad/:id/estado`

**Autenticación:** Requerida (JWT - Rol: conductor, propietario de la disponibilidad)

**Parámetros de URL:**
- `id`: UUID de la disponibilidad

**Body:**
```json
{
  "activo": false
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Estado actualizado exitosamente",
  "disponibilidad": {
    "id": "uuid-disp-123",
    "activo": false,
    "updatedAt": "2024-10-19T18:00:00.000Z"
  }
}
```

**Errores:**
- `403 Forbidden`: No tienes permiso para cambiar el estado
- `404 Not Found`: Disponibilidad no encontrada

---

## 43. Desactivar Disponibilidad

Desactiva una disponibilidad (atajo para cambiar estado a inactivo).

**Endpoint:** `PATCH /api/disponibilidad/:id/desactivar`

**Autenticación:** Requerida (JWT - Rol: conductor, propietario de la disponibilidad)

**Parámetros de URL:**
- `id`: UUID de la disponibilidad

**Ejemplo:** `PATCH /api/disponibilidad/uuid-disp-123/desactivar`

**Body:** Vacío

**Respuesta Exitosa (200):**
```json
{
  "message": "Disponibilidad desactivada exitosamente",
  "disponibilidad": {
    "id": "uuid-disp-123",
    "activo": false
  }
}
```

---

## 44. Eliminar Disponibilidad

Elimina una disponibilidad del sistema.

**Endpoint:** `DELETE /api/disponibilidad/:id`

**Autenticación:** Requerida (JWT - Rol: conductor, propietario de la disponibilidad)

**Parámetros de URL:**
- `id`: UUID de la disponibilidad

**Ejemplo:** `DELETE /api/disponibilidad/uuid-disp-123`

**Respuesta Exitosa (200):**
```json
{
  "message": "Disponibilidad eliminada exitosamente"
}
```

**Errores:**
- `403 Forbidden`: No tienes permiso para eliminar esta disponibilidad
- `404 Not Found`: Disponibilidad no encontrada

---

# Módulo de Viajes

## 45. Buscar Viajes Compatibles

Busca viajes compatibles entre cargas y disponibilidades con filtros.

**Endpoint:** `GET /api/viajes/buscar`

**Autenticación:** Requerida (JWT)

**Query Parameters (todos opcionales):**
- `origen`: Filtrar por ciudad de origen
- `destino`: Filtrar por ciudad de destino
- `tipoVehiculo`: Filtrar por tipo de vehículo
- `fechaDesde`: Fecha mínima (formato: YYYY-MM-DD)
- `fechaHasta`: Fecha máxima (formato: YYYY-MM-DD)
- `estado`: Filtrar por estado
- `limit`: Cantidad de resultados (por defecto: 50)
- `offset`: Offset para paginación (por defecto: 0)

**Ejemplo:** `GET /api/viajes/buscar?origen=Bogotá&destino=Medellín&estado=disponible&limit=10`

**Respuesta Exitosa (200):**
```json
{
  "total": 20,
  "viajes": [
    {
      "id": "uuid-viaje-1",
      "origen": "Bogotá",
      "destino": "Medellín",
      "peso": 5,
      "volumen": 30,
      "tipoVehiculo": "Camión",
      "tipoCarroceria": "Sencillo",
      "tipoMercancia": "general",
      "valorCarga": 2500000,
      "fechaSalida": "2024-11-15T08:00:00.000Z",
      "estado": "disponible",
      "empresa": {
        "id": "uuid-emp-1",
        "nombreEmpresa": "Transportes ABC",
        "calificacionEmpresa": 4.5,
        "totalViajesEmpresa": 50,
        "telefonoContacto": "3101234567"
      },
      "carga": {
        "id": "uuid-carga-1",
        "ciudadOrigen": "Bogotá",
        "ciudadDestino": "Medellín"
      }
    }
  ]
}
```

---

## 46. Obtener Mis Viajes

Obtiene los viajes del usuario autenticado (empresa: viajes de sus cargas, conductor: viajes asignados).

**Endpoint:** `GET /api/viajes/mis-viajes`

**Autenticación:** Requerida (JWT)

**Query Parameters (opcionales):**
- `estado`: Filtrar por estado

**Ejemplo:** `GET /api/viajes/mis-viajes?estado=en_progreso`

**Respuesta Exitosa para Conductor (200):**
```json
{
  "total": 8,
  "viajes": [
    {
      "id": "uuid-viaje-1",
      "origen": "Bogotá",
      "destino": "Medellín",
      "estado": "en_progreso",
      "valorCarga": 2500000,
      "fechaSalida": "2024-10-20T08:00:00.000Z",
      "empresa": {
        "nombreEmpresa": "Transportes ABC",
        "telefonoContacto": "3101234567",
        "calificacionEmpresa": 4.5
      },
      "observaciones": "Entrega en la tarde"
    }
  ]
}
```

**Respuesta Exitosa para Empresa (200):**
```json
{
  "total": 15,
  "viajes": [
    {
      "id": "uuid-viaje-2",
      "origen": "Cali",
      "destino": "Bogotá",
      "estado": "confirmado",
      "valorCarga": 3000000,
      "fechaSalida": "2024-10-22T10:00:00.000Z",
      "conductor": {
        "id": "uuid-cond-1",
        "nombres": "Juan",
        "apellidos": "Pérez",
        "celular": "3001234567",
        "calificacion": 4.5
      }
    }
  ]
}
```

---

## 47. Obtener Estadísticas de Viajes

Obtiene estadísticas de viajes del usuario autenticado.

**Endpoint:** `GET /api/viajes/estadisticas`

**Autenticación:** Requerida (JWT)

**Respuesta Exitosa para Conductor (200):**
```json
{
  "totalViajes": 25,
  "viajesPorEstado": {
    "disponible": 2,
    "solicitado": 3,
    "confirmado": 5,
    "en_progreso": 2,
    "completado": 10,
    "cancelado": 3
  },
  "valorTotalGanado": 50000000,
  "calificacionPromedio": 4.5,
  "rutaMasRecurrente": {
    "origen": "Bogotá",
    "destino": "Medellín",
    "frecuencia": 8
  }
}
```

**Respuesta Exitosa para Empresa (200):**
```json
{
  "totalViajes": 40,
  "viajesPorEstado": {
    "disponible": 5,
    "solicitado": 8,
    "confirmado": 10,
    "en_progreso": 5,
    "completado": 10,
    "cancelado": 2
  },
  "valorTotalInvertido": 100000000,
  "ahorro": 15000000,
  "conductoresUnicos": 15
}
```

---

## 48. Obtener Detalles de un Viaje

Obtiene los detalles completos de un viaje específico.

**Endpoint:** `GET /api/viajes/:id`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID del viaje

**Ejemplo:** `GET /api/viajes/uuid-viaje-123`

**Respuesta Exitosa (200):**
```json
{
  "id": "uuid-viaje-123",
  "origen": "Bogotá",
  "destino": "Medellín",
  "peso": 5,
  "volumen": 30,
  "tipoVehiculo": "Camión",
  "tipoCarroceria": "Sencillo",
  "tipoMercancia": "general",
  "valorCarga": 2500000,
  "fechaSalida": "2024-11-15T08:00:00.000Z",
  "horaSalida": "08:00",
  "duracionEstimada": 8.5,
  "telefonoContacto": "3101234567",
  "observaciones": "Entrega en bodega principal",
  "estado": "confirmado",
  "empresa": {
    "id": "uuid-emp-123",
    "nombreEmpresa": "Transportes ABC S.A.S",
    "calificacionEmpresa": 4.5,
    "totalViajesEmpresa": 50,
    "telefonoContacto": "3101234567"
  },
  "conductor": {
    "id": "uuid-cond-123",
    "nombres": "Juan",
    "apellidos": "Pérez García",
    "celular": "3001234567",
    "calificacion": 4.5,
    "totalViajes": 15,
    "verificado": true
  },
  "carga": {
    "id": "uuid-carga-123",
    "ciudadOrigen": "Bogotá",
    "ciudadDestino": "Medellín",
    "tipoCarga": "general"
  },
  "createdAt": "2024-10-19T15:30:00.000Z",
  "updatedAt": "2024-10-19T16:00:00.000Z"
}
```

**Errores:**
- `404 Not Found`: Viaje no encontrado

---

## 49. Solicitar un Viaje

Permite a un conductor solicitar o aplicar para un viaje.

**Endpoint:** `POST /api/viajes/:id/solicitar`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Parámetros de URL:**
- `id`: UUID del viaje

**Ejemplo:** `POST /api/viajes/uuid-viaje-123/solicitar`

**Body:** Vacío o con información adicional:
```json
{
  "mensaje": "Tengo experiencia en este tipo de carga"
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Solicitud enviada exitosamente",
  "viaje": {
    "id": "uuid-viaje-123",
    "estado": "solicitado"
  }
}
```

**Errores:**
- `400 Bad Request`: El viaje no está disponible
- `404 Not Found`: Viaje no encontrado

---

## 50. Confirmar Viaje

Confirma un viaje (empresa acepta al conductor o conductor acepta la carga).

**Endpoint:** `PATCH /api/viajes/:id/confirmar`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID del viaje

**Ejemplo:** `PATCH /api/viajes/uuid-viaje-123/confirmar`

**Body:** Vacío

**Respuesta Exitosa (200):**
```json
{
  "message": "Viaje confirmado exitosamente",
  "viaje": {
    "id": "uuid-viaje-123",
    "estado": "confirmado",
    "fechaSalida": "2024-11-15T08:00:00.000Z",
    "conductor": {
      "nombres": "Juan",
      "apellidos": "Pérez"
    },
    "empresa": {
      "nombreEmpresa": "Transportes ABC"
    }
  }
}
```

**Errores:**
- `400 Bad Request`: El viaje no puede ser confirmado en su estado actual
- `403 Forbidden`: No tienes permiso para confirmar este viaje
- `404 Not Found`: Viaje no encontrado

---

## 51. Iniciar Viaje

Inicia un viaje (el conductor comienza el trayecto).

**Endpoint:** `PATCH /api/viajes/:id/iniciar`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Parámetros de URL:**
- `id`: UUID del viaje

**Ejemplo:** `PATCH /api/viajes/uuid-viaje-123/iniciar`

**Body:** Vacío o con información adicional:
```json
{
  "coordenadasInicio": {
    "latitud": 4.710989,
    "longitud": -74.072092
  },
  "horaInicio": "2024-10-20T08:15:00.000Z"
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Viaje iniciado exitosamente",
  "viaje": {
    "id": "uuid-viaje-123",
    "estado": "en_progreso",
    "fechaInicio": "2024-10-20T08:15:00.000Z"
  }
}
```

**Errores:**
- `400 Bad Request`: El viaje debe estar confirmado para ser iniciado
- `403 Forbidden`: Solo el conductor asignado puede iniciar el viaje
- `404 Not Found`: Viaje no encontrado

---

## 52. Completar Viaje

Marca un viaje como completado (el conductor llegó a destino).

**Endpoint:** `PATCH /api/viajes/:id/completar`

**Autenticación:** Requerida (JWT - Rol: conductor)

**Parámetros de URL:**
- `id`: UUID del viaje

**Ejemplo:** `PATCH /api/viajes/uuid-viaje-123/completar`

**Body:** Vacío o con información adicional:
```json
{
  "coordenadasFin": {
    "latitud": 6.244203,
    "longitud": -75.581215
  },
  "horaFin": "2024-10-20T18:30:00.000Z",
  "observaciones": "Entrega realizada sin novedad"
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Viaje completado exitosamente",
  "viaje": {
    "id": "uuid-viaje-123",
    "estado": "completado",
    "fechaFin": "2024-10-20T18:30:00.000Z",
    "duracionReal": 10.25
  }
}
```

**Errores:**
- `400 Bad Request`: El viaje debe estar en progreso para ser completado
- `403 Forbidden`: Solo el conductor asignado puede completar el viaje
- `404 Not Found`: Viaje no encontrado

---

## 53. Cancelar Viaje

Cancela un viaje con una razón.

**Endpoint:** `PATCH /api/viajes/:id/cancelar`

**Autenticación:** Requerida (JWT)

**Parámetros de URL:**
- `id`: UUID del viaje

**Body:**
```json
{
  "motivo": "Inconveniente mecánico con el vehículo"
}
```

**Respuesta Exitosa (200):**
```json
{
  "message": "Viaje cancelado exitosamente",
  "viaje": {
    "id": "uuid-viaje-123",
    "estado": "cancelado",
    "motivoCancelacion": "Inconveniente mecánico con el vehículo",
    "canceladoPor": "conductor",
    "fechaCancelacion": "2024-10-20T10:00:00.000Z"
  }
}
```

**Errores:**
- `400 Bad Request`: El viaje no puede ser cancelado en su estado actual
- `403 Forbidden`: No tienes permiso para cancelar este viaje
- `404 Not Found`: Viaje no encontrado

---

## 54. Sincronizar Viajes

Sincroniza viajes desde las cargas (crea viajes a partir de cargas publicadas).

**Endpoint:** `POST /api/viajes/sync`

**Autenticación:** Requerida (JWT - Rol: admin o sistema)

**Body:** Vacío

**Respuesta Exitosa (200):**
```json
{
  "message": "Viajes sincronizados exitosamente",
  "viajesCreados": 15,
  "viajesActualizados": 8
}
```

---

# Códigos de Estado HTTP

## Códigos de Éxito

- **200 OK**: Petición exitosa
- **201 Created**: Recurso creado exitosamente
- **204 No Content**: Petición exitosa sin contenido de respuesta

## Códigos de Error del Cliente

- **400 Bad Request**: Datos de entrada inválidos o petición mal formada
- **401 Unauthorized**: No autenticado o token inválido
- **403 Forbidden**: No tiene permisos para realizar esta acción
- **404 Not Found**: Recurso no encontrado
- **409 Conflict**: Conflicto con el estado actual (ej: email ya registrado)
- **422 Unprocessable Entity**: Entidad no procesable (validación fallida)

## Códigos de Error del Servidor

- **500 Internal Server Error**: Error interno del servidor
- **503 Service Unavailable**: Servicio no disponible temporalmente

---

# Modelos de Datos

## Usuario (User)

```typescript
{
  id: string (UUID)
  email: string
  role: 'conductor' | 'empresa' | 'admin'
  createdAt: Date
  updatedAt: Date
}
```

## Conductor

```typescript
{
  id: string (UUID)
  user: User
  nombres: string
  apellidos: string
  fechaNacimiento: Date
  numeroDocumento: string
  lugarResidencia: string
  celular: string
  tipoVehiculo?: string
  tipoCarroceria?: string
  peso?: number (toneladas)
  volumen?: number (m³)
  dimensiones?: string
  totalViajes: number
  calificacion: number (0-5)
  verificado: boolean
  fotoPerfil?: string
  fotoVehiculo?: string
  createdAt: Date
  updatedAt: Date
}
```

## Empresa

```typescript
{
  id: string (UUID)
  user: User
  nombreEmpresa: string
  razonSocial: string
  nit: string (único)
  fechaMatricula: Date
  direccion: string
  celular: string
  tipoSociedad: string
  nombreRepresentanteLegal: string
  cedulaRepresentanteLegal: string
  verificado: boolean
  createdAt: Date
  updatedAt: Date
}
```

## Carga

```typescript
{
  id: string (UUID)
  publicadoPor: User (Empresa)
  conductorAsignado?: User (Conductor)
  ciudadOrigen: string
  latitudOrigen?: number
  longitudOrigen?: number
  ciudadDestino: string
  latitudDestino?: number
  longitudDestino?: number
  distanciaKm?: number
  tipoVehiculo: string
  tipoCarroceria: string
  tipoCarga: 'general' | 'fragil' | 'refrigerada' | 'peligrosa' | 'a_granel'
  peso: number (kg)
  ancho?: number (metros)
  alto?: number (metros)
  largo?: number (metros)
  fechaViaje: Date
  valorEstimado: number (COP)
  observaciones?: string
  estado: 'publicada' | 'en_proceso' | 'asignada' | 'en_transito' | 'entregada' | 'cancelada'
  createdAt: Date
  updatedAt: Date
}
```

## Disponibilidad

```typescript
{
  id: string (UUID)
  conductor: User (Conductor)
  puntoInicio: string
  latitudInicio?: number
  longitudInicio?: number
  puntoFinal: string
  latitudFinal?: number
  longitudFinal?: number
  distanciaKm?: number
  horarioDesde?: string (HH:mm)
  horarioHasta?: string (HH:mm)
  lunes?: boolean
  martes?: boolean
  miercoles?: boolean
  jueves?: boolean
  viernes?: boolean
  sabado?: boolean
  domingo?: boolean
  todos?: boolean
  valorEstimadoFlete: number (COP)
  tipoVehiculo: string
  caracteristicasVehiculo?: string
  observaciones?: string
  activo: boolean
  createdAt: Date
  updatedAt: Date
}
```

## Viaje

```typescript
{
  id: string (UUID)
  carga: Carga
  empresa: User (Empresa)
  nombreEmpresa: string
  calificacionEmpresa: number
  totalViajesEmpresa: number
  conductor?: User (Conductor)
  origen: string
  destino: string
  peso: number (toneladas)
  volumen: number (m³)
  tipoVehiculo: string
  tipoCarroceria: string
  tipoMercancia: string
  valorCarga: number (COP)
  fechaSalida: Date
  horaSalida?: string
  duracionEstimada?: number (horas)
  telefonoContacto?: string
  observaciones?: string
  estado: 'disponible' | 'solicitado' | 'confirmado' | 'en_progreso' | 'completado' | 'cancelado'
  motivoCancelacion?: string
  createdAt: Date
  updatedAt: Date
}
```

---

## Notas Adicionales

### Formato de Fechas

Las fechas se manejan en formato ISO 8601:
- `YYYY-MM-DD` para fechas (ej: `2024-10-19`)
- `YYYY-MM-DDTHH:mm:ss.sssZ` para timestamps (ej: `2024-10-19T15:30:00.000Z`)

### Formato de Horarios

Los horarios se manejan en formato `HH:mm` (24 horas):
- Ejemplo: `08:00`, `18:30`

### Validación de Celulares

- Colombia: 10 dígitos o formato `+57` seguido de 10 dígitos
- Ejemplo: `3001234567` o `+573001234567`

### Estados de Carga

1. **publicada**: Carga recién publicada, disponible
2. **en_proceso**: Conductores han solicitado la carga
3. **asignada**: Conductor asignado a la carga
4. **en_transito**: Carga en camino
5. **entregada**: Carga entregada exitosamente
6. **cancelada**: Carga cancelada

### Estados de Viaje

1. **disponible**: Viaje disponible para conductores
2. **solicitado**: Conductor ha solicitado el viaje
3. **confirmado**: Viaje confirmado, listo para iniciar
4. **en_progreso**: Viaje en curso
5. **completado**: Viaje completado exitosamente
6. **cancelado**: Viaje cancelado

---

**Última actualización:** 19 de octubre de 2024

**Versión de la documentación:** 1.0.0
