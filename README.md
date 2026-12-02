# Sistema de Control de Asistencia a Charlas — UNSAAC

Aplicación móvil multiplataforma en **Flutter** desarrollada para la **Escuela Profesional de Ingeniería Informática y de Sistemas (UNSAAC)** — Curso: *Desarrollo de Software II (Práctica Calificada 01)*.

Permite automatizar el registro de asistencia a charlas y conferencias mediante **código QR**, carga de **comprobantes de contingencia (imagen/PDF)**, **precarga masiva desde CSV**, persistencia local **SQLite** y soporte **Offline-First** con sincronización automática al recuperar la conexión.

---

## Requisitos Previos

- **Flutter SDK**: `3.47.8` (canal stable) o superior
- **Dart SDK**: `3.13.7` o superior
- **Android Studio / Xcode** con emulador o dispositivo físico (Android API >= 21 / iOS)

---

## Paquetes Utilizados (`pubspec.yaml`)

| Paquete | Versión | Propósito |
| :--- | :--- | :--- |
| `flutter_riverpod` | `^2.6.1` | Gestión de estado reactiva e inyección de dependencias |
| `sqflite` | `^2.4.1` | Base de datos relacional local SQLite (Offline-First) |
| `path` | `^1.9.1` | Resolución segura de rutas de base de datos |
| `shared_preferences` | `^2.3.5` | Persistencia ligera de sesión y bandera de precarga CSV |
| `connectivity_plus` | `^6.1.1` | Detección en tiempo real del estado de red |
| `qr_flutter` | `^4.1.0` | Generación dinámica de códigos QR por charla |
| `mobile_scanner` | `^6.0.2` | Lectura de códigos QR mediante cámara |
| `file_picker` | `^8.1.7` | Selección de archivos CSV y comprobantes PDF/imagen |
| `image_picker` | `^1.1.2` | Selección de fotografías desde galería |
| `intl` | `^0.20.2` | Formateo de fechas y horas |
| `uuid` | `^4.5.1` | Generación de identificadores únicos y tokens QR |
| `equatable` | `^2.0.7` | Comparación por valor en entidades y fallos |
| `http` | `^1.2.2` | Cliente HTTP base para comunicación con servicios web |

---

## Instalación y Ejecución

1. **Clonar o descomprimir el proyecto** y ubicarse en la raíz:
   ```bash
   cd sistema_control_de_asistencia
   ```

2. **Instalar dependencias**:
   ```bash
   flutter pub get
   ```

3. **Verificar análisis estático y pruebas**:
   ```bash
   flutter analyze
   flutter test
   ```

4. **Ejecutar en dispositivo o emulador**:
   ```bash
   flutter run
   ```

---

## Credenciales de Demostración

La base de datos SQLite crea automáticamente dos cuentas iniciales al primer inicio:

- **Administrador / Docente**:
  - **Correo / Código**: `admin@unsaac.edu.pe` (o `DOC-001`)
  - **Contraseña**: `admin123`
- **Estudiante de Pregrado**:
  - **Código universitario**: `201234` (o `201234@unsaac.edu.pe`)
  - **Contraseña**: `123456`

También es posible registrar nuevos usuarios desde la pantalla **Registrarme como Estudiante**.

---

## Archivo CSV Precargado

El catálogo inicial de charlas se encuentra integrado en [`assets/charlas_cc_unsaac.csv`](assets/charlas_cc_unsaac.csv) y se carga automáticamente en SQLite al iniciar la aplicación. Los docentes/administradores también pueden importar nuevos archivos `.csv` desde la barra superior del catálogo.

---

## Funcionalidades por Rol

### Rol Administrador / Ponente (Docente)
- Inicio de sesión seguro.
- Creación y edición de charlas de Ciencias de la Computación.
- Carga masiva de charlas desde archivo CSV (`assets/charlas_cc_unsaac.csv` o archivo externo).
- Generación de **código QR dinámico** por charla y activación de **emisión Bluetooth (proximidad)**.
- Reporte de asistentes y **validación (Aprobar / Rechazar)** de comprobantes adjuntos en imagen o PDF.

### Rol Estudiante de Pregrado
- Registro e inicio de sesión con código universitario.
- Catálogo de charlas con búsqueda y filtros por área temática y fecha.
- Marcado de asistencia mediante **escaneo QR** (con respaldo de ingreso manual).
- Marcado de asistencia por contingencia mediante **carga de comprobante (foto o PDF)**.
- Historial académico con conteo de charlas validadas, horas acumuladas y estado de sincronización.
- **Modo Offline-First**: guarda asistencias sin conexión y las sincroniza automáticamente al reconectar (incluye interruptor de simulación offline para pruebas).
