Escrito para: el equipo de la app del inventario.

> Recibido del equipo de la API el 2026-12-19. Amplía `api_sincronizacion.md`:
> lo que no se menciona aquí no cambia. Ver "Notas para la app" al final.

# Firma del inventario: cambios para la app

La API y la base de datos ya están listas. Desde ahora, **todo inventario debe llevar firma o un motivo por el que no la tiene**. El servidor rechaza el inventario si no trae ninguno de los dos.

## 1. Flujo nuevo

1. El asesor termina el inventario, y en ese momento se guarda `device_completed_at`.
2. Pantalla de firma. El firmante hace una de dos cosas:
   - **Firma:** lee la autorización, se ingresan sus datos, firma y, si acepta, se le toma una foto.
   - **No firma:** se elige el motivo, que es `absent` (no estuvo presente) o `refused` (no quiso firmar). Se puede agregar una nota.
3. Se sincroniza como hoy: PUT, upload-urls, subida a R2, confirm y submit. La firma y la foto se suben igual que las fotos del inventario.

**Importante:** `signed_at` debe ser igual o posterior a `device_completed_at`. Si el asesor reabre el inventario y lo vuelve a finalizar, hay que firmar de nuevo.

## 2. Texto de la autorización

`GET /inspections/consent/current` (con el token del asesor) devuelve:

```json
{ "version": 1, "title": "…", "body": "…", "published_at": "…" }
```

- Mostrar `title` y `body` antes de firmar. `body` trae párrafos separados por `\n\n`.
- Guardar el texto en el teléfono para poder firmar sin conexión, y enviar en `consent_version` la versión que se mostró.
- La versión 1 es provisional. Cuando haya un texto nuevo, la versión 1 seguirá aceptándose.

## 3. Datos del firmante

Quien firma es siempre una persona natural.

| Campo | Regla |
|---|---|
| `full_name` | 3 a 150 caracteres |
| `document_type` | `CC`, `CE`, `PA` o `PPT` |
| `document_number` | 3 a 20 letras, números o guiones. El servidor quita los puntos y los espacios. |
| `phone` | 7 a 15 dígitos, puede empezar con `+`. El servidor quita espacios, guiones, paréntesis y puntos. |
| `capacity` | **Obligatorio.** `tenant` (el arrendatario), `legal_representative` (representante legal de la empresa arrendataria) o `authorized` (autorizado por el arrendatario). |
| `company_name`, `company_nit` | **Solo y obligatorios** con `legal_representative`. NIT: de 6 a 10 dígitos, con o sin dígito de verificación (`900123456-7`). Con otro `capacity` deben ir en `null`. |
| `signed_at` | Fecha y hora **con zona horaria** |
| `tz_offset_minutes` | Por ejemplo, `-300` para Colombia |
| `latitude`, `longitude`, `accuracy_m` | Opcionales |
| `consent_version` | La versión del texto que se mostró |

## 4. Imágenes (todas en JPEG)

| | Firma (`signature`) | Foto del firmante (`photo`) |
|---|---|---|
| ¿Obligatoria? | Sí, si hay firmante | No. Es un dato sensible: solo si la persona acepta. |
| Lado máximo | 1200 px | 1024 px |
| Peso máximo | 512 KB | 2 MB |
| Notas | Trazo sobre fondo blanco, exportada en JPEG | Cámara frontal |

Cada imagen lleva `id` (un UUID nuevo, distinto del de cualquier foto o sección), `mime: "image/jpeg"`, `width`, `height`, `size_bytes` y `sha256`. Si la persona vuelve a firmar, cambia el `sha256` y la imagen debe subirse otra vez.

## 5. Cambios en el PUT `/inspections/{id}`

Campos nuevos en el cuerpo. **Con firma:**

```json
"signer": {
  "full_name": "Ana María Pérez",
  "document_type": "CC",
  "document_number": "1037000111",
  "phone": "+573001234567",
  "capacity": "tenant",
  "company_name": null,
  "company_nit": null,
  "signed_at": "2026-12-19T15:42:10-05:00",
  "tz_offset_minutes": -300,
  "latitude": 6.2442, "longitude": -75.5812, "accuracy_m": 12.5,
  "consent_version": 1,
  "signature": { "id": "…", "mime": "image/jpeg", "width": 800, "height": 300,
                 "size_bytes": 45210, "sha256": "…" },
  "photo": null
},
"unsigned_reason": null,
"unsigned_notes": ""
```

**Sin firma:**

```json
"signer": null,
"unsigned_reason": "refused",
"unsigned_notes": "Dijo que lo revisaría con su abogado"
```

`unsigned_notes` es opcional y admite hasta 500 caracteres.

**Respuesta:** los `id` de la firma y la foto aparecen al final de `pending_media_ids`. `total_media` y `confirmed_media` siguen contando solo las fotos del inventario.

## 6. Subida y confirmación

No hay endpoints nuevos.

- Los `id` de la firma y la foto se mandan en `media_ids` a `/media/upload-urls` y a `/media/confirm`, junto con las fotos o en un lote aparte.
- Para subir a R2, usar `Content-Type: image/jpeg`.
- Mientras la firma o la foto estén pendientes, el submit responde **409** con sus `id` en `pending_media_ids`.

## 7. Submit

La respuesta trae un campo nuevo, `"pdf_status": "pending"`. El PDF se genera en el servidor después del submit, y la app no tiene que esperarlo.

## 8. Otros cambios

- El límite sube a **150 fotos** por inventario. Con 151, la API responde 422.

## 9. Errores nuevos

| Código | Cuándo |
|---|---|
| 400 | `"Falta el motivo por el que no hay firma"`: no vino ni `signer` ni `unsigned_reason`. |
| 400 | `"La firma es anterior a la finalización del inventario"` |
| 400 | `"Versión de la autorización desconocida: N"` |
| 422 | `signer` junto con `unsigned_reason` o con `unsigned_notes`. También un formato inválido (documento, teléfono, NIT), un tipo de documento o `capacity` fuera de la lista, la empresa que falta o que sobra, una imagen demasiado grande, `signed_at` sin zona horaria, o la firma y la foto con el mismo `id`. |

## 10. Base de datos local (Drift)

- **Agregar al inventario:** los datos del firmante, `consent_version`, `unsigned_reason` y `unsigned_notes`.
- **Firma y foto:** guardarlas como archivos locales con su `id`, `sha256`, tamaño y estado de subida, igual que las fotos.
- **Texto de la autorización:** guardar en caché el último texto (versión, título y cuerpo).

## 11. Pendiente en el servidor

Lo avisaremos cuando esté listo:

- **Generación del PDF.** Hasta entonces los inventarios entregados quedan con `pdf_status` en `pending`.
- **Descarga del PDF:** `GET /inspections/{id}/pdf`. El asesor podrá descargarlo durante los 10 días siguientes a la entrega; después, solo la oficina.

---

## Notas para la app (2026-12-19)

- **`unsigned_notes` con firmante** (confirmado por la API el 2026-12-19): sin
  el campo o vacío, el servidor lo toma como `""`. El 422 solo ocurre con un
  `unsigned_notes` con texto o un `unsigned_reason` distinto de null. La app
  omite el campo cuando hay firmante.
- **`company_name`:** el servidor acepta de 2 a 200 caracteres, contados
  después de juntar los espacios repetidos. La app usa el mismo límite.
- **Fotos por inventario:** la app acepta hasta 150, igual que la API.
