# PDF del inventario: cambios para la app

Ya está listo el PDF del inventario firmado, y un endpoint nuevo para que el asesor lo descargue. Les avisaremos cuando esta versión de la API esté desplegada.

## 1. Qué pasa después de "Enviar"

Al entregar el inventario (`submit`), el servidor genera el PDF en segundo plano. Normalmente tarda pocos segundos; un inventario con muchas fotos puede tardar hasta un par de minutos. La app no tiene que esperarlo: el submit responde de inmediato con `"pdf_status": "pending"`.

Estados del PDF:

| `pdf_status` | Significado |
|---|---|
| `pending` | En cola |
| `generating` | Generándose |
| `ready` | Listo para descargar |
| `failed` | No se pudo generar. La oficina lo revisa y puede reintentarlo. |

## 2. Endpoint nuevo: `GET /inspections/{report_id}/pdf`

Lleva el token del asesor, como los demás endpoints. Solo funciona para el asesor que hizo el inventario, durante los **10 días** siguientes a la entrega. Después, el PDF solo se descarga desde la oficina.

**Respuesta 200 con el PDF listo:**

```json
{
  "report_id": "1b46692b-…",
  "pdf_status": "ready",
  "url": "https://…",
  "download_url": "https://…",
  "expires_at": "2026-12-19T23:45:00+00:00",
  "filename": "INM-2045_inventario.pdf",
  "size_bytes": 918949,
  "generated_at": "2026-12-19T23:30:12+00:00",
  "available_until": "2026-12-29T23:30:05+00:00"
}
```

- `url` abre el PDF y `download_url` lo descarga con el nombre de `filename`.
- **Las URL vencen a los 15 minutos** (`expires_at`). No las guarden: pidan el endpoint otra vez cuando las necesiten.
- **La descarga va directo a R2, sin el header `Authorization`**, igual que la subida de fotos. Si el interceptor de Dio agrega el token, R2 rechaza la petición.

**Respuesta 200 sin el PDF listo** (`pending`, `generating` o `failed`): los mismos campos, con `url`, `download_url`, `expires_at`, `filename`, `size_bytes` y `generated_at` en `null`. Para `pending` o `generating` pueden volver a preguntar cada pocos segundos, o cuando el asesor toque el botón otra vez.

**Errores:**

| Código | Cuándo |
|---|---|
| 403 | `"Solo la oficina puede descargar este PDF"`: pasaron los 10 días |
| 404 | El inventario no existe o es de otro asesor |
| 409 | `"El inventario no ha sido entregado"`, o el inventario fue dado de baja |

## 3. Sugerencia de interfaz

- **Listado:** en los inventarios entregados, mostrar un botón "PDF" hasta `available_until`. Después, ocultarlo o mostrar "Solicítelo a la oficina".
- **Según el estado:**
  - `pending` o `generating`: "El PDF se está generando".
  - `ready`: abrir o compartir. Con el PDF el asesor puede enviárselo al arrendatario, por ejemplo por WhatsApp; el sistema todavía no envía copias automáticas.
  - `failed`: "No se pudo generar el PDF; la oficina lo revisará".
- **Sin consultar el servidor:** la app puede calcular la fecha límite: `submitted_at` del submit + 10 días.

## 4. Qué muestra el PDF

Les sirve para saber qué datos de la app terminan en el documento:

- **Encabezado:** inmueble, referencia, unidad, contrato, tipo de inventario, nombre del asesor y fechas de finalización y entrega.
- **Resumen:** totales, servicios (agua, energía y gas), llaves, controles, tarjetas y observaciones generales.
- **Cada sección:**
  - la tabla del checklist, con los estados Regular y Malo resaltados y sus notas;
  - las fotos, con su etiqueta, hora, tipo de toma y descripción.
- **Página de firma:**
  - nombre, documento, teléfono, calidad en que firma (con empresa y NIT si es representante legal), fecha y hora de la firma;
  - **la ubicación, solo si la app la envía en `signer.latitude`, `longitude` y `accuracy_m`**; hoy llegan en null;
  - la imagen de la firma y, si se autorizó, la foto;
  - el texto de la autorización con su versión;
  - la huella SHA-256 de la firma y de la foto.
  - Si no hay firma, muestra el motivo y la nota.

La firma y la foto del firmante se borran del servidor apenas el PDF queda guardado: el PDF es la única copia.

## 5. Sin cambios

El PUT, `upload-urls`, `confirm`, `submit` y el texto de la autorización funcionan igual que en el documento anterior. El submit repetido también trae el `pdf_status` actual, pero para el PDF usen el endpoint nuevo.
