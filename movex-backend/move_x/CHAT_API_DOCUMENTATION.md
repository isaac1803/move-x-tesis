# Documentación del Sistema de Chat - MoveX Backend

## Resumen de Implementación

Se ha implementado un sistema de chat completo para la comunicación entre empresas y conductores en viajes. El sistema incluye:

1. **Endpoint mejorado** de información de empresa con datos de contacto
2. **MongoDB** integrado al sistema para almacenar mensajes
3. **Sistema de chat** con soporte para mensajes de texto e imágenes
4. **Conversaciones** asociadas a viajes específicos

---

## 1. Endpoint de Información de Empresa

### GET `/api/users/empresa/:id/info-resumida`

Obtiene información completa de una empresa incluyendo datos de contacto.

**Respuesta:**
```json
{
  "id": "uuid-empresa",
  "userId": "uuid-user",
  "tipo": "empresa",
  "nombreCompleto": "Transportes MoveX SAS",
  "nombreEmpresa": "Transportes MoveX SAS",
  "razonSocial": "Transportes MoveX Sociedad por Acciones Simplificada",
  "nit": "900123456-7",
  "logo": "/uploads/logos/logo-123456.jpg",
  "calificacion": 4.5,
  "totalViajes": 150,
  "verificado": true,
  "contacto": {
    "celular": "+57 300 123 4567",
    "email": "contacto@movex.com",
    "direccion": "Calle 123 #45-67, Bogotá",
    "nombreRepresentanteLegal": "Juan Pérez",
    "cedulaRepresentanteLegal": "12345678"
  },
  "tipoSociedad": "SAS",
  "fechaMatricula": "2020-01-15"
}
```

**Ejemplo de uso en la app:**
```typescript
// En trip_details, al presionar el botón de contactar empresa
const response = await fetch(`/api/users/empresa/${empresaId}/info-resumida`, {
  headers: {
    'Authorization': `Bearer ${token}`
  }
});
const empresaInfo = await response.json();

// Mostrar en una vista modal o pantalla
// empresaInfo.contacto.celular
// empresaInfo.contacto.email
// empresaInfo.contacto.direccion
```

---

## 2. Configuración de MongoDB

### Docker Compose

MongoDB se agregó al archivo `docker/docker-compose.yml`:

```yaml
mongodb:
  image: mongo:7.0
  container_name: move_x_mongodb
  restart: unless-stopped
  environment:
    MONGO_INITDB_ROOT_USERNAME: move_x_admin
    MONGO_INITDB_ROOT_PASSWORD: tu_password_mongo
    MONGO_INITDB_DATABASE: move_x_chat
  ports:
    - "27017:27017"
  volumes:
    - mongodb_data:/data/db
    - mongodb_config:/data/configdb
```

### Iniciar MongoDB

```bash
cd docker
docker-compose up -d mongodb
```

### Variables de Entorno (.env)

```env
MONGODB_URI=mongodb://move_x_admin:tu_password_mongo@localhost:27017/move_x_chat?authSource=admin
```

---

## 3. API de Chat

### Esquema de Datos

#### Mensaje (MongoDB)
```typescript
{
  viajeId: string;              // ID del viaje
  remitenteId: string;          // ID del usuario que envía
  remitenteNombre: string;      // Nombre del remitente
  remitenteTipo: string;        // 'conductor' | 'empresa' | 'usuario'
  destinatarioId: string;       // ID del destinatario
  destinatarioNombre: string;   // Nombre del destinatario
  destinatarioTipo: string;     // 'conductor' | 'empresa' | 'usuario'
  tipo: 'texto' | 'imagen';     // Tipo de mensaje
  contenido: string;            // Contenido del mensaje
  archivos: [{                  // Imágenes adjuntas
    url: string;
    tipo: string;
    nombre: string;
    tamano: number;
  }];
  leido: boolean;               // Si fue leído
  leidoEn: Date;               // Fecha de lectura
  createdAt: Date;             // Fecha de creación
  updatedAt: Date;             // Fecha de actualización
}
```

#### Conversación (MongoDB)
```typescript
{
  viajeId: string;                    // ID del viaje (NO ÚNICO - múltiples conversaciones por viaje)
  empresaId: string;                  // ID de la empresa
  empresaNombre: string;              // Nombre de la empresa
  conductorId: string;                // ID del conductor (REQUERIDO)
  conductorNombre: string;            // Nombre del conductor
  mensajesNoLeidosEmpresa: number;   // Contador de no leídos
  mensajesNoLeidosConductor: number; // Contador de no leídos
  ultimoMensaje: string;             // Último mensaje enviado
  ultimoMensajeFecha: Date;          // Fecha del último mensaje
  activa: boolean;                   // Si está activa
  bloqueada: boolean;                // Si está bloqueada (cuando se asigna otro conductor)
  motivoBloqueo: string;             // Razón del bloqueo
  createdAt: Date;
  updatedAt: Date;
}

// IMPORTANTE: Índice único compuesto en { viajeId, conductorId }
// Esto permite que varios conductores pregunten sobre el mismo viaje
```

---

## 4. Endpoints del Chat

Todos los endpoints requieren autenticación JWT (`Authorization: Bearer <token>`).

### 4.1 Enviar Mensaje de Texto

**POST** `/api/chat/mensaje`

```json
{
  "viajeId": "uuid-viaje",
  "destinatarioId": "uuid-destinatario",
  "contenido": "Hola, ¿a qué hora llegas?",
  "tipo": "texto"
}
```

**Respuesta:**
```json
{
  "_id": "mongodb-id",
  "viajeId": "uuid-viaje",
  "remitenteId": "uuid-remitente",
  "remitenteNombre": "Juan Conductor",
  "remitenteTipo": "conductor",
  "destinatarioId": "uuid-empresa",
  "destinatarioNombre": "MoveX SAS",
  "destinatarioTipo": "empresa",
  "tipo": "texto",
  "contenido": "Hola, ¿a qué hora llegas?",
  "archivos": [],
  "leido": false,
  "createdAt": "2025-10-22T10:30:00.000Z",
  "updatedAt": "2025-10-22T10:30:00.000Z"
}
```

---

### 4.2 Enviar Mensaje con Imágenes

**POST** `/api/chat/mensaje/con-imagenes`

**Content-Type:** `multipart/form-data`

**Campos:**
- `viajeId` (string): ID del viaje
- `destinatarioId` (string): ID del destinatario
- `contenido` (string): Texto del mensaje
- `imagenes` (files): Hasta 5 imágenes (jpg, png, gif, webp)

**Ejemplo con fetch:**
```typescript
const formData = new FormData();
formData.append('viajeId', viajeId);
formData.append('destinatarioId', empresaId);
formData.append('contenido', 'Mira la carga que voy a llevar');
formData.append('imagenes', imageFile1);
formData.append('imagenes', imageFile2);

const response = await fetch('/api/chat/mensaje/con-imagenes', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${token}`
  },
  body: formData
});
```

**Respuesta:**
```json
{
  "_id": "mongodb-id",
  "viajeId": "uuid-viaje",
  "remitenteId": "uuid-conductor",
  "remitenteNombre": "Carlos Pérez",
  "remitenteTipo": "conductor",
  "destinatarioId": "uuid-empresa",
  "destinatarioNombre": "MoveX SAS",
  "destinatarioTipo": "empresa",
  "tipo": "imagen",
  "contenido": "Mira la carga que voy a llevar",
  "archivos": [
    {
      "url": "/uploads/chat/chat-1729593000000-123456789.jpg",
      "tipo": "image/jpeg",
      "nombre": "carga-foto.jpg",
      "tamano": 245678
    },
    {
      "url": "/uploads/chat/chat-1729593000001-987654321.jpg",
      "tipo": "image/jpeg",
      "nombre": "carga-detalle.jpg",
      "tamano": 198234
    }
  ],
  "leido": false,
  "createdAt": "2025-10-22T10:35:00.000Z",
  "updatedAt": "2025-10-22T10:35:00.000Z"
}
```

---

### 4.3 Obtener Mensajes de un Viaje

**GET** `/api/chat/viaje/:viajeId/mensajes?limit=50&skip=0`

**Parámetros de consulta:**
- `limit` (opcional): Número de mensajes a obtener (default: 50)
- `skip` (opcional): Número de mensajes a saltar para paginación (default: 0)

**Respuesta:**
```json
[
  {
    "_id": "msg-2",
    "viajeId": "uuid-viaje",
    "remitenteId": "uuid-empresa",
    "remitenteNombre": "MoveX SAS",
    "remitenteTipo": "empresa",
    "destinatarioId": "uuid-conductor",
    "destinatarioNombre": "Carlos Pérez",
    "destinatarioTipo": "conductor",
    "tipo": "texto",
    "contenido": "Perfecto, te esperamos",
    "archivos": [],
    "leido": true,
    "leidoEn": "2025-10-22T10:32:00.000Z",
    "createdAt": "2025-10-22T10:31:00.000Z"
  },
  {
    "_id": "msg-1",
    "viajeId": "uuid-viaje",
    "remitenteId": "uuid-conductor",
    "remitenteNombre": "Carlos Pérez",
    "remitenteTipo": "conductor",
    "tipo": "texto",
    "contenido": "Hola, llegaré en 30 minutos",
    "archivos": [],
    "leido": true,
    "leidoEn": "2025-10-22T10:30:30.000Z",
    "createdAt": "2025-10-22T10:30:00.000Z"
  }
]
```

---

### 4.4 Marcar Mensajes como Leídos

**PATCH** `/api/chat/mensajes/marcar-leido`

```json
{
  "mensajeIds": [
    "mongodb-id-1",
    "mongodb-id-2",
    "mongodb-id-3"
  ]
}
```

**Respuesta:**
```json
{
  "message": "Mensajes marcados como leídos"
}
```

---

### 4.5 Obtener Mis Conversaciones

**GET** `/api/chat/mis-conversaciones`

Devuelve todas las conversaciones activas del usuario autenticado.

**Respuesta:**
```json
[
  {
    "_id": "conv-id-1",
    "viajeId": "uuid-viaje-1",
    "empresaId": "uuid-empresa",
    "empresaNombre": "MoveX SAS",
    "conductorId": "uuid-conductor",
    "conductorNombre": "Carlos Pérez",
    "mensajesNoLeidosEmpresa": 2,
    "mensajesNoLeidosConductor": 0,
    "ultimoMensaje": "Perfecto, nos vemos mañana",
    "ultimoMensajeFecha": "2025-10-22T15:30:00.000Z",
    "activa": true,
    "createdAt": "2025-10-22T10:00:00.000Z"
  },
  {
    "_id": "conv-id-2",
    "viajeId": "uuid-viaje-2",
    "empresaId": "uuid-empresa-2",
    "empresaNombre": "Transportes ABC",
    "conductorId": "uuid-conductor",
    "conductorNombre": "Carlos Pérez",
    "mensajesNoLeidosEmpresa": 0,
    "mensajesNoLeidosConductor": 1,
    "ultimoMensaje": "¿Ya llegaste al punto de carga?",
    "ultimoMensajeFecha": "2025-10-22T14:00:00.000Z",
    "activa": true,
    "createdAt": "2025-10-22T09:00:00.000Z"
  }
]
```

---

### 4.6 Obtener una Conversación Específica

**GET** `/api/chat/conversacion/:viajeId`

**Respuesta:**
```json
{
  "_id": "conv-id",
  "viajeId": "uuid-viaje",
  "empresaId": "uuid-empresa",
  "empresaNombre": "MoveX SAS",
  "conductorId": "uuid-conductor",
  "conductorNombre": "Carlos Pérez",
  "mensajesNoLeidosEmpresa": 0,
  "mensajesNoLeidosConductor": 0,
  "ultimoMensaje": "Listo, viaje completado",
  "ultimoMensajeFecha": "2025-10-22T16:00:00.000Z",
  "activa": true,
  "createdAt": "2025-10-22T10:00:00.000Z"
}
```

---

### 4.7 Iniciar una Conversación

**POST** `/api/chat/conversacion/iniciar`

```json
{
  "viajeId": "uuid-viaje",
  "empresaId": "uuid-empresa",
  "empresaNombre": "MoveX SAS",
  "conductorId": "uuid-conductor",
  "conductorNombre": "Carlos Pérez"
}
```

**Nota:** El `conductorId` y `conductorNombre` son opcionales si aún no se ha asignado conductor.

**Respuesta:**
```json
{
  "_id": "nueva-conv-id",
  "viajeId": "uuid-viaje",
  "empresaId": "uuid-empresa",
  "empresaNombre": "MoveX SAS",
  "conductorId": "uuid-conductor",
  "conductorNombre": "Carlos Pérez",
  "mensajesNoLeidosEmpresa": 0,
  "mensajesNoLeidosConductor": 0,
  "activa": true,
  "createdAt": "2025-10-22T10:00:00.000Z"
}
```

---

### 4.8 Cerrar una Conversación

**PATCH** `/api/chat/conversacion/:viajeId/cerrar`

**Respuesta:**
```json
{
  "message": "Conversación cerrada"
}
```

---

### 4.9 Obtener Estadísticas de Chat de un Viaje

**GET** `/api/chat/viaje/:viajeId/estadisticas`

**Respuesta:**
```json
{
  "totalMensajes": 45,
  "mensajesConImagenes": 8,
  "mensajesTexto": 37
}
```

---

### 4.10 Bloquear Conversaciones No Asignadas

**POST** `/api/chat/viaje/:viajeId/bloquear-conversaciones`

Este endpoint se usa cuando se asigna un conductor a un viaje. Bloquea todas las conversaciones de otros conductores que estaban preguntando sobre el viaje.

```json
{
  "conductorAsignadoId": "uuid-conductor-asignado"
}
```

**Respuesta:**
```json
{
  "message": "Conversaciones de conductores no asignados bloqueadas exitosamente"
}
```

**Ejemplo de uso:**
```typescript
// Cuando se asigna un conductor al viaje
const asignarConductor = async (viajeId: string, conductorId: string) => {
  // 1. Actualizar el viaje con el conductor asignado
  await fetch(`${API_URL}/api/viajes/${viajeId}/asignar`, {
    method: 'PATCH',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({ conductorId })
  });

  // 2. Bloquear las conversaciones de otros conductores
  await fetch(`${API_URL}/api/chat/viaje/${viajeId}/bloquear-conversaciones`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({ conductorAsignadoId: conductorId })
  });
};
```

---

### 4.11 Obtener Todas las Conversaciones de un Viaje

**GET** `/api/chat/viaje/:viajeId/conversaciones`

Útil para que la empresa vea todas las conversaciones de un viaje (con diferentes conductores que preguntaron).

**Respuesta:**
```json
[
  {
    "_id": "conv-id-1",
    "viajeId": "uuid-viaje",
    "empresaId": "uuid-empresa",
    "empresaNombre": "MoveX SAS",
    "conductorId": "uuid-conductor-1",
    "conductorNombre": "Carlos Pérez",
    "mensajesNoLeidosEmpresa": 0,
    "mensajesNoLeidosConductor": 0,
    "ultimoMensaje": "Gracias por la información",
    "ultimoMensajeFecha": "2025-10-22T15:30:00.000Z",
    "activa": true,
    "bloqueada": false,
    "createdAt": "2025-10-22T10:00:00.000Z"
  },
  {
    "_id": "conv-id-2",
    "viajeId": "uuid-viaje",
    "empresaId": "uuid-empresa",
    "empresaNombre": "MoveX SAS",
    "conductorId": "uuid-conductor-2",
    "conductorNombre": "Juan Rodríguez",
    "mensajesNoLeidosEmpresa": 0,
    "mensajesNoLeidosConductor": 0,
    "ultimoMensaje": "Estoy interesado en el viaje",
    "ultimoMensajeFecha": "2025-10-22T14:00:00.000Z",
    "activa": false,
    "bloqueada": true,
    "motivoBloqueo": "El viaje fue asignado a otro conductor. Ya no puedes enviar mensajes en esta conversación.",
    "createdAt": "2025-10-22T09:00:00.000Z"
  }
]
```

---

## 5. Flujo de Múltiples Conductores (NUEVO)

### 5.1 Arquitectura de Conversaciones

**Cambio Principal:** El sistema ahora permite que múltiples conductores pregunten sobre el mismo viaje, cada uno con su propio chat independiente.

#### Antes (❌ Problema):
```
Viaje ID: viaje-123
  └── Conversación (única)
      ├── Empresa: empresa-1
      └── Conductor: conductor-A  ← Solo un conductor
```

Si Conductor B intentaba chatear, veía los mensajes de Conductor A.

#### Ahora (✅ Solución):
```
Viaje ID: viaje-123
  ├── Conversación 1
  │   ├── Empresa: empresa-1
  │   └── Conductor: conductor-A  ← Chat independiente
  │
  ├── Conversación 2
  │   ├── Empresa: empresa-1
  │   └── Conductor: conductor-B  ← Chat independiente
  │
  └── Conversación 3
      ├── Empresa: empresa-1
      └── Conductor: conductor-C  ← Chat independiente
```

Cada conductor tiene su propio chat con la empresa sobre el mismo viaje.

### 5.2 Flujo de Asignación

1. **Fase 1: Múltiples Conductores Preguntan**
   - Varios conductores ven el viaje disponible
   - Cada uno puede iniciar una conversación con la empresa
   - Todas las conversaciones están `activa: true`, `bloqueada: false`

2. **Fase 2: Empresa Asigna un Conductor**
   - La empresa revisa las conversaciones y elige un conductor
   - Se asigna el conductor al viaje
   - **IMPORTANTE:** Se llama al endpoint `/api/chat/viaje/:viajeId/bloquear-conversaciones`

3. **Fase 3: Conversaciones Bloqueadas**
   - La conversación del conductor asignado permanece activa
   - Las conversaciones de otros conductores se bloquean:
     - `bloqueada: true`
     - `activa: false`
     - `motivoBloqueo: "El viaje fue asignado a otro conductor..."`

4. **Fase 4: Conductores No Asignados Intentan Chatear**
   - Si intentan enviar un mensaje, reciben un error:
     ```json
     {
       "statusCode": 400,
       "message": "Esta conversación ha sido bloqueada porque el viaje fue asignado a otro conductor"
     }
     ```

### 5.3 Ejemplo Completo

```typescript
// ESCENARIO: Viaje disponible con 3 conductores interesados

// Conductor A inicia conversación
await fetch('/api/chat/conversacion/iniciar', {
  method: 'POST',
  body: JSON.stringify({
    viajeId: 'viaje-123',
    empresaId: 'empresa-1',
    empresaNombre: 'MoveX SAS',
    conductorId: 'conductor-A',
    conductorNombre: 'Carlos Pérez'
  })
});

// Conductor B inicia conversación (independiente)
await fetch('/api/chat/conversacion/iniciar', {
  method: 'POST',
  body: JSON.stringify({
    viajeId: 'viaje-123',  // ← Mismo viaje
    empresaId: 'empresa-1',
    empresaNombre: 'MoveX SAS',
    conductorId: 'conductor-B',  // ← Diferente conductor
    conductorNombre: 'Juan Rodríguez'
  })
});

// Conductor C inicia conversación (independiente)
await fetch('/api/chat/conversacion/iniciar', {
  method: 'POST',
  body: JSON.stringify({
    viajeId: 'viaje-123',  // ← Mismo viaje
    empresaId: 'empresa-1',
    empresaNombre: 'MoveX SAS',
    conductorId: 'conductor-C',  // ← Diferente conductor
    conductorNombre: 'Pedro Gómez'
  })
});

// Empresa ve todas las conversaciones
const conversaciones = await fetch('/api/chat/viaje/viaje-123/conversaciones');
// Respuesta: [conversacion-A, conversacion-B, conversacion-C]

// Empresa asigna el viaje a Conductor A
await fetch('/api/viajes/viaje-123/asignar', {
  method: 'PATCH',
  body: JSON.stringify({ conductorId: 'conductor-A' })
});

// Bloquear conversaciones de conductores no asignados
await fetch('/api/chat/viaje/viaje-123/bloquear-conversaciones', {
  method: 'POST',
  body: JSON.stringify({ conductorAsignadoId: 'conductor-A' })
});

// Ahora:
// - Conversación A: activa=true, bloqueada=false ✅
// - Conversación B: activa=false, bloqueada=true ❌
// - Conversación C: activa=false, bloqueada=true ❌

// Conductor A puede seguir chateando ✅
// Conductores B y C reciben error al intentar enviar mensajes ❌
```

---

## 6. Flujo de Implementación en la App

### 5.1 Vista de Detalles del Viaje (trip_details)

```typescript
// 1. Obtener información de la empresa
const getEmpresaInfo = async (empresaId: string) => {
  const response = await fetch(
    `${API_URL}/api/users/empresa/${empresaId}/info-resumida`,
    {
      headers: {
        'Authorization': `Bearer ${token}`
      }
    }
  );
  return response.json();
};

// 2. Mostrar vista de contacto
const mostrarContactoEmpresa = async () => {
  const empresaInfo = await getEmpresaInfo(viaje.empresaId);

  // Renderizar vista con:
  // - Logo de empresa
  // - Nombre y razón social
  // - Calificación
  // - Información de contacto (teléfono, email, dirección)
  // - Botón para abrir chat
};
```

### 5.2 Vista de Chat

```typescript
// 1. Iniciar conversación al entrar al viaje
const iniciarChat = async (viaje) => {
  await fetch(`${API_URL}/api/chat/conversacion/iniciar`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      viajeId: viaje.id,
      empresaId: viaje.empresaId,
      empresaNombre: viaje.empresaNombre,
      conductorId: user.id,
      conductorNombre: user.nombre
    })
  });
};

// 2. Cargar mensajes
const cargarMensajes = async (viajeId: string) => {
  const response = await fetch(
    `${API_URL}/api/chat/viaje/${viajeId}/mensajes?limit=50`,
    {
      headers: {
        'Authorization': `Bearer ${token}`
      }
    }
  );
  const mensajes = await response.json();
  return mensajes.reverse(); // Orden cronológico
};

// 3. Enviar mensaje de texto
const enviarMensajeTexto = async (contenido: string) => {
  const response = await fetch(`${API_URL}/api/chat/mensaje`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      viajeId: viaje.id,
      destinatarioId: viaje.empresaId,
      contenido: contenido,
      tipo: 'texto'
    })
  });
  return response.json();
};

// 4. Enviar mensaje con imagen
const enviarMensajeConImagen = async (contenido: string, imagenes: File[]) => {
  const formData = new FormData();
  formData.append('viajeId', viaje.id);
  formData.append('destinatarioId', viaje.empresaId);
  formData.append('contenido', contenido);

  imagenes.forEach(imagen => {
    formData.append('imagenes', imagen);
  });

  const response = await fetch(`${API_URL}/api/chat/mensaje/con-imagenes`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`
    },
    body: formData
  });
  return response.json();
};

// 5. Marcar como leídos al abrir el chat
const marcarComoLeidos = async (mensajes: Mensaje[]) => {
  const mensajesNoLeidos = mensajes
    .filter(m => !m.leido && m.destinatarioId === user.id)
    .map(m => m._id);

  if (mensajesNoLeidos.length > 0) {
    await fetch(`${API_URL}/api/chat/mensajes/marcar-leido`, {
      method: 'PATCH',
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        mensajeIds: mensajesNoLeidos
      })
    });
  }
};
```

### 5.3 Componente de Lista de Conversaciones

```typescript
const obtenerConversaciones = async () => {
  const response = await fetch(`${API_URL}/api/chat/mis-conversaciones`, {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  return response.json();
};

// Renderizar lista con:
// - Avatar de empresa/conductor
// - Último mensaje
// - Fecha
// - Badge con número de mensajes no leídos
```

---

## 6. Estructura Visual Recomendada

### Vista de Contacto de Empresa

```
┌─────────────────────────────────────┐
│         [Logo Empresa]              │
│                                     │
│   MoveX - Transportes SAS           │
│   ★★★★☆ 4.5 (150 viajes)          │
│                                     │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━    │
│                                     │
│  📞 Teléfono                        │
│     +57 300 123 4567                │
│                                     │
│  ✉️ Email                           │
│     contacto@movex.com              │
│                                     │
│  📍 Dirección                       │
│     Calle 123 #45-67, Bogotá        │
│                                     │
│  👤 Representante Legal             │
│     Juan Pérez - CC 12345678        │
│                                     │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━    │
│                                     │
│  ┌───────────────────────────────┐ │
│  │   💬 Abrir Chat               │ │
│  └───────────────────────────────┘ │
└─────────────────────────────────────┘
```

### Vista de Chat

```
┌─────────────────────────────────────┐
│  ← MoveX SAS                    ⋮   │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────┐            │
│  │ Hola, ¿a qué hora   │ 10:30     │
│  │ llegas?              │            │
│  └─────────────────────┘            │
│                                     │
│            ┌─────────────────────┐  │
│      10:31 │ Llegaré en 30 mins  │  │
│            └─────────────────────┘  │
│                                     │
│            ┌─────────────────────┐  │
│      10:32 │ [📷 Imagen]         │  │
│            │ Mira la carga       │  │
│            └─────────────────────┘  │
│                                     │
├─────────────────────────────────────┤
│ [📷] [  Escribe un mensaje...    ] │
└─────────────────────────────────────┘
```

---

## 7. Comandos Útiles

### Iniciar servicios
```bash
# Iniciar MongoDB
cd docker
docker-compose up -d mongodb

# Verificar que MongoDB está corriendo
docker ps

# Ver logs de MongoDB
docker logs move_x_mongodb
```

### Instalar dependencias
```bash
cd movex-backend/move_x
npm install
```

### Ejecutar backend
```bash
npm run start:dev
```

### Conectar a MongoDB (opcional, para debugging)
```bash
# Usando mongosh
docker exec -it move_x_mongodb mongosh -u move_x_admin -p tu_password_mongo

# Comandos útiles en mongosh
use move_x_chat
db.mensajes.find().limit(10)
db.conversacions.find()
```

---

## 8. Seguridad

- Todos los endpoints requieren autenticación JWT
- Solo se pueden enviar mensajes en viajes donde el usuario es parte (conductor o empresa)
- Las imágenes tienen un límite de 10MB por archivo
- Máximo 5 imágenes por mensaje
- Solo se permiten formatos de imagen: jpg, jpeg, png, gif, webp

---

## 9. Notas Adicionales

1. **Inicialización automática**: Las conversaciones se pueden crear automáticamente al confirmar un viaje
2. **Persistencia**: Los mensajes se almacenan en MongoDB y persisten indefinidamente
3. **Paginación**: Los mensajes soportan paginación para optimizar el rendimiento
4. **Timestamps**: Todos los mensajes y conversaciones tienen marcas de tiempo automáticas
5. **Índices**: MongoDB tiene índices optimizados para consultas rápidas por viajeId

---

## 10. Próximos Pasos Sugeridos

- [ ] Implementar notificaciones push cuando llega un mensaje nuevo
- [ ] Agregar soporte para WebSockets para mensajes en tiempo real
- [ ] Implementar borrado de mensajes
- [ ] Agregar soporte para archivos PDF (guías de transporte)
- [ ] Implementar búsqueda en mensajes
- [ ] Agregar reacciones a mensajes
- [ ] Implementar mensajes de audio

---

**Fecha de creación:** 22 de Octubre de 2025
**Versión del API:** 1.0.0
