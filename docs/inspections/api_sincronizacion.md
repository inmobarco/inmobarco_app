Escrito para: quien conecta la sincronización de la app móvil (etapa 4). Se basa en el código actual de `main.py`, con el checklist de la etapa 2.5.

> Guardado el 2026-12-11 como referencia para la etapa 4 (sincronización).
> El esquema de Drift v4 tiene los campos del `PUT` y el estado del envío;
> `InspectionPayload` arma el cuerpo e `InspectionApiService` llama los
> endpoints. Ver "Notas para la app" al final.

# API de inventarios para la app móvil

## 1. Generalidades

**Autenticación.** Todos los endpoints llevan `Authorization: Bearer {access_token}`, el token que devuelve `/login`. Cualquier usuario activo puede usarlos. El dueño del inventario es siempre el usuario del token, y la app nunca envía `advisor_id`.

Cuando la API responde **401**, `detail` trae un código fijo:

| `detail` | Qué hacer |
|---|---|
| `token_expired` | Llamar `POST /auth/refresh` con `{"refresh_token", "device_label"}`, guardar el `access_token` y el `refresh_token` nuevos, y reintentar |
| `token_invalid`, `user_inactive` o `refresh_invalid` | Mandar al login |

**Formato de los errores.** Siempre viene en `detail`, con tres formas posibles. La app debe revisar el tipo de dato de `detail`:
- **Texto:** `{"detail": "Inventario no encontrado"}`
- **Objeto:** `{"detail": {"message": "...", ...}}`, para los errores con lista (fotos pendientes, checklist, inventario incompleto).
- **Lista (422):** el formato de FastAPI, `{"detail": [{"loc": [...], "msg": "...", "type": "..."}]}`.

**Códigos de respuesta:**

| Código | Significado |
|---|---|
| 200 | Correcto |
| 400 | Regla de negocio no cumplida |
| 401 | Token: ver la tabla de arriba |
| 404 | El inventario no existe o es de otro asesor |
| 409 | El estado no lo permite: inventario entregado, dado de baja o con fotos pendientes |
| 413 | El cuerpo del `PUT` pasa de 512 KB |
| 422 | El cuerpo tiene mal la forma (tipos, rangos, formatos) |
| 502 | R2 falló al verificar; reintentar |
| 503 | R2 no está configurado en el servidor |

**Fechas.** Van en ISO 8601 y siempre con zona horaria. `DateTime.toUtc().toIso8601String()` de Dart sirve (`2026-12-10T14:05:31.000Z`). Una fecha sin zona responde 422.

## 2. Flujo de sincronización

```
1. PUT  /inspections/{id}                     → pending_media_ids
2. Mientras haya pendientes, en lotes de 20:
     a. POST /inspections/{id}/media/upload-urls   → URLs firmadas
     b. PUT  {url} directo a R2, con el archivo     (uno por foto)
     c. POST /inspections/{id}/media/confirm        → confirmed / missing / size_mismatch
3. POST /inspections/{id}/submit               → submitted
4. Marcar el inventario como sincronizado en Drift
```

Reglas para la app:
- Solo sincroniza inventarios con `status = completed` en Drift.
- La lista de pendientes del servidor manda. Si la app se reinicia a mitad de camino, repite el paso 1: es idempotente y devuelve lo que falta.
- Todos los pasos se pueden repetir sin duplicar datos. Si se pierde una respuesta, se repite la misma llamada.

---

## 3. `PUT /inspections/{report_id}`: enviar el inventario

Envía el inventario completo, sin archivos. Crea el inventario la primera vez y lo reemplaza entero en las siguientes. `report_id` es el `id` del inventario en Drift.

### Cuerpo (JSON, 512 KB como máximo)

**Inventario**

| Campo | Tipo | Obligatorio | Reglas |
|---|---|---|---|
| `report_type` | texto | no (por defecto `move_in`) | `move_in`, `move_out` o `periodic` |
| `property_id_wasi` | texto o null | no | 50 caracteres o menos |
| `property_reference` | texto o null | no | 50 o menos |
| `property_label` | texto | **sí** | 1 a 300, sin quedar vacío al quitar espacios |
| `unit_label` | texto o null | no | 100 o menos |
| `contract_number` | texto o null | no | 50 o menos; se guarda en mayúsculas |
| `general_notes` | texto | no (`""`) | 4000 o menos |
| `device_created_at` | fecha con zona | **sí** | |
| `device_completed_at` | fecha con zona | **sí** | Mayor o igual que `device_created_at` |
| `areas` | lista | **sí** | De 1 a 50 secciones |
| `media` | lista | **sí** | De 1 a 100 fotos |
| `checklist_version` | entero | no (0) | 0 = sin checklist (etapas 1 y 2) |
| `keys_count`, `remotes_count`, `cards_count` | entero o null | no | De 0 a 99 |
| `access_notes` | texto | no (`""`) | 2000 o menos |
| `has_water`, `has_energy`, `has_gas` | booleano | no (false) | El inmueble cuenta con el servicio |

Los textos opcionales que llegan vacíos o solo con espacios se guardan como `null`.

**Sección (`areas[]`)**

| Campo | Tipo | Obligatorio | Reglas |
|---|---|---|---|
| `id` | UUID | **sí** | |
| `area_type` | texto | **sí** | Slug activo: `general`, `cocina`, `bano`, `sala`, `habitacion`, `util`, `parqueadero`, `balcon`, `lavadero`, `estudio` |
| `instance_number` | entero | no (1) | 1 o más; `area_type` más `instance_number` no se repite |
| `display_name` | texto | **sí** | 1 a 100 |
| `position` | entero | **sí** | 0 o más; no se repite en el inventario |
| `is_required` | booleano | no (false) | |
| `notes` | texto | no (`""`) | 2000 o menos |
| `items` | lista | no (`[]`) | Hasta 100 elementos |

**Elemento del checklist (`areas[].items[]`)**

| Campo | Tipo | Obligatorio | Reglas |
|---|---|---|---|
| `id` | UUID | **sí** | |
| `item_slug` | texto | **sí** | Cumple `^[a-z][a-z0-9_]*$`, 60 o menos; no se repite en la sección |
| `position` | entero | **sí** | 0 o más |
| `condition` | texto | **sí** | `good`, `fair`, `poor` o `na` |
| `notes` | texto | no (`""`) | 2000 o menos; **en `fair` o `poor`, 5 caracteres o más** sin contar espacios a los lados |

**Foto (`media[]`)**

| Campo | Tipo | Obligatorio | Reglas |
|---|---|---|---|
| `id` | UUID | **sí** | El nombre del archivo en Drift |
| `area_id` | UUID | **sí** | El `id` de una sección que venga en `areas` |
| `kind` | texto | no (`photo`) | Solo `photo` |
| `mime` | texto | no (`image/jpeg`) | Solo `image/jpeg` |
| `width`, `height` | entero | **sí** | De 1 a 2048 |
| `size_bytes` | entero | **sí** | De 1 a 10 485 760. **Debe ser el peso exacto del archivo que se va a subir** |
| `sha256` | texto | **sí** | 64 caracteres hexadecimales, del mismo archivo |
| `position` | entero | **sí** | 1 o más; no se repite en la sección |
| `label` | texto | **sí** | Cumple `^[a-z][a-z0-9]*_[0-9]+$` y no se repite en el inventario. En Drift es nullable, pero al finalizar ya está guardada |
| `caption` | texto | no (`""`) | 1000 o menos |
| `captured_at` | fecha con zona | **sí** | |
| `tz_offset_minutes` | entero | **sí** | De −840 a 840 |
| `latitude`, `longitude`, `accuracy_m` | número o null | no | Rangos válidos; precisión 0 o más |
| `item_id` | UUID o null | no | Un elemento de **la misma sección** de la foto |
| `shot_slot` | texto o null | no | `pano_door` o `pano_opposite`; no se repite en la sección |

Además, ningún `id` se repite entre secciones, elementos y fotos, y cada foto se liga **como máximo a uno** de `item_id` o `shot_slot`.

### Ejemplo

```json
{
  "report_type": "move_in",
  "property_id_wasi": "9412337",
  "property_reference": "INM-1203",
  "property_label": "Apartamento en Envigado · Cra 43A #38 Sur-25",
  "unit_label": "Apto 1203 Torre 2",
  "contract_number": null,
  "general_notes": "Entrega con llaves completas",
  "device_created_at": "2026-12-10T14:02:11.000Z",
  "device_completed_at": "2026-12-10T15:20:45.000Z",
  "checklist_version": 1,
  "keys_count": 3, "remotes_count": 1, "cards_count": 0,
  "access_notes": "2 llaves de puerta, 1 de buzón",
  "has_water": true, "has_energy": true, "has_gas": false,
  "areas": [
    {"id": "a1…", "area_type": "general", "instance_number": 1, "display_name": "General",
     "position": 0, "is_required": true, "notes": "",
     "items": [{"id": "i1…", "item_slug": "puerta", "position": 1, "condition": "good", "notes": ""}]},
    {"id": "a2…", "area_type": "cocina", "instance_number": 1, "display_name": "Cocina",
     "position": 1, "is_required": true, "notes": "",
     "items": [{"id": "i2…", "item_slug": "meson", "position": 2, "condition": "poor",
                "notes": "Mesón rayado cerca al lavaplatos"}]}
  ],
  "media": [
    {"id": "f1…", "area_id": "a1…", "kind": "photo", "mime": "image/jpeg",
     "width": 2048, "height": 1536, "size_bytes": 512340, "sha256": "9f86d0…",
     "position": 1, "label": "foto_1", "caption": "", "captured_at": "2026-12-10T14:05:31.000Z",
     "tz_offset_minutes": -300, "latitude": 6.17, "longitude": -75.59, "accuracy_m": 8.5,
     "shot_slot": "pano_door"},
    {"id": "f2…", "area_id": "a2…", "…": "…", "label": "cocina_1", "item_id": "i2…"}
  ]
}
```

Sin los campos del checklist (`checklist_version`, conteos, `access_notes`, servicios, `items` y los vínculos de las fotos), funciona igual que en las etapas 1 y 2.

### Qué hace el servidor

- **Primera vez:** crea el inventario con `revision = 1`.
- **Siguientes:** lo reemplaza y suma 1 a `revision`. Las secciones, elementos y fotos que no vengan se borran.
- **Una foto conserva su estado** si no cambian ni su `sha256` ni su `size_bytes`; así no hay que volver a subirla. Si cambia cualquiera de los dos, vuelve a `pending`. Cambiar su vínculo (`item_id` o `shot_slot`) no la devuelve a `pending`.
- **Las fotos quitadas** se borran también de R2.

### Respuesta 200

```json
{"report_id": "…", "status": "receiving", "revision": 2,
 "total_media": 42, "confirmed_media": 30,
 "pending_media_ids": ["f1…", "…"]}
```
`pending_media_ids` va en el orden del inventario: son las fotos que faltan por subir.

### Errores

| Código | `detail` | Qué hacer |
|---|---|---|
| 400 | `"Tipos de sección inválidos o inactivos: …"` | Error de datos de la app; registrarlo |
| 400 | `"Identificadores ya usados en otro inventario: …"` | Error de datos de la app; registrarlo |
| 400 | `{"message": "El checklist tiene errores", "errors": ["Cocina: el elemento meson en estado poor necesita una nota…", …]}` | Mostrar los errores o corregirlos; la app debería validarlos antes de finalizar |
| 404 | `"Inventario no encontrado"` | El inventario es de otro usuario |
| 409 | `"El inventario ya fue entregado y no se puede modificar"` | Ya está entregado. Probablemente se perdió la respuesta del `submit`: llamar `submit`, que responde 200 con `submitted_at`, y marcarlo sincronizado |
| 409 | `"El inventario fue dado de baja"` | La oficina lo dio de baja o lo eliminó; dejar de sincronizarlo |
| 413 | `"El inventario supera 512 KB"` | No debería pasar con 100 fotos |
| 422 | lista de FastAPI | Error de forma; registrarlo |

---

## 4. `POST /inspections/{report_id}/media/upload-urls`: pedir URLs de subida

**Cuerpo:**
```json
{"media_ids": ["f1…", "f2…"]}
```
Lleva entre 1 y 20 ids, sin repetir.

### Respuesta 200

```json
{"expires_at": "2026-12-10T15:37:00Z",
 "uploads": [{"media_id": "f1…", "method": "PUT",
              "url": "https://….r2.cloudflarestorage.com/inmobarco-inspections/inspection/2026/…?X-Amz-…",
              "headers": {"Content-Type": "image/jpeg"}}],
 "already_confirmed": ["f2…"]}
```
- Solo trae URL para las fotos en `pending`. Las que ya están confirmadas vienen en `already_confirmed`, y la app puede marcarlas como subidas.
- Las URLs valen **15 minutos** (`expires_at`). Si vencen, se piden de nuevo.
- No registrar las URLs en logs: dan acceso a la foto mientras están vigentes.

### Errores

| Código | `detail` |
|---|---|
| 400 | `{"message": "Fotos que no son de este inventario", "media_ids": [...]}`: hacer de nuevo el `PUT` y pedir las URLs otra vez |
| 404 | `"Inventario no encontrado"` |
| 409 | `"El inventario ya fue entregado y no se puede modificar"` o `"El inventario fue dado de baja"` |
| 422 | Lista vacía, más de 20 ids o ids repetidos |
| 503 | R2 no está configurado en el servidor |

---

## 5. Subida directa a R2 (no es un endpoint de la API)

Por cada elemento de `uploads`:

```
PUT {url}
Content-Type: image/jpeg            ← exactamente el de "headers"
(cuerpo: los bytes del archivo JPEG)
```

- **El cuerpo son los bytes del archivo en binario, no `multipart/form-data`.** En `background_downloader`, use la subida binaria (`UploadTask.fromFile(..., post: 'binary', httpRequestMethod: 'PUT')` o su equivalente). Con multipart, R2 guarda otros bytes y la confirmación da `size_mismatch`.
- **No envíe el header `Authorization`.** La firma ya va en la URL.
- **Respuestas:**
  - **200:** la foto subió.
  - **403:** la URL venció o el `Content-Type` es distinto. Pida una URL nueva con `upload-urls`.
  - **Error de red:** reintente con la misma URL si no ha vencido.
- El archivo debe ser el mismo cuyo `size_bytes` y `sha256` se enviaron en el `PUT`.

---

## 6. `POST /inspections/{report_id}/media/confirm`: confirmar fotos subidas

**Cuerpo:** igual que el de `upload-urls`, entre 1 y 20 `media_ids`. Normalmente son los del lote que se acaba de subir.

### Respuesta 200

```json
{"confirmed": ["f1…", "f2…"], "missing": ["f3…"], "size_mismatch": ["f4…"], "pending_remaining": 12}
```

| Lista | Significado | Qué hacer en la app |
|---|---|---|
| `confirmed` | Está en R2 con el tamaño correcto. Incluye las que ya estaban confirmadas | Marcarla como subida |
| `missing` | No está en R2 | Volver a subirla en el siguiente lote |
| `size_mismatch` | Estaba con otro tamaño; el servidor ya la borró | Revisar que `size_bytes` corresponda al archivo y volver a subirla |

`pending_remaining` cuenta las fotos pendientes de **todo** el inventario. Cuando llega a 0, sigue el `submit`.

### Errores

| Código | `detail` |
|---|---|
| 400 | `{"message": "Fotos que no son de este inventario", "media_ids": [...]}` |
| 404, 409, 422, 503 | Igual que en `upload-urls` |
| 502 | `"No se pudo verificar las fotos en el almacenamiento; reintente"`: reintentar más tarde |

---

## 7. `POST /inspections/{report_id}/submit`: entregar

No lleva cuerpo. Desde ese momento el inventario no se puede cambiar.

### Respuesta 200

```json
{"report_id": "…", "status": "submitted", "submitted_at": "2026-12-10T15:41:02Z", "total_media": 42}
```
Si el inventario ya estaba entregado, responde 200 con los mismos datos, así que se puede reintentar sin riesgo.

### Errores

| Código | `detail` | Qué hacer |
|---|---|---|
| 409 | `{"message": "Faltan fotos por subir", "pending_media_ids": [...]}` | Volver al paso 2 con esas fotos |
| 400 | `{"message": "El inventario está incompleto", "areas": [...], "items": [...], "access": [...], "general_missing": false}` | Mostrarle al asesor lo que falta (ver abajo) |
| 404 | `"Inventario no encontrado"` | |
| 409 | `"El inventario fue dado de baja"` | La oficina lo dio de baja o lo eliminó; dejar de sincronizar |

Cada campo del 400 lista algo que falta:

| Campo | Qué falta | Cuándo se revisa |
|---|---|---|
| `areas` | Nombres de secciones obligatorias sin fotos, por ejemplo `["Sala"]` | Siempre |
| `items` | Elementos `fair` o `poor` sin una foto ligada: `[{"item_id", "area", "item_slug", "condition"}]` | Con `checklist_version >= 1` |
| `access` | Conteos sin diligenciar: `["keys_count", "remotes_count", "cards_count"]` | Con `checklist_version >= 1` |
| `general_missing` | `true` si no hay sección `general` | Con `checklist_version >= 1` |

Lo ideal es que la app valide todo esto antes de dejar finalizar el inventario, para que este 400 no ocurra en la práctica.

---

## 8. De Drift al JSON

| Drift | JSON |
|---|---|
| `InspectionReports.id` | `{report_id}` en la ruta |
| `reportType`, `propertyIdWasi`, `propertyReference`, `propertyLabel`, `unitLabel`, `generalNotes` | Mismo nombre en snake_case |
| `createdAt` / `completedAt` | `device_created_at` / `device_completed_at` |
| `hasWater`, `hasEnergy`, `hasGas` | `has_water`, `has_energy`, `has_gas` |
| `advisorId`, `status`, `updatedAt`, `syncedAt` | **No se envían** |
| `InspectionAreas.*` (menos `reportId`, `createdAt`, `updatedAt`) | `areas[]` en snake_case |
| `InspectionMedia.*` (menos `reportId`, `localPath`, `uploadStatus`, `remoteKey`, `uploadedAt`, `attempts`, `lastError`, `createdAt`, `updatedAt`) | `media[]` en snake_case |
| `sizeBytes` / `sha256` | `size_bytes` / `sha256`, calculados del archivo final ya comprimido |

Las columnas locales (`uploadStatus`, `attempts`, `lastError`, `syncedAt`) son para que la app lleve su propio estado de sincronización. La clave de la foto en R2 la arma el servidor y la app nunca la necesita.

## 9. Límites

| Límite | Valor |
|---|---|
| Fotos por inventario | 100 |
| Fotos por lote (`upload-urls` y `confirm`) | 20 |
| Peso por foto | 10 MB |
| Lado más largo de una foto | 2048 px |
| Cuerpo del `PUT` | 512 KB |
| Vigencia de una URL firmada | 15 minutos |

---

## Notas para la app (2026-12-11)

- **`report_type`:** la API acepta `move_in`, `move_out` y `periodic`
  (actualizado 2026-12-11). La app ofrece `move_in` (Entrega al arrendatario) y
  `move_out` (Recepción del inmueble); `periodic` no está en la app todavía.
- **Etiquetas de `general`:** la app usa `foto_N`, que cumple el formato
  `^[a-z][a-z0-9]*_[0-9]+$` (el ejemplo de arriba también lo usa).
- **`contract_number`:** ya existe la columna en Drift (v2); se guarda en
  mayúsculas como en el servidor.
- **Envío (etapa 4, bloque B):** el asesor toca "Enviar" en un inventario
  finalizado (`sync_status = queued`); la app lo intenta ya y, si falla por
  red o servidor, reintenta sola (al arrancar, al volver la red y cada
  5 minutos en primer plano, espaciando tras fallos seguidos). Usa WiFi o
  datos móviles. Los errores que reintentar no arregla (400, 413, 422, 404,
  falta un archivo) lo sacan de la cola con el mensaje en `sync_error`. Al
  entregarlo se borran sus fotos del teléfono; el registro del inventario
  queda.
- **`checklist_version`:** la app siempre envía 1. No hay inventarios de las
  etapas 1 y 2 en producción.
- **Las longitudes máximas** de los textos (`InspectionLimits` en
  `inspection_checklist.dart`) se aplican en la app para que el `PUT` no
  responda 422.

### Cambio: servicios en vez de contadores (2026-12-11, ya aplicado en la API)

La sección General ya no pide lectura, número ni foto de los contadores: solo
un check por servicio (agua, energía, gas). En la API se hizo esto:

1. Quitar `meters` del cuerpo del `PUT` y la tabla de contadores.
2. Agregar al inventario `has_water`, `has_energy` y `has_gas` (booleanos,
   `false` por defecto). No son obligatorios para entregar: sin marcar quiere
   decir que el inmueble no tiene el servicio.
3. Quitar `meter_id` de las fotos; el vínculo queda en `item_id` o
   `shot_slot`, a lo sumo uno.
4. Quitar `meters` del 400 de `submit`.

`checklist_version` sigue en 1: no hay inventarios enviados con contadores.
Las secciones obligatorias siguen necesitando al menos una foto, así que
General pide una (antes la cubrían las fotos de los contadores).
