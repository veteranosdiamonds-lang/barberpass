# BarberPass Android

Aplicación móvil Flutter de BarberPass.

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

## CI y APK

El workflow principal está en `.github/workflows/build-android.yml` (en la raíz del repositorio). Ejecuta `flutter analyze`, `flutter test` y `flutter build apk --release`; el APK se guarda como artefacto temporal de GitHub Actions.

La configuración de firma Android actual usa la clave debug. El artefacto sirve para pruebas, no para publicar en Google Play. Para un lanzamiento se necesita una clave de firma de producción protegida, pruebas en dispositivos reales y revisión de los requisitos de publicación.
