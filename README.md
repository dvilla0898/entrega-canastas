# Entrega de canastas

App móvil en Flutter para registrar, por año y sociedad, si cada persona del
personal recibió su canasta navideña.

## Funcionalidad

- **Cabecera**: el usuario elige el año (actual y dos anteriores) y la
  sociedad. Al continuar se descarga el personal de esa cabecera al teléfono
  si aún no está (por ahora con datos de prueba).
- **Registro**: por **QR** (cámara) o **digitando el documento**. La app busca
  a la persona en el personal descargado y muestra su nombre para confirmar.
  - Si no existe, muestra *Persona no encontrada*.
  - Si ya recibió su canasta en ese año y sociedad, muestra *Ya recibió su
    canasta* con la fecha y hora del registro, y no permite registrarla otra vez.
    La base local también lo impide con un índice único.
- **Fecha y hora**: se guarda el momento en que se escaneó o digitó el
  documento, y se muestra en el listado.
- **Listado**: personas registradas con documento, método (QR o digitado),
  fecha y hora y estado de sincronización, con búsqueda y filtros.
- **Sincronización (simulada)**: envía a la web las entregas pendientes de
  todas las cabeceras y las marca como sincronizadas.
- Funciona sin conexión: todo se guarda en SQLite en el teléfono.

## Datos de prueba

Las tres sociedades y su personal son ficticios (`lib/data/mock_data.dart`).
Documentos fáciles de recordar:

| Sociedad | Documento | Nombre |
|---|---|---|
| 1000 · Agroindustrial Los Andes S.A.C. | 12345678 | María Fernanda Quispe Rojas |
| 1000 · Agroindustrial Los Andes S.A.C. | 87654321 | José Luis Huamán Torres |
| 2000 · Comercializadora del Pacífico S.A. | 11223344 | Ana Lucía Mendoza Vargas |
| 3000 · Servicios Logísticos del Sur S.R.L. | 44332211 | Carlos Alberto Ramírez Flores |

Cada sociedad tiene además unas 40 personas generadas (documentos que empiezan
con 4). Para probar el QR basta un código QR cuyo contenido sea el número de
documento.

## Estructura

```
lib/
  models/      Sociedad, Persona, Entrega, DescargaPersonal
  data/        Repositorio local (SQLite) y datos de prueba
  services/    APIs de descarga de personal y sincronización (simuladas)
  state/       AppState: cabecera, búsqueda, registro y sincronización
  screens/     Inicio, cabecera, escáner, registro, listado y sincronización
  widgets/     Componentes visuales comunes
```

Para conectar el backend real, implementar `PersonalApi` y `SyncApi`
(`lib/services/remote_services.dart`) y pasarlos en `lib/main.dart`.

## Desarrollo

Requiere Flutter 3.50 o superior.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Los tests de la base local usan `sqflite_common_ffi`, que necesita
`libsqlite3` en Linux (`sudo apt-get install libsqlite3-dev`).

## Flujo de trabajo

La rama `master` está protegida: todo cambio entra por pull request y debe
pasar el check **Análisis, tests y build** (`.github/workflows/ci.yml`).
