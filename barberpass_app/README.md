# Stylo Android

Aplicación móvil Flutter de Stylo.

## Desarrollo

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Supabase

El cliente se inicializa en `lib/app.dart`. Para configurar el endpoint y la clave publicable al compilar:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://TU_PROYECTO.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=TU_CLAVE_PUBLICABLE
```

No agregues nunca claves secretas ni `service_role` al cliente.

Para que el restablecimiento de contraseña vuelva a la app, agrega `com.barberpass.barberpass_app://login-callback` a la lista de Redirect URLs de Supabase Auth. El esquema también está declarado en `android/app/src/main/AndroidManifest.xml`.

## Inicio de sesión con Google

El botón "Continuar con Google" usa Supabase Auth OAuth y solicita el selector de cuentas de Google.

Para activarlo en producción:

1. En Google Cloud Console, configura Google Auth Platform y crea las credenciales OAuth para Android con el paquete de la app y las huellas SHA-1 de los certificados de prueba y producción.
2. En Supabase Dashboard, abre Authentication → Sign In / Providers → Google y habilita Google. Registra los Client IDs necesarios y el Client Secret correspondiente cuando el flujo lo requiera.
3. En Supabase Authentication → URL Configuration → Redirect URLs, agrega exactamente `com.barberpass.barberpass_app://login-callback`.
4. En Google Cloud, configura como URI de redirección autorizada la URL de callback que muestra el proveedor Google en Supabase.

No publiques credenciales privadas en el código de Flutter ni en GitHub. El inicio con Google no estará operativo hasta completar y verificar esta configuración en las consolas de Google y Supabase.

## CI y APK

El workflow principal está en `.github/workflows/build-android.yml` (en la raíz del repositorio). Ejecuta `flutter analyze`, `flutter test` y `flutter build apk --release`; el APK se guarda como artefacto temporal de GitHub Actions.

La configuración de firma Android actual usa la clave debug. El artefacto sirve para pruebas, no para publicar en Google Play. Para un lanzamiento se necesita una clave de firma de producción protegida, pruebas en dispositivos reales y revisión de los requisitos de publicación.
