# BARBERPASS

**Tu estilo. Tu tiempo.**

BarberPass es una aplicación Flutter para descubrir barberías, consultar servicios y solicitar citas. Incluye una web de presentación premium y Supabase como backend.

## Componentes

- **Aplicación Android:** `barberpass_app/` (Flutter).
- **Sitio web:** `website/` (HTML, CSS y JavaScript estáticos).
- **Base de datos y autenticación:** Supabase.
- **Migraciones:** `supabase/migrations/`.

## Funciones implementadas

- Registro e inicio de sesión con correo y contraseña.
- Recuperación de contraseña por correo (requiere configurar el enlace profundo en Supabase).
- Perfil básico de usuario.
- Exploración y búsqueda de barberías por nombre o ciudad.
- Catálogo de servicios, precios, duración y barberos.
- Solicitud de citas y consulta de reservas.
- Confirmación, cancelación y finalización de citas según permisos.
- Alta y edición de barbería y servicios.
- Activación y desactivación de servicios.
- Validaciones en la base de datos para evitar solapamientos y reservas con precios/duraciones desactualizados.

## Ejecutar la aplicación

Requisitos: Flutter estable, Android SDK y una conexión a internet.

```bash
cd barberpass_app
flutter pub get
flutter analyze
flutter test
flutter run
```

La URL de Supabase y la clave publicable se pueden suministrar en compilación:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://TU_PROYECTO.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=TU_CLAVE_PUBLICABLE
```

La clave publicable/anon puede estar en el cliente móvil; **nunca** incluyas una clave `service_role`, una clave secreta ni credenciales de administración en la app o en la web.

## Configuración necesaria de Supabase

En Authentication → URL Configuration → Redirect URLs, agrega exactamente:

`com.barberpass.barberpass_app://login-callback`

El Android Manifest ya declara ese esquema. La recuperación de contraseña debe probarse en un dispositivo Android después de configurar el redirect.

Las migraciones versionadas están en `supabase/migrations/`. El backend debe conservar RLS activado en las tablas expuestas. No desactives RLS para resolver errores de permisos.

## Sitio web

El contenido de `website/` se publica mediante GitHub Actions cuando hay cambios en esa carpeta. La web de presentación está aquí:

https://veteranosdiamonds-lang.github.io/barberpass/

El botón de instalación permanece como “próximamente” hasta que exista una versión firmada, probada y lista para distribuir.

## Compilar un APK de pruebas

```bash
cd barberpass_app
flutter build apk --release
```

El flujo de GitHub Actions ejecuta análisis, pruebas y compilación, y guarda el APK como artefacto temporal. La configuración Android actual firma el APK con la clave de depuración: **no es una versión de publicación para Google Play**. Antes de distribuir públicamente se necesita una clave de firma de producción protegida y una revisión de publicación.

## Pendiente antes del lanzamiento público

- Configurar y probar el redirect de recuperación de contraseña.
- Definir y validar horarios de atención y disponibilidad real por barbería/barbero.
- Probar los flujos de cliente y profesional con cuentas reales de prueba.
- Probar en dispositivos Android físicos y distintas resoluciones.
- Preparar política de privacidad y condiciones definitivas con los datos y procesos reales del negocio.
- Configurar firma de producción y el proceso de distribución.
- Integrar notificaciones y pagos solo cuando se definan proveedores, cuentas y requisitos.

No se debe considerar libre de errores ni listo para producción hasta completar estas pruebas y configuraciones.
