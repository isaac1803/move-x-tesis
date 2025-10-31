# Flujo de Estados de Cargas

## Estados Disponibles

```
PUBLICADA → EN_PROCESO → ASIGNADA → EN_TRANSITO → ENTREGADA
                ↓           ↓            ↓
              CANCELADA   CANCELADA   CANCELADA
```

## Descripción de Estados

1. **PUBLICADA**: Estado inicial cuando una empresa crea una carga. La carga está visible para todos los conductores.

2. **EN_PROCESO**: Un conductor ha solicitado/aceptado la carga. La empresa aún no ha confirmado la asignación oficial.

3. **ASIGNADA**: La empresa ha asignada oficialmente al conductor. El conductor puede iniciar el viaje.

4. **EN_TRANSITO**: El conductor ha iniciado el viaje con la carga.

5. **ENTREGADA**: El conductor ha completado la entrega.

6. **CANCELADA**: La carga fue cancelada por la empresa (puede ocurrir en cualquier momento antes de ENTREGADA).

## Transiciones de Estado por Rol

### Empresa (role: 'empresa')

| Acción | Estado Actual | Estado Nuevo | Endpoint |
|--------|---------------|--------------|----------|
| Crear carga | - | PUBLICADA | `POST /cargas` |
| Asignar conductor | PUBLICADA o EN_PROCESO | ASIGNADA | `PATCH /cargas/:id/asignar/:conductorId` |
| Cancelar carga | PUBLICADA, EN_PROCESO, ASIGNADA, EN_TRANSITO | CANCELADA | `PATCH /cargas/:id/estado` |
| Actualizar carga | PUBLICADA | PUBLICADA | `PUT /cargas/:id` |
| Eliminar carga | PUBLICADA, CANCELADA | (eliminada) | `DELETE /cargas/:id` |

### Conductor (role: 'conductor')

| Acción | Estado Actual | Estado Nuevo | Endpoint |
|--------|---------------|--------------|----------|
| Solicitar carga | PUBLICADA | EN_PROCESO | `PATCH /cargas/:id/solicitar` |
| Iniciar viaje | ASIGNADA | EN_TRANSITO | `PATCH /cargas/:id/estado` |
| Marcar entregada | EN_TRANSITO | ENTREGADA | `PATCH /cargas/:id/estado` |

## Ejemplos de Uso

### 1. Conductor solicita una carga

```http
PATCH /cargas/123e4567-e89b-12d3-a456-426614174000/solicitar
Authorization: Bearer {token_conductor}
```

Resultado: La carga pasa de `PUBLICADA` a `EN_PROCESO` y el conductor queda asignado temporalmente.

### 2. Empresa confirma al conductor

```http
PATCH /cargas/123e4567-e89b-12d3-a456-426614174000/asignar/987f6543-e21b-12d3-a456-426614174000
Authorization: Bearer {token_empresa}
```

Resultado: La carga pasa de `EN_PROCESO` a `ASIGNADA`.

### 3. Conductor inicia el viaje

```http
PATCH /cargas/123e4567-e89b-12d3-a456-426614174000/estado
Authorization: Bearer {token_conductor}
Content-Type: application/json

{
  "estado": "en_transito"
}
```

Resultado: La carga pasa de `ASIGNADA` a `EN_TRANSITO`.

### 4. Conductor marca como entregada

```http
PATCH /cargas/123e4567-e89b-12d3-a456-426614174000/estado
Authorization: Bearer {token_conductor}
Content-Type: application/json

{
  "estado": "entregada"
}
```

Resultado: La carga pasa de `EN_TRANSITO` a `ENTREGADA`.

## Reglas de Negocio

### Empresas
- ✅ Solo pueden crear cargas
- ✅ Solo pueden ver sus propias cargas
- ✅ Solo pueden actualizar cargas en estado PUBLICADA
- ✅ Solo pueden eliminar cargas en estado PUBLICADA o CANCELADA
- ✅ Pueden asignar conductores a cargas en estado PUBLICADA o EN_PROCESO
- ✅ Pueden cancelar cargas en cualquier momento (excepto ENTREGADA)

### Conductores
- ✅ Solo pueden ver cargas asignadas a ellos (EN_PROCESO, ASIGNADA, EN_TRANSITO, ENTREGADA)
- ✅ Pueden solicitar cargas en estado PUBLICADA
- ✅ Pueden iniciar viaje solo si la carga está ASIGNADA
- ✅ Pueden marcar como entregada solo si está EN_TRANSITO
- ❌ No pueden cancelar cargas

## Estadísticas

El endpoint `GET /cargas/estadisticas` retorna:

```json
{
  "total": 10,
  "publicadas": 3,
  "enProceso": 2,
  "asignadas": 1,
  "enTransito": 2,
  "entregadas": 1,
  "canceladas": 1
}
```

Las estadísticas se calculan según el rol del usuario autenticado:
- **Empresas**: Ven estadísticas de todas sus cargas publicadas
- **Conductores**: Ven estadísticas solo de cargas asignadas a ellos
