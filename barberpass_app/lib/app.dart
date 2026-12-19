import 'package:flutter/cupertino.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:barberpass_app/push_notifications.dart';

// Stylo signature palette: warm obsidian, espresso graphite, champagne gold and soft ivory.
const ink = Color(0xFFFFF8EB), dark = Color(0xFF19140F), cream = Color(0xFF241C13), paper = Color(0xF033291F), gold = Color(0xFFDDBB78), muted = Color(0xFFB8AA96);

Future<void> launchBarberPass() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://wfffkfnrlvxlwhbfvwrr.supabase.co');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY', defaultValue: 'sb_publishable_6h_fXHAJBk5FiB03x5470w_QpehiZl7');
  await Supabase.initialize(url: url, publishableKey: key);
  await StyloPushNotifications.instance.initialize();
  runApp(const BarberPass());
}

class BarberPass extends StatelessWidget {
  final bool enableAuthentication;
  const BarberPass({super.key, this.enableAuthentication = true});
  @override
  Widget build(BuildContext context) => MaterialApp(
    scaffoldMessengerKey: StyloPushNotifications.instance.messengerKey,
    title: 'STYLO', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      // Never inherit accidental platform/default underlines in app copy.
      textTheme: ThemeData.dark().textTheme.apply(decoration: TextDecoration.none),
      primaryTextTheme: ThemeData.dark().primaryTextTheme.apply(decoration: TextDecoration.none),
      scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark, surface: paper).copyWith(
        primary: gold, secondary: const Color(0xFFF3D99A), tertiary: const Color(0xFFAA7940), surface: paper,
        onSurface: ink, outline: muted.withValues(alpha: .24), error: const Color(0xFFE07878),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream, foregroundColor: ink, elevation: 0,
        centerTitle: false, scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.2, decoration: TextDecoration.none),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: gold, selectionColor: gold.withValues(alpha: .28), selectionHandleColor: gold),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: gold, textStyle: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF3A3024),
        selectedColor: gold.withValues(alpha: .20),
        disabledColor: const Color(0xFF3A3024),
        secondarySelectedColor: gold.withValues(alpha: .20),
        labelStyle: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w700),
        secondaryLabelStyle: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.w800),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: gold.withValues(alpha: .16))),
        side: BorderSide(color: gold.withValues(alpha: .16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF3A3024),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26), side: BorderSide(color: gold.withValues(alpha: .18))),
        titleTextStyle: const TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w900),
        contentTextStyle: const TextStyle(color: muted, fontSize: 13, height: 1.45),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF3A3024),
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: gold,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? gold : muted),
        trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? gold.withValues(alpha: .30) : Colors.white12),
      ),
      dividerTheme: DividerThemeData(color: Colors.white.withValues(alpha: .08), thickness: 1),
      // Keep every native date picker aligned with Stylo's champagne palette.
      // Explicitly style today's outline and calendar dividers to avoid platform
      // default accent colors bleeding into the booking agenda.
      datePickerTheme: DatePickerThemeData(
        backgroundColor: const Color(0xFF33291F),
        headerBackgroundColor: dark,
        headerForegroundColor: gold,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return dark;
          if (states.contains(WidgetState.disabled)) return muted.withValues(alpha: .45);
          return ink;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? gold : Colors.transparent),
        todayForegroundColor: WidgetStatePropertyAll(gold),
        todayBackgroundColor: WidgetStatePropertyAll(Colors.transparent),
        todayBorder: BorderSide(color: gold.withValues(alpha: .78), width: 1.2),
        weekdayStyle: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w700),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? dark : ink),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? gold : Colors.transparent),
        dividerColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: gold.withValues(alpha: .20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF3A3024),
        contentTextStyle: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: gold.withValues(alpha: .22))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: const Color(0xF0342A1F),
        indicatorColor: gold.withValues(alpha: .16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          color: states.contains(WidgetState.selected) ? gold : muted,
          fontSize: 11, fontWeight: FontWeight.w600,
        )),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFF3A3024),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: Colors.white.withValues(alpha: .08))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: gold.withValues(alpha: .75), width: 1.2)),
        labelStyle: const TextStyle(color: muted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold, foregroundColor: const Color(0xFF2B2115),
          elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink, side: BorderSide(color: Colors.white.withValues(alpha: .14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
      ),
      cardTheme: CardThemeData(
        color: paper, elevation: 0, margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: .06)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      }),
    ),
    home: enableAuthentication ? const AuthGate() : const MainShell(preview: true),
  );
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}
class _AuthGateState extends State<AuthGate> {
  late final StreamSubscription<AuthState> sub;
  bool signedIn = Supabase.instance.client.auth.currentSession != null;
  bool recovering = false;
  @override
  void initState() {
    super.initState();
    sub = Supabase.instance.client.auth.onAuthStateChange.listen((e) {
      if (!mounted) return;
      if (e.event == AuthChangeEvent.passwordRecovery) {
        setState(() { signedIn = true; recovering = true; });
      } else if (e.event == AuthChangeEvent.signedOut) {
        setState(() { signedIn = false; recovering = false; });
      } else if (e.session != null) {
        setState(() => signedIn = true);
      }
    });
  }
  @override
  void dispose() { sub.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => recovering
      ? PasswordRecoveryScreen(onCompleted: () { if (mounted) setState(() => recovering = false); })
      : signedIn ? MainShell(key: ValueKey(Supabase.instance.client.auth.currentUser?.userMetadata?['active_mode'] ?? 'client')) : const AuthScreen();
}

class PasswordRecoveryScreen extends StatefulWidget {
  final VoidCallback onCompleted;
  const PasswordRecoveryScreen({super.key, required this.onCompleted});
  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}
class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool loading = false, obscure = true;
  String? message;
  @override
  void dispose() { password.dispose(); confirmation.dispose(); super.dispose(); }
  Future<void> updatePassword() async {
    if (password.text.length < 8) { setState(() => message = 'Usa al menos 8 caracteres.'); return; }
    if (password.text != confirmation.text) { setState(() => message = 'Las contraseñas no coinciden.'); return; }
    setState(() { loading = true; message = null; });
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(password: password.text));
      if (!mounted) return;
      showMessage(context, 'Contraseña actualizada.');
      widget.onCompleted();
    } on AuthException catch (e) {
      if (mounted) setState(() => message = e.message);
    } catch (_) {
      if (mounted) setState(() => message = 'No pudimos actualizar la contraseña. Solicita un nuevo enlace.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.lock_reset, color: gold, size: 52),
          const SizedBox(height: 18),
          const Text('Nueva contraseña', textAlign: TextAlign.center, style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('Elige una contraseña segura para tu cuenta.', textAlign: TextAlign.center, style: TextStyle(color: muted)),
          const SizedBox(height: 22),
          TextField(controller: password, obscureText: obscure, decoration: InputDecoration(labelText: 'Nueva contraseña', suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility : Icons.visibility_off)))),
          const SizedBox(height: 12),
          TextField(controller: confirmation, obscureText: obscure, decoration: const InputDecoration(labelText: 'Confirmar contraseña')),
          if (message != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(message!, style: const TextStyle(color: Colors.redAccent))),
          const SizedBox(height: 20),
          FilledButton(onPressed: loading ? null : updatePassword, style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: gold), child: Text(loading ? 'ACTUALIZANDO...' : 'GUARDAR CONTRASEÑA')),
        ],
      )),
    ))),
  );
}

class _StyloAuthOrnamentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFFDDBB78).withValues(alpha: .16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final fine = Paint()
      ..color = const Color(0xFFFFE8BE).withValues(alpha: .075)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;

    for (var i = 0; i < 7; i++) {
      final inset = 13.0 + i * 11;
      final rect = Rect.fromLTWH(size.width - 105 + i * 4, -85 + i * 5, 190 - i * 7, 190 - i * 7);
      canvas.drawArc(rect, .25, 2.1, false, i.isEven ? line : fine);
      final leftRect = Rect.fromLTWH(-122 + i * 7, size.height - 132 + i * 4, 180 - i * 8, 180 - i * 8);
      canvas.drawArc(leftRect, 3.15, 2.25, false, i.isEven ? fine : line);
      final p = Path()
        ..moveTo(inset, size.height - 24 - i * 5)
        ..lineTo(size.width * .34 + i * 5, size.height - 24 - i * 5);
      canvas.drawPath(p, fine);
    }

    final diagonal = Paint()
      ..color = const Color(0xFFDDBB78).withValues(alpha: .09)
      ..strokeWidth = .8;
    for (var i = 0; i < 8; i++) {
      final x = size.width - 18 - i * 13.0;
      canvas.drawLine(Offset(x, 0), Offset(x - 45, 52), diagonal);
    }
    final dot = Paint()..color = const Color(0xFFFFE8BE).withValues(alpha: .28);
    canvas.drawCircle(Offset(size.width - 27, size.height - 30), 1.6, dot);
    canvas.drawCircle(Offset(25, 34), 1.3, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), phone = TextEditingController(), email = TextEditingController(), password = TextEditingController();
  bool registering = false, loading = false, obscure = true, messageSuccess = false;
  bool professionalMode = false;
  String? message;
  @override
  void dispose() { name.dispose(); phone.dispose(); email.dispose(); password.dispose(); super.dispose(); }
  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() { loading = true; message = null; messageSuccess = false; });
    try {
      final auth = Supabase.instance.client.auth;
      if (registering) {
        final result = await auth.signUp(email: email.text.trim(), password: password.text, emailRedirectTo: 'com.barberpass.barberpass_app://login-callback/', data: {'full_name': name.text.trim(), 'phone': phone.text.trim()});
        if (result.session == null) {
          setState(() { message = '¡Cuenta creada! Confirma tu correo. Al tocar el enlace, Stylo se abrirá y entrarás automáticamente, sin volver a escribir tu contraseña.'; messageSuccess = true; });
        } else if (result.user != null) {
          await profileUpsert(result.user!.id, name.text.trim(), phone.text.trim());
        }
      } else {
        final result = await auth.signInWithPassword(email: email.text.trim(), password: password.text);
        if (result.user != null) {
          await auth.updateUser(UserAttributes(data: {
            ...(auth.currentUser?.userMetadata ?? <String, dynamic>{}),
            'active_mode': professionalMode ? 'professional' : 'client',
          }));
          await profileUpsert(result.user!.id, '', '');
        }
      }
    } on AuthException catch (e) { if (mounted) setState(() => message = e.message); }
    on PostgrestException catch (e) { if (mounted) setState(() => message = e.message); }
    catch (e) {
      if (!mounted) return;
      final details = e.toString();
      final networkFailure = details.contains('Failed host lookup') || details.contains('SocketException') || details.contains('Network is unreachable');
      setState(() => message = networkFailure
          ? 'No se puede conectar con Stylo. Revisa tu conexión, desactiva temporalmente la VPN o el DNS privado y vuelve a intentarlo.'
          : 'No pudimos completar la operación. Inténtalo de nuevo.');
    }
    finally { if (mounted) setState(() => loading = false); }
  }
  Future<void> resetPassword() async {
    final address = email.text.trim();
    if (!address.contains('@')) { setState(() => message = 'Escribe tu correo para enviarte el enlace.'); return; }
    setState(() { loading = true; message = null; messageSuccess = false; });
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(address, redirectTo: 'com.barberpass.barberpass_app://login-callback/');
      if (mounted) setState(() { message = 'Si el correo está registrado, recibirás un enlace para cambiar tu contraseña.'; messageSuccess = true; });
    } on AuthException catch (e) { if (mounted) setState(() => message = e.message); }
    catch (_) { if (mounted) setState(() => message = 'No pudimos enviar el enlace. Inténtalo más tarde.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  Future<void> profileUpsert(String id, String fullName, String phoneNumber) async {
    await Supabase.instance.client.from('profiles').upsert({
      'id': id,
      if (fullName.isNotEmpty) 'full_name': fullName,
      if (phoneNumber.isNotEmpty) 'phone': phoneNumber,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF21180F),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Signature brand panel: decorative linework and a centered wordmark.
                  Container(
                    height: 218,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF49331F), Color(0xFF261B12), Color(0xFF17120D)],
                        stops: [0, .48, 1],
                      ),
                      border: Border.all(color: gold.withValues(alpha: .48), width: 1.1),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF080604).withValues(alpha: .55), blurRadius: 28, offset: const Offset(0, 15)),
                        BoxShadow(color: gold.withValues(alpha: .10), blurRadius: 24, spreadRadius: -5),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: _StyloAuthOrnamentPainter()),
                        Positioned(
                          top: 17, left: 20, right: 20,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(width: 22, height: 1, color: gold.withValues(alpha: .65)),
                              const SizedBox(width: 9),
                              Text('ESTILO · PRESENCIA · DISTINCIÓN',
                                style: TextStyle(color: const Color(0xFFF0D8AA).withValues(alpha: .88), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                              const SizedBox(width: 9),
                              Container(width: 22, height: 1, color: gold.withValues(alpha: .65)),
                            ],
                          ),
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 52, height: 52,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: gold.withValues(alpha: .10),
                                  border: Border.all(color: gold.withValues(alpha: .58), width: 1),
                                  boxShadow: [BoxShadow(color: gold.withValues(alpha: .13), blurRadius: 20, spreadRadius: 1)],
                                ),
                                child: const Icon(Icons.content_cut_rounded, color: Color(0xFFF1D39B), size: 24),
                              ),
                              const SizedBox(height: 9),
                              const Text('STYLO',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  color: Color(0xFFFFE8BE),
                                  fontSize: 49,
                                  height: 1,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 6.5,
                                  shadows: [Shadow(color: Color(0xAA000000), blurRadius: 14, offset: Offset(0, 4))],
                                )),
                              const SizedBox(height: 9),
                              Text('TU ESTILO. TU BARBERÍA. TU MOMENTO.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: const Color(0xFFF4E4CA).withValues(alpha: .84), fontSize: 8, fontWeight: FontWeight.w700, letterSpacing: 1.35)),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 13, left: 0, right: 0,
                          child: Center(child: Container(width: 54, height: 1, decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Colors.transparent, gold.withValues(alpha: .8), Colors.transparent]),
                          ))),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [Color(0xFF3B2C1F), Color(0xFF2B2117), Color(0xFF241B13)],
                      ),
                      border: Border.all(color: gold.withValues(alpha: .24), width: 1),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: .38), blurRadius: 25, offset: const Offset(0, 12)),
                        BoxShadow(color: gold.withValues(alpha: .045), blurRadius: 18, spreadRadius: -4),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Container(width: 4, height: 27, decoration: BoxDecoration(
                            color: gold, borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: gold.withValues(alpha: .35), blurRadius: 9)],
                          )),
                          const SizedBox(width: 11),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(registering ? 'BIENVENIDO A STYLO' : 'TU PRÓXIMO NIVEL COMIENZA AQUÍ',
                              style: const TextStyle(color: gold, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.15)),
                            const SizedBox(height: 3),
                            Text(registering ? 'Crea tu cuenta' : 'Bienvenido de nuevo',
                              style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.45)),
                          ])),
                        ]),
                        const SizedBox(height: 20),
                        if (!registering) ...[
                        const Text('ELIGE TU EXPERIENCIA', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.45)),
                        const SizedBox(height: 9),
                        Row(children: [
                          Expanded(child: ChoiceChip(
                            avatar: const Icon(Icons.person_outline_rounded, size: 17),
                            label: const Text('Cliente'), selected: !professionalMode,
                            onSelected: loading ? null : (_) => setState(() => professionalMode = false),
                            selectedColor: gold.withValues(alpha: .22),
                            labelStyle: TextStyle(color: !professionalMode ? gold : ink, fontWeight: FontWeight.w800),
                            side: BorderSide(color: !professionalMode ? gold.withValues(alpha: .65) : Colors.white12),
                          )),
                          const SizedBox(width: 9),
                          Expanded(child: ChoiceChip(
                            avatar: const Icon(Icons.storefront_outlined, size: 17),
                            label: const Text('Profesional'), selected: professionalMode,
                            onSelected: loading ? null : (_) => setState(() => professionalMode = true),
                            selectedColor: gold.withValues(alpha: .22),
                            labelStyle: TextStyle(color: professionalMode ? gold : ink, fontWeight: FontWeight.w800),
                            side: BorderSide(color: professionalMode ? gold.withValues(alpha: .65) : Colors.white12),
                          )),
                        ]),
                        const SizedBox(height: 11),
                        Text(registering
                          ? 'Tu espacio Stylo quedará configurado con esta elección.'
                          : 'Elige cómo quieres entrar. Para cambiar después, tendrás que cerrar sesión.',
                          style: const TextStyle(color: muted, fontSize: 10, height: 1.4)),
                        const SizedBox(height: 12),
                        ],
                        if (registering) ...[
                          TextFormField(controller: name, textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(labelText: 'Nombre completo', prefixIcon: Icon(Icons.person_outline_rounded)),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Escribe tu nombre' : null),
                          const SizedBox(height: 12),
                          TextFormField(controller: phone, keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(labelText: 'Teléfono (opcional)', prefixIcon: Icon(Icons.phone_outlined))),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(controller: email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(labelText: 'Correo electrónico', prefixIcon: Icon(Icons.mail_outline_rounded)),
                          validator: (v) => v == null || !v.contains('@') ? 'Escribe un correo válido' : null),
                        const SizedBox(height: 12),
                        TextFormField(controller: password, obscureText: obscure, autofillHints: [registering ? AutofillHints.newPassword : AutofillHints.password],
                          decoration: InputDecoration(labelText: 'Contraseña', prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure),
                              icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
                          validator: (v) => v == null || v.length < 8 ? 'Usa al menos 8 caracteres' : null),
                        if (!registering)
                          Align(alignment: Alignment.centerRight,
                            child: TextButton(onPressed: loading ? null : resetPassword,
                              child: const Text('¿Olvidaste tu contraseña?'))),
                        if (message != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (messageSuccess ? gold : const Color(0xFFE07878)).withValues(alpha: .10),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: (messageSuccess ? gold : const Color(0xFFE07878)).withValues(alpha: .28)),
                            ),
                            child: Text(message!, style: TextStyle(color: messageSuccess ? const Color(0xFFFFE4AE) : const Color(0xFFFFB4A9), fontSize: 12, height: 1.4)),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [BoxShadow(color: gold.withValues(alpha: .22), blurRadius: 16, offset: const Offset(0, 6))],
                          ),
                          child: FilledButton(
                            onPressed: loading ? null : submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFE8C98F),
                              foregroundColor: const Color(0xFF281D12),
                              disabledBackgroundColor: gold.withValues(alpha: .45),
                              padding: const EdgeInsets.symmetric(vertical: 17),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.05),
                            ),
                            child: Text(loading ? 'UN MOMENTO...' : registering ? 'CREAR MI CUENTA' : 'INICIAR SESIÓN'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: loading ? null : () => setState(() { registering = !registering; message = null; }),
                          child: Text(registering ? 'Ya tengo cuenta · Iniciar sesión' : '¿Eres nuevo en Stylo? · Crear cuenta',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFFF0D8AA), fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.verified_user_outlined, color: gold.withValues(alpha: .68), size: 13),
                    const SizedBox(width: 7),
                    Text('UNA EXPERIENCIA STYLO · EXCLUSIVA Y PERSONAL',
                      style: TextStyle(color: muted.withValues(alpha: .75), fontSize: 8, fontWeight: FontWeight.w700, letterSpacing: .75)),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

}

class MainShell extends StatefulWidget {
  final bool preview;
  const MainShell({super.key, this.preview = false});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int selected = 0;
  bool professionalMode = false;
  Stream<List<Map<String, dynamic>>>? notificationStream;

  @override
  void initState() {
    super.initState();
    if (!widget.preview) {
      try {
        final client = Supabase.instance.client;
        professionalMode = client.auth.currentUser?.userMetadata?['active_mode'] == 'professional';
        final userId = client.auth.currentUser?.id;
        if (userId != null) {
          notificationStream = client.from('notifications').stream(primaryKey: ['id']).eq('user_id', userId);
        }
      } catch (_) {
        professionalMode = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // La exploración de barberías es una experiencia exclusiva para clientes.
    // En modo profesional, el segundo destino es la gestión de reservas.
    final pages = professionalMode
        ? <Widget>[
            const ProfessionalHomePage(),
            BookingPage(professionalMode: professionalMode),
            ProfilePage(professionalMode: professionalMode),
          ]
        : <Widget>[
            HomePage(onExplore: () => setState(() => selected = 1)),
            const ExplorePage(),
            BookingPage(professionalMode: professionalMode),
            ProfilePage(professionalMode: professionalMode),
          ];
    final destinations = professionalMode
        ? const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: 'Mi negocio',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Reservas',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Perfil',
            ),
          ]
        : const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            NavigationDestination(icon: Icon(Icons.search), label: 'Explorar'),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Reservas',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Perfil',
            ),
          ];
    return Scaffold(
      body: widget.preview ? pages[selected] : IndexedStack(index: selected, children: pages),
      floatingActionButton: widget.preview ? null : StreamBuilder<List<Map<String, dynamic>>>(
        stream: notificationStream,
        builder: (context, snapshot) {
          final unread = (snapshot.data ?? []).where((n) => n['read_at'] == null).length;
          return FloatingActionButton(
            heroTag: 'stylo_notifications',
            mini: true,
            backgroundColor: gold,
            foregroundColor: dark,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage())),
            child: Stack(clipBehavior: Clip.none, children: [
              const Icon(Icons.notifications_none_rounded),
              if (unread > 0) Positioned(
                right: -7, top: -7,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Color(0xFFB94D3D), shape: BoxShape.circle),
                  constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                  child: Text(unread > 9 ? '9+' : '$unread', textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                ),
              ),
            ]),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(13, 5, 13, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xF0342A1F),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: gold.withValues(alpha: .20)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .34), blurRadius: 22, offset: const Offset(0, 8))],
            ),
            child: Row(
              children: List.generate(destinations.length, (index) {
                final destination = destinations[index];
                final active = selected == index;
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: active,
                    label: destination.label,
                    child: InkWell(
                      onTap: () => setState(() => selected = index),
                      borderRadius: BorderRadius.circular(22),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
                        decoration: BoxDecoration(
                          gradient: active ? LinearGradient(colors: [gold.withValues(alpha: .24), gold.withValues(alpha: .08)], begin: Alignment.topCenter, end: Alignment.bottomCenter) : null,
                          borderRadius: BorderRadius.circular(21),
                          border: Border.all(color: active ? gold.withValues(alpha: .30) : Colors.transparent),
                        ),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(active ? (index == 0 && !professionalMode ? Icons.home_rounded : index == 1 && !professionalMode ? Icons.search_rounded : index == 0 && professionalMode ? Icons.storefront_rounded : index == (professionalMode ? 1 : 2) ? Icons.calendar_month_rounded : Icons.person_rounded) : destination.icon is Icon ? (destination.icon as Icon).icon : Icons.circle_outlined,
                            color: active ? gold : muted, size: 20),
                          const SizedBox(height: 4),
                          Text(destination.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: active ? gold : muted, fontSize: 9, fontWeight: active ? FontWeight.w900 : FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}


class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final Stream<List<Map<String, dynamic>>> notifications;
  @override
  void initState() {
    super.initState();
    final userId = Supabase.instance.client.auth.currentUser?.id;
    notifications = userId == null
        ? const Stream.empty()
        : Supabase.instance.client.from('notifications')
            .stream(primaryKey: ['id'])
            .eq('user_id', userId);
  }

  Future<void> markRead(String id) async {
    try {
      await Supabase.instance.client.from('notifications')
          .update({'read_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', id);
    } catch (_) {
      if (mounted) showMessage(context, 'No pudimos actualizar la notificación.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notificaciones')),
    body: StreamBuilder<List<Map<String, dynamic>>>(
      stream: notifications,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: gold));
        }
        if (snapshot.hasError) {
          return const EmptyPanel(title: 'No pudimos cargar las notificaciones', detail: 'Vuelve a intentarlo en un momento.');
        }
        final rows = [...(snapshot.data ?? [])]
          ..sort((a, b) => (b['created_at'] ?? '').toString().compareTo((a['created_at'] ?? '').toString()));
        if (rows.isEmpty) {
          return const EmptyPanel(title: 'Todo al día', detail: 'Aquí aparecerán las novedades de tus reservas y cambios de horario.');
        }
        return ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: rows.length,
          separatorBuilder: (_, __) => const SizedBox(height: 9),
          itemBuilder: (context, index) {
            final item = rows[index];
            final unread = item['read_at'] == null;
            final created = DateTime.tryParse(item['created_at']?.toString() ?? '')?.toLocal();
            final stamp = created == null ? '' : '${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')} · ${TimeOfDay.fromDateTime(created).format(context)}';
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: unread ? () => markRead(item['id'].toString()) : null,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: unread ? const Color(0xFF332C23) : paper,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: unread ? gold.withValues(alpha: .30) : Colors.white.withValues(alpha: .06)),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(item['type'] == 'booking_created' ? Icons.event_available
                    : item['type'] == 'booking_rescheduled' ? Icons.event_repeat
                    : Icons.notifications_active_outlined, color: gold),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item['title']?.toString() ?? 'Actualización', style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    Text(item['body']?.toString() ?? '', style: const TextStyle(color: muted, height: 1.35)),
                    if (stamp.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(stamp, style: const TextStyle(color: muted, fontSize: 10)),
                    ],
                  ])),
                  if (unread) const Padding(
                    padding: EdgeInsets.only(left: 8, top: 4),
                    child: CircleAvatar(radius: 4, backgroundColor: gold),
                  ),
                ]),
              ),
            );
          },
        );
      },
    ),
  );
}

class ProfessionalHomePage extends StatefulWidget {
  const ProfessionalHomePage({super.key});
  @override
  State<ProfessionalHomePage> createState() => _ProfessionalHomePageState();
}
class _ProfessionalHomePageState extends State<ProfessionalHomePage> {
  late Future<Map<String, dynamic>?> shop;
  @override
  void initState() { super.initState(); shop = loadShop(); }
  Future<Map<String, dynamic>?> loadShop() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;
    final rows = await Supabase.instance.client.from('barbershops').select().eq('owner_id', user.id).order('created_at').limit(1);
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }
  Future<void> refresh() async { setState(() => shop = loadShop()); await shop; }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: RefreshIndicator(
      onRefresh: refresh,
      child: FutureBuilder<Map<String, dynamic>?>(
        future: shop,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: gold));
          if (snapshot.hasError) return ListView(padding: const EdgeInsets.all(20), children: const [EmptyPanel(title: 'No pudimos cargar tu negocio', detail: 'Desliza hacia abajo para intentarlo de nuevo.')]);
          final currentShop = snapshot.data;
          if (currentShop == null) {
            return ListView(padding: const EdgeInsets.all(22), children: [
              Container(
                height: 210,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  image: const DecorationImage(image: NetworkImage('https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=1200&q=90'), fit: BoxFit.cover),
                ),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: .86)])),
                  alignment: Alignment.bottomLeft,
                  child: const Text('TU TALENTO\nMERECE BRILLAR.', style: TextStyle(color: Colors.white, fontSize: 26, height: 1.05, fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(height: 22),
              const Text('STYLO PARA PROFESIONALES', style: TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(height: 9),
              const Text('Haz crecer tu barbería.', style: TextStyle(color: ink, fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('Muestra tu trabajo, conecta con nuevos clientes y organiza tus citas desde un solo lugar.', style: TextStyle(color: muted, height: 1.5)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateShopPage())); if (mounted) await refresh(); },
                icon: const Icon(Icons.add_business_rounded), label: const Text('PRESENTAR MI BARBERÍA'),
              ),
            ]);
          }
          final location = [currentShop['city'], currentShop['address']].where((v) => v != null && v.toString().trim().isNotEmpty).join(' · ');
          final image = (currentShop['image_url'] ?? '').toString();
          return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 30), children: [
            Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: gold.withValues(alpha: .15), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.storefront_rounded, color: gold, size: 22)),
              const SizedBox(width: 11),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('STYLO · PRO', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                Text('Tu espacio de trabajo', style: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w900)),
              ]),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: const Color(0xFF332C23), borderRadius: BorderRadius.circular(30)), child: const Row(children: [Icon(Icons.circle, color: Color(0xFFD6B34A), size: 7), SizedBox(width: 6), Text('ACTIVO', style: TextStyle(color: Color(0xFFF3D99A), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7))])),
            ]),
            const SizedBox(height: 19),
            ClipRRect(
              borderRadius: BorderRadius.circular(27),
              child: Stack(children: [
                SizedBox(height: 220, width: double.infinity, child: image.isEmpty
                  ? Image.network('https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=1200&q=90', fit: BoxFit.cover)
                  : Image.network(image, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(color: dark, child: const Icon(Icons.storefront, color: gold, size: 48)))),
                Container(height: 220, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: .02), Colors.black.withValues(alpha: .86)]))),
                Positioned(left: 18, right: 18, bottom: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('TU NEGOCIO, TU ORGULLO', style: TextStyle(color: Color(0xFFF3D99A), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                  const SizedBox(height: 6),
                  Text(currentShop['name']?.toString() ?? 'Mi barbería', style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
                  if (location.isNotEmpty) Text(location, style: const TextStyle(color: Color(0xFFE1D4BF), fontSize: 11)),
                ])),
              ]),
            ),
            const SizedBox(height: 20),
            _ProfessionalAgendaOverview(shopId: currentShop['id'].toString()),
            const SizedBox(height: 22),
            const Text('ADMINISTRA TU NEGOCIO', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            const SizedBox(height: 5),
            const Text('Todo bajo control, sin perder tiempo.', style: TextStyle(color: ink, fontSize: 21, fontWeight: FontWeight.w900)),
            const SizedBox(height: 13),
            _ProfessionalActionTile(icon: Icons.photo_library_outlined, title: 'Galería de la barbería', detail: 'Enseña el ambiente y tu trabajo', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShopGalleryPage(shop: currentShop)))),
            _ProfessionalActionTile(icon: Icons.schedule_rounded, title: 'Horarios de atención', detail: 'Mantén tus horas al día', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OpeningHoursPage(shop: currentShop)))),
            _ProfessionalActionTile(icon: Icons.content_cut_rounded, title: 'Servicios y precios', detail: 'Presenta lo que haces mejor', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageServicesPage()))),
            _ProfessionalActionTile(icon: Icons.account_balance_outlined, title: 'Método de pago', detail: 'Configura la información para tus clientes', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessPaymentInfoPage()))),
            _ProfessionalActionTile(icon: Icons.edit_outlined, title: 'Editar información', detail: 'Actualiza los datos de tu negocio', onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateShopPage())); if (mounted) await refresh(); }),
            const SizedBox(height: 8),
            const Text('Tu agenda primero. Los detalles del negocio, siempre a mano.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11)),
          ]);
        },
      ),
    ),
  );
}


class _ProfessionalAgendaOverview extends StatefulWidget {
  final String shopId;
  const _ProfessionalAgendaOverview({required this.shopId});
  @override
  State<_ProfessionalAgendaOverview> createState() => _ProfessionalAgendaOverviewState();
}
class _ProfessionalAgendaOverviewState extends State<_ProfessionalAgendaOverview> {
  late Future<List<Map<String, dynamic>>> agenda;
  @override
  void initState() { super.initState(); agenda = load(); }
  Future<List<Map<String, dynamic>>> load() async {
    final rows = await Supabase.instance.client.from('bookings').select('id, status, starts_at, barber_services(name)')
        .eq('shop_id', widget.shopId).inFilter('status', ['pending', 'confirmed']).order('starts_at').limit(100);
    return List<Map<String, dynamic>>.from(rows);
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: agenda,
    builder: (context, snapshot) {
      final rows = snapshot.data ?? [];
      final pending = rows.where((r) => r['status'] == 'pending').length;
      final now = DateTime.now().toUtc();
      final upcoming = rows.where((r) { final d = DateTime.tryParse(r['starts_at']?.toString() ?? ''); return d != null && d.isAfter(now); }).toList();
      final next = upcoming.isEmpty ? null : upcoming.first;
      final nextDate = next == null ? null : DateTime.tryParse(next['starts_at'].toString())?.toLocal();
      return Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF332C23), Color(0xFF2A2117)]), borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withValues(alpha: .24))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: Text('TU AGENDA', style: TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5))), if (snapshot.connectionState == ConnectionState.waiting) const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: gold)) else const Icon(Icons.event_available_rounded, color: gold, size: 18)]),
          const SizedBox(height: 12),
          if (snapshot.hasError) const Text('No pudimos consultar las citas. Entra en Reservas para actualizar tu agenda.', style: TextStyle(color: muted, fontSize: 12))
          else ...[
            Row(children: [
              Expanded(child: _AgendaMetric(value: snapshot.connectionState == ConnectionState.waiting ? '—' : '$pending', label: 'Por confirmar', icon: Icons.mark_email_unread_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _AgendaMetric(value: snapshot.connectionState == ConnectionState.waiting ? '—' : '${upcoming.length}', label: 'Próximas citas', icon: Icons.schedule_rounded)),
            ]),
            const SizedBox(height: 14),
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black.withValues(alpha: .17), borderRadius: BorderRadius.circular(16)), child: Row(children: [
              const Icon(Icons.next_plan_outlined, color: gold, size: 21), const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(next == null ? 'Tu próxima cita' : (next['barber_services'] as Map<String, dynamic>?)?['name']?.toString() ?? 'Servicio reservado', style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(nextDate == null ? (snapshot.connectionState == ConnectionState.waiting ? 'Consultando agenda…' : 'No tienes citas próximas') : '${nextDate.day.toString().padLeft(2, '0')}/${nextDate.month.toString().padLeft(2, '0')} · ${TimeOfDay.fromDateTime(nextDate).format(context)}', style: const TextStyle(color: muted, fontSize: 11)),
              ])),
              if (next != null) const Icon(Icons.circle, color: Color(0xFFD6B34A), size: 8),
            ])),
          ],
          const SizedBox(height: 13),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingPage(professionalMode: true))), style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: dark, padding: const EdgeInsets.symmetric(vertical: 13)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('ABRIR AGENDA'), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 17)]))),
        ]),
      );
    },
  );
}
class _AgendaMetric extends StatelessWidget {
  final String value, label; final IconData icon;
  const _AgendaMetric({required this.value, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF403426), Color(0xFF3A3024)]), borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withValues(alpha: .20)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 15, offset: const Offset(0, 7)), BoxShadow(color: const Color(0xFFFFDFA3).withValues(alpha: .09), blurRadius: 18, spreadRadius: -4, offset: const Offset(-2, -2))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: gold, size: 17), const SizedBox(height: 8), Text(value, style: const TextStyle(color: ink, fontSize: 24, fontWeight: FontWeight.w900, decoration: TextDecoration.none)), Text(label, style: const TextStyle(color: muted, fontSize: 10, decoration: TextDecoration.none))]));
}

class _ProfessionalActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  const _ProfessionalActionTile({required this.icon, required this.title, required this.detail, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: paper,
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: gold.withValues(alpha: .12)),
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          child: Row(children: [
            Container(width: 43, height: 43, decoration: BoxDecoration(color: gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: gold, size: 21)),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(detail, style: const TextStyle(color: muted, fontSize: 10)),
            ])),
            const Icon(Icons.arrow_forward_ios_rounded, color: gold, size: 14),
          ]),
        ),
      ),
    ),
  );
}

class HomePage extends StatelessWidget {
  final VoidCallback onExplore;
  const HomePage({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        Row(children: [
          Container(
            width: 43, height: 43,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFE8B0), Color(0xFFDDBB78), Color(0xFF9A6B36)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: gold.withValues(alpha: .22), blurRadius: 18, offset: const Offset(0, 7))],
            ),
            child: const Icon(Icons.content_cut_rounded, color: Color(0xFF2A2117), size: 22),
          ),
          const SizedBox(width: 12),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('STYLO', style: TextStyle(color: ink, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 2.4)),
            Text('EL ARTE DE VERTE BIEN', style: TextStyle(color: muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1.25)),
          ]),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(color: gold.withValues(alpha: .10), borderRadius: BorderRadius.circular(30), border: Border.all(color: gold.withValues(alpha: .24))),
            child: const Row(children: [Icon(Icons.auto_awesome, color: gold, size: 13), SizedBox(width: 5), Text('CALIDAD', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8))]),
          ),
        ]),
        const SizedBox(height: 22),
        ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(children: [
            SizedBox(
              height: 370, width: double.infinity,
              child: Image.network(
                'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=1400&q=92',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(color: const Color(0xFF332C23), child: const Center(child: Icon(Icons.content_cut, color: gold, size: 70))),
              ),
            ),
            Container(
              height: 370,
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: .02), const Color(0xFF17110B).withValues(alpha: .94)]),
              ),
            ),
            Positioned(
              top: 18, left: 18,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: .36), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withValues(alpha: .24))),
                child: const Row(children: [Icon(Icons.workspace_premium_outlined, color: Color(0xFFF3D99A), size: 14), SizedBox(width: 6), Text('EXPERIENCIAS CON ESTILO', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.1))]),
              ),
            ),
            Positioned(
              left: 22, right: 22, bottom: 23,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('NO ES SOLO UN CORTE.\nES TU FORMA DE SER.', style: TextStyle(color: Color(0xFFF3D99A), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.7, height: 1.5)),
                const SizedBox(height: 9),
                const Text('Tu mejor versión\nempieza aquí.', style: TextStyle(color: Colors.white, fontSize: 35, height: 1.02, fontWeight: FontWeight.w900, letterSpacing: -.8)),
                const SizedBox(height: 10),
                const Text('Encuentra barberías con personalidad, descubre su trabajo y reserva ese momento para ti.', style: TextStyle(color: Color(0xFFE1D4BF), fontSize: 13, height: 1.5)),
                const SizedBox(height: 17),
                SizedBox(width: double.infinity, child: FilledButton(
                  onPressed: onExplore,
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD6B34A), foregroundColor: const Color(0xFF2A2117), padding: const EdgeInsets.symmetric(vertical: 17)),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('DESCUBRIR BARBERÍAS'), SizedBox(width: 9), Icon(Icons.arrow_forward_rounded, size: 18)]),
                )),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 27),
        const Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('EL DETALLE LO ES TODO', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            SizedBox(height: 5),
            Text('Encuentra tu estilo', style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.4)),
          ])),
          Icon(Icons.arrow_downward_rounded, color: gold, size: 20),
        ]),
        const SizedBox(height: 14),
        Row(children: const [
          CategoryTile(icon: Icons.content_cut_rounded, label: 'Cortes'),
          SizedBox(width: 10),
          CategoryTile(icon: Icons.face_retouching_natural, label: 'Barba'),
          SizedBox(width: 10),
          CategoryTile(icon: Icons.spa_outlined, label: 'Cuidado'),
        ]),
        const SizedBox(height: 19),
        InkWell(
          onTap: onExplore,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF352D23), Color(0xFF2A2117)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: gold.withValues(alpha: .22)),
            ),
            child: const Row(children: [
              Icon(Icons.favorite_border_rounded, color: Color(0xFFF0BD8B), size: 24),
              SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Un buen estilo se nota.', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 14)),
                SizedBox(height: 4),
                Text('Elige tu próxima experiencia Stylo.', style: TextStyle(color: muted, fontSize: 11)),
              ])),
              Icon(Icons.arrow_forward_rounded, color: gold, size: 19),
            ]),
          ),
        ),
      ],
    ),
  );
}

class CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const CategoryTile({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF332C23), Color(0xFF282119)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: gold.withValues(alpha: .16)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .16), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Column(children: [
        Container(
          width: 39, height: 39,
          decoration: BoxDecoration(color: gold.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: const Color(0xFFF3D99A), size: 21),
        ),
        const SizedBox(height: 9),
        Text(label, style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w800)),
      ]),
    ),
  );
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final search = TextEditingController();
  String query = '';
  late Future<List<Map<String, dynamic>>> shops;

  @override
  void initState() { super.initState(); shops = load(); }

  Future<List<Map<String, dynamic>>> load() async {
    final rows = await Supabase.instance.client.from('barbershops').select().eq('is_active', true).order('name');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> refresh() async { setState(() => shops = load()); await shops; }

  @override
  void dispose() { search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: RefreshIndicator(
      onRefresh: refresh,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 22, 20, 28), children: [
        const Text('EXPLORA STYLO', style: TextStyle(
          color: gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.7,
        )),
        const SizedBox(height: 9),
        const Text('Encuentra tu barbería', style: TextStyle(
          color: ink, fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -.5,
        )),
        const SizedBox(height: 6),
        const Text('Negocios y profesionales cerca de tu estilo.', style: TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 19),
        TextField(
          controller: search,
          onChanged: (v) => setState(() => query = v.toLowerCase().trim()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded, color: gold),
            hintText: 'Buscar por nombre o ciudad...',
            suffixIcon: query.isEmpty ? null : IconButton(
              tooltip: 'Limpiar búsqueda',
              onPressed: () => setState(() { query = ''; search.clear(); }),
              icon: const Icon(Icons.close_rounded, color: muted),
            ),
          ),
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: shops,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: Padding(
                padding: EdgeInsets.all(35),
                child: CircularProgressIndicator(color: gold),
              ));
            }
            if (snap.hasError) return const EmptyPanel(
              title: 'No pudimos cargar los negocios',
              detail: 'Desliza hacia abajo para volver a intentarlo.',
            );
            final list = (snap.data ?? []).where((s) =>
              (s['name'] ?? '').toString().toLowerCase().contains(query) ||
              (s['city'] ?? '').toString().toLowerCase().contains(query)
            ).toList();
            if (list.isEmpty) return EmptyPanel(
              title: query.isEmpty ? 'Aún no hay barberías registradas' : 'No hay resultados',
              detail: query.isEmpty ? 'Puedes ser uno de los primeros negocios en aparecer.' : 'Prueba otra búsqueda.',
              action: query.isEmpty ? 'REGISTRAR MI BARBERÍA' : 'LIMPIAR',
              onAction: query.isEmpty
                ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateShopPage())).then((_) => refresh())
                : () => setState(() { query = ''; search.clear(); }),
            );
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('${list.length} ${list.length == 1 ? 'BARBERÍA DISPONIBLE' : 'BARBERÍAS DISPONIBLES'}',
                  style: const TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
              ),
              ...list.map((s) => ShopCard(
                shop: s,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShopDetailsPage(shop: s))),
              )),
            ]);
          },
        ),
      ]),
    ),
  );
}

class ShopCard extends StatelessWidget {
  final Map<String, dynamic> shop;
  final VoidCallback onTap;
  const ShopCard({super.key, required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final img = (shop['image_url'] ?? '').toString();
    final location = [shop['city'], shop['address']]
      .where((v) => v != null && v.toString().isNotEmpty).join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: paper, borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withValues(alpha: .07)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(25),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: SizedBox(
                height: 148, width: double.infinity,
                child: Stack(fit: StackFit.expand, children: [
                  Image.network(
                    img.isEmpty ? 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=1200&q=88' : img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.network(
                      'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=1200&q=88',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(color: const Color(0xFF332C23), child: const Icon(Icons.content_cut, color: gold, size: 42)),
                    ),
                  ),
                  const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xC9000000), Colors.transparent], stops: [0, .78]))),
                  Positioned(left: 14, top: 13, child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: .38), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withValues(alpha: .2))),
                    child: const Row(children: [Icon(Icons.auto_awesome_rounded, color: Color(0xFFF3D99A), size: 12), SizedBox(width: 5), Text('STYLO SELECTION', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.1))]),
                  )),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 15, 16),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(shop['name']?.toString() ?? 'Barbería', style: const TextStyle(
                    color: ink, fontSize: 15, fontWeight: FontWeight.w900,
                  )),
                  const SizedBox(height: 5),
                  Row(children: [
                    const Icon(Icons.location_on_outlined, color: gold, size: 14),
                    const SizedBox(width: 4),
                    Expanded(child: Text(
                      location.isEmpty ? 'Ubicación no especificada' : location,
                      style: const TextStyle(color: muted, fontSize: 11),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    )),
                  ]),
                ])),
                const SizedBox(width: 10),
                Container(
                  width: 39, height: 39,
                  decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.arrow_forward_rounded, color: Color(0xFF2B2115), size: 19),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class ShopDetailsPage extends StatefulWidget {
  final Map<String, dynamic> shop;
  const ShopDetailsPage({super.key, required this.shop});
  @override
  State<ShopDetailsPage> createState() => _ShopDetailsPageState();
}
class _ShopDetailsPageState extends State<ShopDetailsPage> {
  late Future<List<dynamic>> data;
  @override
  void initState() { super.initState(); data = load(); }
  Future<List<dynamic>> load() async {
    final c = Supabase.instance.client, id = widget.shop['id'].toString();
    return Future.wait([
      c.from('barbers').select().eq('shop_id', id).eq('is_active', true).order('display_name'),
      c.from('barber_services').select().eq('shop_id', id).eq('is_active', true).order('name'),
    ]);
  }
  Widget buildServiceCard(Map<String, dynamic> service, List<Map<String, dynamic>> barbers) {
    final assignedBarberId = service['barber_id']?.toString();
    final eligibleBarbers = assignedBarberId == null
        ? barbers
        : barbers.where((barber) => barber['id'].toString() == assignedBarberId).toList();
    return ServiceCard(
      service: service,
      onBook: eligibleBarbers.isEmpty
          ? () => showMessage(context, 'No hay un barbero disponible para este servicio.')
          : () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => CreateBookingPage(shop: widget.shop, service: service, barbers: eligibleBarbers))),
    );
  }
  @override
  Widget build(BuildContext context) {
    final img = (widget.shop['image_url'] ?? '').toString();
    final location = [widget.shop['city'], widget.shop['country']]
        .where((v) => v != null && v.toString().trim().isNotEmpty).join(' · ');
    return Scaffold(
      appBar: AppBar(title: const Text('Barbería')),
      body: FutureBuilder<List<dynamic>>(
        future: data,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: gold));
          if (snap.hasError) return const Center(child: Text('No pudimos cargar los servicios.'));
          final barbers = List<Map<String, dynamic>>.from(snap.data![0]);
          final services = List<Map<String, dynamic>>.from(snap.data![1]);
          return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SizedBox(
                height: 250,
                child: Stack(fit: StackFit.expand, children: [
                  Image.network(
                    img.isEmpty ? 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=1400&q=92' : img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.network(
                      'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?w=1400&q=92',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(color: const Color(0xFF332C23), child: const Icon(Icons.content_cut, color: gold, size: 58)),
                    ),
                  ),
                  const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xE6000000), Color(0x08000000)], stops: [0, .85]))),
                  Positioned(left: 18, right: 18, bottom: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(30)), child: const Text('EXPERIENCIA STYLO', style: TextStyle(color: dark, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.1))),
                    const SizedBox(height: 9),
                    Text(widget.shop['name']?.toString() ?? 'Barbería', style: const TextStyle(color: Colors.white, fontSize: 27, height: 1.05, fontWeight: FontWeight.w900)),
                    if (location.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Row(children: [const Icon(Icons.location_on_outlined, color: Color(0xFFF3D99A), size: 14), const SizedBox(width: 4), Text(location, style: const TextStyle(color: Colors.white70, fontSize: 11))])),
                  ])),
                ]),
              ),
            ),
            if ((widget.shop['address'] ?? '').toString().isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 12), child: Row(children: [const Icon(Icons.place_outlined, color: gold, size: 16), const SizedBox(width: 7), Expanded(child: Text(widget.shop['address'].toString(), style: const TextStyle(color: muted, fontSize: 12)))])),
            if ((widget.shop['description'] ?? '').toString().isNotEmpty)
              Container(margin: const EdgeInsets.only(top: 17), padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF352D23), Color(0xFF2A2117)]), borderRadius: BorderRadius.circular(22), border: Border.all(color: gold.withValues(alpha: .16))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('LA ESENCIA DEL LUGAR', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                const SizedBox(height: 7),
                Text(widget.shop['description'].toString(), style: const TextStyle(color: ink, fontSize: 13, height: 1.55)),
              ])),
            ShopGalleryStrip(shopId: widget.shop['id'].toString()),
            const SizedBox(height: 25),
            Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('ELIGE TU EXPERIENCIA', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                SizedBox(height: 5),
                Text('Servicios disponibles', style: TextStyle(color: ink, fontSize: 21, fontWeight: FontWeight.w900)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: gold.withValues(alpha: .11), borderRadius: BorderRadius.circular(30)), child: Text('${services.length} opciones', style: const TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.w800))),
            ]),
            if (services.isEmpty) const EmptyPanel(title: 'Todavía no hay servicios', detail: 'Esta barbería aún no ha publicado sus servicios.'),
            for (final service in services) buildServiceCard(service, barbers),
          ]);
        },
      ),
    );
  }
}
class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service; final VoidCallback onBook;
  const ServiceCard({super.key, required this.service, required this.onBook});
  @override
  Widget build(BuildContext context) {
    final price = (service['price'] as num?)?.toStringAsFixed(2) ?? '0.00';
    final currency = service['currency']?.toString() ?? 'USD';
    final duration = service['duration_minutes']?.toString() ?? '30';
    return Container(
      margin: const EdgeInsets.only(top: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF332C23), Color(0xFF2A2117)]),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: gold.withValues(alpha: .17)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .16), blurRadius: 16, offset: const Offset(0, 7))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: gold.withValues(alpha: .14), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.content_cut_rounded, color: gold, size: 19)),
          const SizedBox(width: 11),
          Expanded(child: Text(service['name']?.toString() ?? 'Servicio', style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 16))),
          Text('$duration MIN', style: const TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8)),
        ]),
        if ((service['description'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(service['description'].toString(), style: const TextStyle(color: muted, fontSize: 11, height: 1.45))),
        const SizedBox(height: 15),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('DESDE', style: TextStyle(color: muted, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
            const SizedBox(height: 3),
            Text('$currency $price', style: const TextStyle(color: Color(0xFFF3D99A), fontSize: 18, fontWeight: FontWeight.w900)),
          ])),
          FilledButton.icon(onPressed: onBook, icon: const Icon(Icons.arrow_forward_rounded, size: 16), style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: dark, padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13)), label: const Text('RESERVAR')),
        ]),
      ]),
    );
  }
}

class CreateBookingPage extends StatefulWidget {
  final Map<String, dynamic> shop, service; final List<Map<String, dynamic>> barbers;
  const CreateBookingPage({super.key, required this.shop, required this.service, required this.barbers});
  @override
  State<CreateBookingPage> createState() => _CreateBookingPageState();
}
class _CreateBookingPageState extends State<CreateBookingPage> {
  String? barberId;
  String? selectedSlot;
  DateTime? date;
  bool loading = false, loadingPaymentInfo = true, loadingSlots = false;
  Map<String, dynamic>? paymentInfo;
  List<Map<String, dynamic>> availableSlots = [];
  int _slotRequest = 0;

  @override
  void initState() {
    super.initState();
    loadPaymentInfo();
  }

  Future<void> loadPaymentInfo() async {
    try {
      final row = await Supabase.instance.client.from('shop_payment_methods')
          .select('bank_name, phone_number, document_type, document_number, account_holder, instructions')
          .eq('shop_id', widget.shop['id']).eq('method', 'pago_movil').eq('is_enabled', true).maybeSingle();
      if (row != null) paymentInfo = Map<String, dynamic>.from(row);
    } catch (_) {}
    if (mounted) setState(() => loadingPaymentInfo = false);
  }

  String _dateParameter(DateTime value) =>
      value.year.toString().padLeft(4, '0') + '-' +
      value.month.toString().padLeft(2, '0') + '-' +
      value.day.toString().padLeft(2, '0');

  Future<void> loadAvailableSlots() async {
    final request = ++_slotRequest;
    final selectedBarber = barberId;
    final selectedDate = date;
    if (selectedBarber == null || selectedDate == null) {
      if (mounted) setState(() { availableSlots = []; selectedSlot = null; loadingSlots = false; });
      return;
    }

    setState(() {
      loadingSlots = true;
      availableSlots = [];
      selectedSlot = null;
    });
    try {
      final rows = await Supabase.instance.client.rpc(
        'get_available_booking_slots',
        params: {
          'p_shop_id': widget.shop['id'],
          'p_barber_id': selectedBarber,
          'p_service_id': widget.service['id'],
          'p_date': _dateParameter(selectedDate),
        },
      );
      if (!mounted || request != _slotRequest) return;
      setState(() {
        availableSlots = List<Map<String, dynamic>>.from(rows as List);
        loadingSlots = false;
      });
    } catch (_) {
      if (mounted && request == _slotRequest) {
        setState(() { availableSlots = []; loadingSlots = false; });
        showMessage(context, 'No pudimos consultar los horarios. Inténtalo de nuevo.');
      }
    }
  }

  Future<void> reserve() async {
    if (barberId == null || date == null || selectedSlot == null) {
      showMessage(context, 'Selecciona profesional, fecha y una hora disponible.');
      return;
    }
    final start = DateTime.parse(selectedSlot!).toUtc();
    if (!start.isAfter(DateTime.now().toUtc())) {
      showMessage(context, 'Ese horario ya pasó. Elige otro.');
      await loadAvailableSlots();
      return;
    }

    setState(() => loading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final mins = (widget.service['duration_minutes'] as num?)?.toInt() ?? 30;
      await Supabase.instance.client.from('bookings').insert({
        'customer_id': user.id,
        'shop_id': widget.shop['id'],
        'barber_id': barberId,
        'service_id': widget.service['id'],
        'starts_at': start.toIso8601String(),
        'ends_at': start.add(Duration(minutes: mins)).toIso8601String(),
        'status': 'pending',
        'price_at_booking': widget.service['price'],
        'currency': widget.service['currency'] ?? 'USD',
      });
      if (!mounted) return;
      showMessage(context, 'Solicitud enviada. Tu cita está pendiente de confirmación.');
      Navigator.pop(context);
    } on PostgrestException catch (e) {
      if (mounted) {
        showMessage(context, e.code == '23P01'
            ? 'Ese horario acaba de ocuparse. Elige otro.'
            : e.code == '23514'
                ? 'El horario o el servicio ya no está disponible. Actualiza y vuelve a elegir.'
                : 'No se pudo crear la reserva.');
        await loadAvailableSlots();
      }
    } catch (_) {
      if (mounted) showMessage(context, 'No pudimos completar la reserva.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Confirmar reserva')),
    body: ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A3125), Color(0xFF3A3024)]),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: gold.withValues(alpha: .24)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.auto_awesome_rounded, color: Color(0xFFF3D99A), size: 15),
            SizedBox(width: 7),
            Text('TU PRÓXIMA EXPERIENCIA', style: TextStyle(color: Color(0xFFF3D99A), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          ]),
          const SizedBox(height: 13),
          Text(widget.shop['name']?.toString() ?? 'Barbería', style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(widget.service['name']?.toString() ?? 'Servicio', style: const TextStyle(color: Color(0xFFE1D4BF), fontSize: 12)),
          const SizedBox(height: 13),
          Row(children: [
            const Icon(Icons.schedule_rounded, color: gold, size: 15),
            const SizedBox(width: 6),
            Text('${widget.service['duration_minutes'] ?? 30} min', style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('${widget.service['currency'] ?? 'USD'} ${(widget.service['price'] as num?)?.toStringAsFixed(2) ?? widget.service['price']}', style: const TextStyle(color: Color(0xFFF3D99A), fontSize: 17, fontWeight: FontWeight.w900)),
          ]),
        ]),
      ),
      const SizedBox(height: 20),
      const Text('ELIGE QUIÉN TE ATENDERÁ', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
      const SizedBox(height: 9),
      DropdownButtonFormField<String>(
        initialValue: barberId,
        decoration: const InputDecoration(labelText: 'Selecciona tu profesional'),
        items: widget.barbers.map((b) => DropdownMenuItem(
          value: b['id'].toString(),
          child: Text(b['display_name']?.toString() ?? 'Profesional'),
        )).toList(),
        onChanged: (v) {
          setState(() { barberId = v; selectedSlot = null; });
          loadAvailableSlots();
        },
      ),
      const SizedBox(height: 14),
      const Text('PAGO DIRECTO AL ESTABLECIMIENTO', style: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      if (loadingPaymentInfo)
        const Padding(padding: EdgeInsets.all(10), child: LinearProgressIndicator(color: gold))
      else if (paymentInfo != null)
        Container(
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Pago directo al establecimiento',
                style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 5),
            const Text('Si el negocio solicita un pago anticipado, hazlo directamente desde tu banco. Stylo no recibe ni procesa dinero.',
                style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 9),
            Text('Banco: ' + (paymentInfo!['bank_name'] ?? 'No indicado').toString(), style: const TextStyle(color: muted)),
            Text('Teléfono: ' + (paymentInfo!['phone_number'] ?? 'No indicado').toString(), style: const TextStyle(color: muted)),
            Text('Documento: ' + (paymentInfo!['document_type'] ?? '').toString() + '-' + (paymentInfo!['document_number'] ?? '').toString(), style: const TextStyle(color: muted)),
            Text('Titular: ' + (paymentInfo!['account_holder'] ?? 'No indicado').toString(), style: const TextStyle(color: muted)),
            if ((paymentInfo!['instructions'] ?? '').toString().isNotEmpty)
              Text(paymentInfo!['instructions'].toString(), style: const TextStyle(color: muted)),
          ]),
        )
      else
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text('El pago se coordina directamente con el establecimiento. Stylo no recibe ni procesa dinero.',
              style: const TextStyle(color: muted, fontSize: 12)),
        ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        onPressed: () async {
          final selected = await showDatePicker(
            context: context,
            initialDate: DateTime.now().add(const Duration(days: 1)),
            firstDate: DateUtils.dateOnly(DateTime.now()),
            lastDate: DateTime.now().add(const Duration(days: 90)),
          );
          if (selected != null) {
            setState(() { date = selected; selectedSlot = null; });
            await loadAvailableSlots();
          }
        },
        icon: const Icon(Icons.calendar_month),
        label: Text(date == null
            ? 'Elegir fecha'
            : date!.day.toString().padLeft(2, '0') + '/' +
              date!.month.toString().padLeft(2, '0') + '/' + date!.year.toString()),
      ),
      const SizedBox(height: 10),
      if (date != null && barberId != null) ...[
        if (loadingSlots)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator(color: gold)),
          )
        else if (availableSlots.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text('No hay horarios disponibles para ese día. Prueba otra fecha.',
                style: TextStyle(color: muted)),
          )
        else
          DropdownButtonFormField<String>(
            initialValue: selectedSlot,
            decoration: const InputDecoration(labelText: 'Hora local del establecimiento'),
            items: availableSlots.map((slot) => DropdownMenuItem(
              value: slot['starts_at'].toString(),
              child: Text(slot['local_time'].toString()),
            )).toList(),
            onChanged: (value) => setState(() => selectedSlot = value),
          ),
      ] else
        const Text('Elige un profesional y una fecha para ver las horas disponibles.',
            style: TextStyle(color: muted, fontSize: 12)),
      const SizedBox(height: 22),
      FilledButton(
        onPressed: loading || loadingSlots ? null : reserve,
        style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: gold),
        child: Text(loading ? 'ENVIANDO...' : 'SOLICITAR RESERVA'),
      ),
      const SizedBox(height: 8),
      const Text('Las horas se muestran según el horario local del establecimiento. El negocio debe confirmar la cita.',
          textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11)),
    ]),
  );
}


class RescheduleBookingPage extends StatefulWidget {
  final Map<String, dynamic> booking;
  const RescheduleBookingPage({super.key, required this.booking});
  @override
  State<RescheduleBookingPage> createState() => _RescheduleBookingPageState();
}
class _RescheduleBookingPageState extends State<RescheduleBookingPage> {
  Map<String, dynamic>? shop, service;
  DateTime? date;
  String? selectedSlot;
  List<Map<String, dynamic>> availableSlots = [];
  bool loadingDetails = true, loadingSlots = false, saving = false;
  String? loadError;
  int slotRequest = 0;
  @override
  void initState() {
    super.initState();
    date = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
    loadDetails();
  }
  String dateParameter(DateTime value) =>
      value.year.toString().padLeft(4, '0') + '-' +
      value.month.toString().padLeft(2, '0') + '-' +
      value.day.toString().padLeft(2, '0');
  Future<void> loadDetails() async {
    try {
      final client = Supabase.instance.client;
      final results = await Future.wait([
        client.from('barbershops').select('id, name, timezone').eq('id', widget.booking['shop_id']).single(),
        client.from('barber_services').select('id, name, duration_minutes').eq('id', widget.booking['service_id']).single(),
      ]);
      if (!mounted) return;
      setState(() {
        shop = Map<String, dynamic>.from(results[0]);
        service = Map<String, dynamic>.from(results[1]);
        loadingDetails = false;
      });
      await loadSlots();
    } catch (_) {
      if (mounted) setState(() {
        loadingDetails = false;
        loadError = 'No pudimos cargar los datos de esta cita.';
      });
    }
  }
  Future<void> loadSlots() async {
    final request = ++slotRequest;
    final selectedDate = date;
    final currentShop = shop;
    final currentService = service;
    if (selectedDate == null || currentShop == null || currentService == null) return;
    setState(() {
      loadingSlots = true;
      selectedSlot = null;
      availableSlots = [];
    });
    try {
      final rows = await Supabase.instance.client.rpc('get_available_booking_slots', params: {
        'p_shop_id': currentShop['id'],
        'p_barber_id': widget.booking['barber_id'],
        'p_service_id': currentService['id'],
        'p_date': dateParameter(selectedDate),
      });
      if (!mounted || request != slotRequest) return;
      setState(() {
        availableSlots = List<Map<String, dynamic>>.from(rows as List);
        loadingSlots = false;
      });
    } catch (_) {
      if (mounted && request == slotRequest) {
        setState(() {
          loadingSlots = false;
          availableSlots = [];
        });
        showMessage(context, 'No pudimos consultar los horarios. Inténtalo de nuevo.');
      }
    }
  }
  Future<void> saveReschedule() async {
    if (selectedSlot == null || service == null) {
      showMessage(context, 'Selecciona una nueva fecha y hora disponible.');
      return;
    }
    final start = DateTime.parse(selectedSlot!).toUtc();
    if (!start.isAfter(DateTime.now().toUtc())) {
      showMessage(context, 'Ese horario ya pasó. Elige otro.');
      await loadSlots();
      return;
    }
    setState(() => saving = true);
    try {
      await Supabase.instance.client.rpc('create_booking_change_request', params: {
        'p_booking_id': widget.booking['id'],
        'p_new_starts_at': start.toIso8601String(),
      });
      if (!mounted) return;
      showMessage(context, 'Solicitud enviada. Tu horario actual se mantiene hasta que el barbero la apruebe.');
      Navigator.pop(context, true);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      showMessage(context, e.code == '23P01'
          ? 'Ese horario acaba de ocuparse. Selecciona otro.'
          : e.code == '23514'
              ? 'Ese horario ya no está disponible o está fuera del horario de atención.'
              : 'No se pudo reprogramar la cita.');
      await loadSlots();
    } catch (_) {
      if (mounted) showMessage(context, 'No pudimos reprogramar la cita. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    if (loadingDetails) return Scaffold(appBar: AppBar(title: const Text('Reprogramar cita')),
      body: const Center(child: CircularProgressIndicator(color: gold)));
    if (loadError != null || shop == null || service == null) {
      return Scaffold(appBar: AppBar(title: const Text('Reprogramar cita')),
        body: EmptyPanel(title: 'No se pudo abrir la cita',
          detail: loadError ?? 'Revisa la conexión e inténtalo de nuevo.'));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Reprogramar cita')),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 28), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF403426), Color(0xFF2A2117)]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: gold.withValues(alpha: .24)),
            boxShadow: [BoxShadow(color: gold.withValues(alpha: .07), blurRadius: 20, offset: const Offset(0, 7))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('CAMBIA EL MOMENTO, CONSERVA TU CITA',
              style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
            const SizedBox(height: 10),
            Text(shop!['name']?.toString() ?? 'Barbería',
              style: const TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(service!['name']?.toString() ?? 'Servicio',
              style: const TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 9),
            const Text('Tu cita actual no cambiará hasta que el barbero apruebe la nueva fecha y hora.',
              style: TextStyle(color: ink, fontSize: 11, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 22),
        const Text('NUEVA FECHA', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
        const SizedBox(height: 9),
        OutlinedButton.icon(
          onPressed: saving ? null : () async {
            final today = DateUtils.dateOnly(DateTime.now());
            final picked = await showDatePicker(
              context: context,
              initialDate: date ?? today.add(const Duration(days: 1)),
              firstDate: today,
              lastDate: today.add(const Duration(days: 90)),
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: gold, onPrimary: dark, surface: const Color(0xFF3A3024))),
                child: child!,
              ),
            );
            if (picked != null && mounted) {
              setState(() { date = DateUtils.dateOnly(picked); selectedSlot = null; });
              await loadSlots();
            }
          },
          icon: const Icon(Icons.calendar_month_rounded),
          label: Text(date == null ? 'Elegir fecha' :
            date!.day.toString().padLeft(2, '0') + '/' +
            date!.month.toString().padLeft(2, '0') + '/' + date!.year.toString()),
        ),
        const SizedBox(height: 16),
        const Text('HORARIOS DISPONIBLES', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
        const SizedBox(height: 9),
        if (loadingSlots)
          const Center(child: Padding(padding: EdgeInsets.all(18),
            child: CircularProgressIndicator(color: gold)))
        else if (availableSlots.isEmpty)
          const Text('No hay horas disponibles ese día. Prueba con otra fecha.',
            style: TextStyle(color: muted, fontSize: 12))
        else
          DropdownButtonFormField<String>(
            initialValue: selectedSlot,
            decoration: const InputDecoration(labelText: 'Hora local del establecimiento'),
            items: availableSlots.map((slot) => DropdownMenuItem(
              value: slot['starts_at'].toString(),
              child: Text(slot['local_time'].toString()),
            )).toList(),
            onChanged: saving ? null : (value) => setState(() => selectedSlot = value),
          ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: saving || loadingSlots || selectedSlot == null ? null : saveReschedule,
          icon: saving ? const SizedBox(width: 17, height: 17,
            child: CircularProgressIndicator(strokeWidth: 2, color: dark))
            : const Icon(Icons.event_repeat_rounded),
          label: Text(saving ? 'ENVIANDO SOLICITUD...' : 'ENVIAR SOLICITUD AL BARBERO'),
          style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: dark,
            padding: const EdgeInsets.symmetric(vertical: 17)),
        ),
        const SizedBox(height: 9),
        const Text('El horario se valida con la agenda y la zona horaria de la barbería.',
          textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 10)),
      ]),
    );
  }
}

// Keep the customer reservation history separate from the professional work agenda.
// RLS on public.bookings remains the server-side security boundary; this filter
// determines which of the caller's authorized rows belong in the active UI mode.
List<Map<String, dynamic>> filterBookingsForMode(
  List<Map<String, dynamic>> rows, {
  required String? userId,
  required bool professionalMode,
}) {
  if (userId == null) return <Map<String, dynamic>>[];
  return rows.where((booking) {
    if (!professionalMode) return booking['customer_id']?.toString() == userId;
    final shop = booking['barbershops'] as Map<String, dynamic>?;
    final barber = booking['barbers'] as Map<String, dynamic>?;
    // A booking created by this same account as a customer belongs only
    // to its customer history, not to the professional's incoming agenda.
    final isOwnCustomerBooking = booking['customer_id']?.toString() == userId;
    final belongsToProfessional = shop?['owner_id']?.toString() == userId ||
        barber?['user_id']?.toString() == userId;
    return belongsToProfessional && !isOwnCustomerBooking;
  }).toList();
}

class BookingPage extends StatefulWidget {
  final bool professionalMode;
  const BookingPage({super.key, this.professionalMode = false});
  @override
  State<BookingPage> createState() => _BookingPageState();
}
class _BookingPageState extends State<BookingPage> {
  late Future<List<Map<String, dynamic>>> bookings;
  DateTime? selectedDay;
  String statusFilter = 'Todas';
  final Set<String> updatingBookings = <String>{};

  @override
  void initState() { super.initState(); bookings = load(); }

  Future<List<Map<String, dynamic>>> load() async {
    final rows = await Supabase.instance.client
        .from('bookings')
        .select('*, barbershops(name, owner_id), barber_services(name), barbers(display_name, user_id), booking_change_requests(*)')
        .order('starts_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> refresh() async { setState(() => bookings = load()); await bookings; }

  Future<void> respondChangeRequest(String requestId, bool approve) async {
    if (updatingBookings.contains(requestId)) return;
    setState(() => updatingBookings.add(requestId));
    try {
      await Supabase.instance.client.rpc('respond_booking_change_request', params: {
        'p_request_id': requestId,
        'p_approve': approve,
      });
      if (mounted) showMessage(context, approve
          ? 'Cambio aprobado. La cita y las notificaciones se actualizaron.'
          : 'Solicitud rechazada. La cita original se mantiene.');
      await refresh();
    } on PostgrestException catch (e) {
      if (mounted) showMessage(context, e.code == '23P01'
          ? 'Ese horario ya fue ocupado. La cita original se mantiene.'
          : 'No se pudo procesar la solicitud. Actualiza la agenda e inténtalo de nuevo.');
    } catch (_) {
      if (mounted) showMessage(context, 'No se pudo procesar la solicitud.');
    } finally {
      if (mounted) setState(() => updatingBookings.remove(requestId));
    }
  }

  Future<void> updateStatus(String id, String status) async {
    if (updatingBookings.contains(id)) return;
    setState(() => updatingBookings.add(id));
    try {
      await Supabase.instance.client.from('bookings').update({'status': status}).eq('id', id);
      if (mounted) showMessage(context, status == 'confirmed' ? 'Reserva confirmada.' : status == 'completed' ? 'Cita marcada como completada.' : 'Reserva cancelada.');
      await refresh();
    } on PostgrestException catch (e) {
      if (mounted) showMessage(context, 'No se pudo actualizar la reserva: ${e.message}');
    } catch (_) {
      if (mounted) showMessage(context, 'No se pudo actualizar la reserva.');
    } finally {
      if (mounted) setState(() => updatingBookings.remove(id));
    }
  }

  String dayLabel(DateTime date) {
    const names = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    return names[date.weekday - 1];
  }

  String monthLabel(DateTime date) {
    const months = ['ENERO', 'FEBRERO', 'MARZO', 'ABRIL', 'MAYO', 'JUNIO', 'JULIO', 'AGOSTO', 'SEPTIEMBRE', 'OCTUBRE', 'NOVIEMBRE', 'DICIEMBRE'];
    return '${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    final today = DateUtils.dateOnly(DateTime.now());
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: refresh,
        color: gold,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: bookings,
          builder: (context, snap) {
            final allRows = snap.data ?? [];
            final scopedRows = filterBookingsForMode(
              allRows,
              userId: userId,
              professionalMode: widget.professionalMode,
            );
            final visibleRows = scopedRows.where((b) {
              final date = DateTime.tryParse(b['starts_at']?.toString() ?? '')?.toLocal();
              final state = b['status']?.toString() ?? 'pending';
              final sameDay = selectedDay == null || (date != null && DateUtils.isSameDay(date, selectedDay));
              final sameStatus = statusFilter == 'Todas' ||
                  (statusFilter == 'Pendientes' && state == 'pending') ||
                  (statusFilter == 'Confirmadas' && state == 'confirmed') ||
                  (statusFilter == 'Finalizadas' && (state == 'completed' || state == 'cancelled'));
              return sameDay && sameStatus;
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(19, 18, 19, 30),
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.professionalMode ? 'STYLO · AGENDA' : 'STYLO · TU EXPERIENCIA', style: const TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 2)),
                    const SizedBox(height: 7),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFFFFE9B8), Color(0xFFD6B34A), Color(0xFF9A6B36)]).createShader(bounds),
                      child: Text(widget.professionalMode ? 'Mi agenda' : 'Mis citas', style: const TextStyle(color: Colors.white, fontSize: 34, height: 1, fontWeight: FontWeight.w900, letterSpacing: -.9, decoration: TextDecoration.none)),
                    ),
                    const SizedBox(height: 7),
                    Text(widget.professionalMode ? 'Cada detalle de tu jornada, en un solo lugar.' : 'Tus próximos momentos de estilo, siempre a mano.', style: const TextStyle(color: muted, fontSize: 11, height: 1.4)),
                  ])),
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A3125), Color(0xFF3A3024)]),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: gold.withValues(alpha: .32)),
                      boxShadow: [BoxShadow(color: gold.withValues(alpha: .10), blurRadius: 20, offset: const Offset(0, 6))],
                    ),
                    child: const Icon(Icons.calendar_month_rounded, color: gold, size: 23),
                  ),
                ]),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF332C23), Color(0xFF2A2117)]),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: gold.withValues(alpha: .22)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .20), blurRadius: 18, offset: const Offset(0, 8))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.calendar_today_rounded, color: gold, size: 15),
                      const SizedBox(width: 8),
                      Expanded(child: Text(selectedDay == null ? (widget.professionalMode ? 'AGENDA DE CLIENTES' : 'CALENDARIO DE CITAS') : monthLabel(selectedDay!), style: const TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.35, decoration: TextDecoration.none))),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDay ?? today,
                            firstDate: DateTime(today.year - 1),
                            lastDate: DateTime(today.year + 2),
                            builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: gold, onPrimary: dark, surface: paper)), child: child!),
                          );
                          if (picked != null) setState(() => selectedDay = DateUtils.dateOnly(picked));
                        },
                        style: TextButton.styleFrom(foregroundColor: ink, padding: const EdgeInsets.symmetric(horizontal: 8)),
                        child: const Text('VER FECHA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .5)),
                      ),
                    ]),
                    const SizedBox(height: 9),
                    Row(children: [
                      Expanded(child: _BookingDayTile(label: 'TODAS', number: '∞', selected: selectedDay == null, onTap: () => setState(() => selectedDay = null))),
                      for (var i = 0; i < 7; i++) ...[
                        const SizedBox(width: 5),
                        Expanded(child: _BookingDayTile(
                          label: dayLabel(today.add(Duration(days: i))),
                          number: today.add(Duration(days: i)).day.toString(),
                          selected: selectedDay != null && DateUtils.isSameDay(selectedDay, today.add(Duration(days: i))),
                          onTap: () => setState(() => selectedDay = DateUtils.dateOnly(today.add(Duration(days: i)))),
                        )),
                      ],
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      const Icon(Icons.auto_awesome_rounded, color: Color(0xFFF3D99A), size: 13),
                      const SizedBox(width: 6),
                      Expanded(child: Text(selectedDay == null ? (widget.professionalMode ? 'Revisa las citas de tus clientes o elige un día.' : 'Consulta todas tus reservas o elige un día.') : 'Mostrando citas del día seleccionado.', style: const TextStyle(color: Color(0xFFC2B5A2), fontSize: 10))),
                      if (selectedDay != null) GestureDetector(onTap: () => setState(() => selectedDay = null), child: const Text('LIMPIAR', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900))),
                    ]),
                  ]),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: Text(widget.professionalMode ? 'SOLICITUDES DE CLIENTES' : 'TU AGENDA', style: const TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -.2, decoration: TextDecoration.none))),
                  if (!snap.hasError && snap.connectionState == ConnectionState.done)
                    Text('${visibleRows.length} ${widget.professionalMode ? (visibleRows.length == 1 ? 'SOLICITUD' : 'SOLICITUDES') : (visibleRows.length == 1 ? 'CITA' : 'CITAS')}', style: const TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1, decoration: TextDecoration.none)),
                ]),
                const SizedBox(height: 11),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final label in ['Todas', 'Pendientes', 'Confirmadas', 'Finalizadas'])
                      Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: statusFilter == label,
                          onSelected: (_) => setState(() => statusFilter = label),
                          showCheckmark: false,
                          labelStyle: TextStyle(color: statusFilter == label ? dark : muted, fontSize: 10, fontWeight: FontWeight.w800, decoration: TextDecoration.none),
                          selectedColor: gold,
                          backgroundColor: const Color(0xFF3A3024),
                          side: BorderSide(color: statusFilter == label ? gold : Colors.white.withValues(alpha: .10)),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                        ),
                      ),
                  ]),
                ),
                const SizedBox(height: 9),
                if (snap.connectionState == ConnectionState.waiting && !snap.hasData)
                  const Padding(padding: EdgeInsets.all(35), child: Center(child: CircularProgressIndicator(color: gold)))
                else if (snap.hasError)
                  const EmptyPanel(title: 'No pudimos cargar las reservas', detail: 'Desliza hacia abajo para volver a intentarlo.')
                else if (scopedRows.isEmpty)
                  EmptyPanel(title: widget.professionalMode ? 'Aún no tienes solicitudes' : 'Todavía no tienes citas', detail: widget.professionalMode ? 'Las solicitudes de reserva de tus clientes aparecerán aquí para que puedas revisarlas y organizar tu jornada.' : 'Cuando reserves un servicio, aparecerá aquí.')
                else if (visibleRows.isEmpty)
                  EmptyPanel(title: 'No hay citas para este filtro', detail: 'Prueba con otro día o cambia el estado seleccionado.', action: 'VER TODAS', onAction: () => setState(() { selectedDay = null; statusFilter = 'Todas'; }))
                else
                  ...visibleRows.map((b) {
                    final shop = b['barbershops'] as Map<String, dynamic>?;
                    final service = b['barber_services'] as Map<String, dynamic>?;
                    final barber = b['barbers'] as Map<String, dynamic>?;
                    final date = DateTime.tryParse(b['starts_at']?.toString() ?? '')?.toLocal();
                    final state = b['status']?.toString() ?? 'pending';
                    final status = state == 'confirmed' ? 'CONFIRMADA' : state == 'cancelled' ? 'CANCELADA' : state == 'completed' ? 'COMPLETADA' : 'PENDIENTE';
                    final statusColor = state == 'confirmed' ? const Color(0xFFD6B34A) : state == 'cancelled' ? const Color(0xFFE58D80) : state == 'completed' ? const Color(0xFFB8A8E8) : const Color(0xFFF3D99A);
                    final isCustomer = b['customer_id'] == userId;
                    final isStaff = shop?['owner_id'] == userId || barber?['user_id'] == userId;
                    final isAssignedBarber = barber?['user_id'] == userId;
                    final changeRequests = (b['booking_change_requests'] as List? ?? [])
                        .map((r) => Map<String, dynamic>.from(r as Map)).toList();
                    final pendingChanges = changeRequests.where((r) => r['status'] == 'pending').toList();
                    final pendingChange = pendingChanges.isEmpty ? null : pendingChanges.first;
                    final day = date == null ? '--' : date.day.toString().padLeft(2, '0');
                    final month = date == null ? '---' : ['ENE','FEB','MAR','ABR','MAY','JUN','JUL','AGO','SEP','OCT','NOV','DIC'][date.month - 1];
                    final when = date == null ? 'Fecha pendiente' : '${TimeOfDay.fromDateTime(date).format(context)} · ${date.year}';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF332C23), Color(0xFF2A2117)]),
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: gold.withValues(alpha: .15)),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .16), blurRadius: 15, offset: const Offset(0, 6))],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Container(
                              width: 58, height: 64,
                              decoration: BoxDecoration(color: gold.withValues(alpha: .10), borderRadius: BorderRadius.circular(17), border: Border.all(color: gold.withValues(alpha: .22))),
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text(day, style: const TextStyle(color: ink, fontSize: 23, height: 1, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 4),
                                Text(month, style: const TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7)),
                              ]),
                            ),
                            const SizedBox(width: 13),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(shop?['name']?.toString() ?? 'Barbería', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 4),
                              Text(service?['name']?.toString() ?? 'Servicio', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFE8C98B), fontSize: 11, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 5),
                              Text('PROFESIONAL · ${barber?['display_name']?.toString() ?? 'Por asignar'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 9, letterSpacing: .3)),
                            ])),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: statusColor.withValues(alpha: .12), borderRadius: BorderRadius.circular(30), border: Border.all(color: statusColor.withValues(alpha: .35))), child: Text(status, style: TextStyle(color: statusColor, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .35))),
                          ]),
                          const SizedBox(height: 13),
                          Container(height: 1, color: Colors.white.withValues(alpha: .07)),
                          const SizedBox(height: 11),
                          Row(children: [
                            const Icon(Icons.schedule_rounded, color: gold, size: 16),
                            const SizedBox(width: 7),
                            Expanded(child: Text(when, style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w700))),
                          ]),
                          if (isAssignedBarber && pendingChange != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: gold.withValues(alpha: .08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: gold.withValues(alpha: .28)),
                              ),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                const Text('SOLICITUD DE CAMBIO PENDIENTE',
                                  style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .8)),
                                const SizedBox(height: 5),
                                Text(() {
                                  final proposed = DateTime.tryParse(pendingChange['new_starts_at']?.toString() ?? '')?.toLocal();
                                  return proposed == null ? 'Nuevo horario solicitado' :
                                    'Nuevo horario: ${proposed.day.toString().padLeft(2, '0')}/${proposed.month.toString().padLeft(2, '0')}/${proposed.year} · ${TimeOfDay.fromDateTime(proposed).format(context)}';
                                }(), style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 10),
                                Wrap(spacing: 8, runSpacing: 7, children: [
                                  _BookingAction(label: 'APROBAR', onTap: () => respondChangeRequest(pendingChange['id'].toString(), true)),
                                  _BookingAction(label: 'RECHAZAR', secondary: true, onTap: () => respondChangeRequest(pendingChange['id'].toString(), false)),
                                ]),
                              ]),
                            ),
                          ],
                          if (isCustomer && pendingChange != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text('CAMBIO SOLICITADO · PENDIENTE DE APROBACIÓN',
                                style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .5)),
                            ),
                          if ((isCustomer || isStaff) &&
                              (state == 'pending' || state == 'confirmed') &&
                              date != null && date.isAfter(DateTime.now())) ...[
                            const SizedBox(height: 12),
                            Wrap(alignment: WrapAlignment.end, spacing: 7, runSpacing: 7, children: [
                              if (isStaff && state == 'pending')
                                _BookingAction(label: 'CONFIRMAR', onTap: () => updateStatus(b['id'].toString(), 'confirmed')),
                              if (isStaff && state == 'confirmed')
                                _BookingAction(label: 'COMPLETAR', onTap: () => updateStatus(b['id'].toString(), 'completed')),
                              if (isCustomer && pendingChange == null)
                                _BookingAction(label: 'SOLICITAR CAMBIO', onTap: () async {
                                  final changed = await Navigator.push<bool>(context,
                                    MaterialPageRoute(builder: (_) => RescheduleBookingPage(booking: b)));
                                  if (changed == true && mounted) await refresh();
                                }),
                              if (state == 'pending')
                                _BookingAction(label: 'CANCELAR', secondary: true, onTap: () => updateStatus(b['id'].toString(), 'cancelled')),
                            ]),
                          ],
                        ]),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BookingDayTile extends StatelessWidget {
  final String label, number;
  final bool selected;
  final VoidCallback onTap;
  const _BookingDayTile({required this.label, required this.number, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: selected ? gold : Colors.white.withValues(alpha: .045),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? gold : Colors.white.withValues(alpha: .08))),
        child: Column(children: [
          Text(label, style: TextStyle(color: selected ? dark : muted, fontSize: 8, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(number, style: TextStyle(color: selected ? dark : ink, fontSize: 14, fontWeight: FontWeight.w900)),
        ]),
      ),
    ),
  );
}

class _BookingAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool secondary;
  const _BookingAction({required this.label, required this.onTap, this.secondary = false});
  @override
  Widget build(BuildContext context) => Material(
    color: secondary ? Colors.transparent : gold,
    borderRadius: BorderRadius.circular(30),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), border: Border.all(color: secondary ? Colors.white.withValues(alpha: .20) : gold)),
        child: Text(label, style: TextStyle(color: secondary ? muted : dark, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .35)),
      ),
    ),
  );
}

class ProfilePage extends StatefulWidget {
  final bool professionalMode;
  const ProfilePage({super.key, this.professionalMode = false});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  final name = TextEditingController(), phone = TextEditingController();
  bool loading = true, saving = false, profileSaved = false;
  @override
  void initState() { super.initState(); loadProfile(); }

  Future<void> loadProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final p = await Supabase.instance.client.from('profiles').select().eq('id', user.id).maybeSingle();
      name.text = (p?['full_name'] ?? user.userMetadata?['full_name'] ?? '').toString();
      phone.text = (p?['phone'] ?? user.userMetadata?['phone'] ?? '').toString();
      profileSaved = name.text.trim().isNotEmpty && phone.text.trim().isNotEmpty;
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> save() async {
    if (name.text.trim().length < 2 || phone.text.trim().length < 7) {
      showMessage(context, 'Completa tu nombre y un teléfono válido para continuar.');
      return;
    }
    setState(() => saving = true);
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      await Supabase.instance.client.from('profiles').upsert({'id': user.id, 'full_name': name.text.trim(), 'phone': phone.text.trim(), 'updated_at': DateTime.now().toUtc().toIso8601String()});
      if (mounted) {
        setState(() => profileSaved = true);
        showMessage(context, 'Perfil actualizado.');
      }
    } catch (_) { if (mounted) showMessage(context, 'No pudimos guardar tu perfil.'); }
    finally { if (mounted) setState(() => saving = false); }
  }

  @override
  void dispose() { name.dispose(); phone.dispose(); super.dispose(); }

  Widget sectionLabel(String eyebrow, String title) => Padding(
    padding: const EdgeInsets.only(bottom: 11, top: 22),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eyebrow, style: const TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      const SizedBox(height: 4),
      Text(title, style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: -.3)),
    ]),
  );

  Widget profileAction({required IconData icon, required String title, required String detail, required VoidCallback onTap, bool danger = false}) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    decoration: BoxDecoration(
      color: paper,
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: danger ? const Color(0xFFE07878).withValues(alpha: .20) : gold.withValues(alpha: .12)),
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(children: [
            Container(width: 43, height: 43, decoration: BoxDecoration(color: (danger ? const Color(0xFFE58D80) : gold).withValues(alpha: .12), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: danger ? const Color(0xFFE58D80) : gold, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(detail, style: const TextStyle(color: muted, fontSize: 10)),
            ])),
            Icon(Icons.arrow_forward_ios_rounded, color: danger ? const Color(0xFFE58D80) : gold, size: 13),
          ]),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? '';
    final displayName = name.text.trim().isEmpty ? 'Tu perfil Stylo' : name.text.trim();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(19, 18, 19, 32),
        children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('STYLO · IDENTIDAD', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.8)),
              SizedBox(height: 6),
              Text('Mi perfil', style: TextStyle(color: ink, fontSize: 31, height: 1, fontWeight: FontWeight.w900, letterSpacing: -.8)),
            ])),
            Container(width: 45, height: 45, decoration: BoxDecoration(color: gold.withValues(alpha: .11), borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withValues(alpha: .22))), child: const Icon(Icons.person_rounded, color: gold, size: 22)),
          ]),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A3125), Color(0xFF3A3024), Color(0xFF30251A)]),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: gold.withValues(alpha: .25)),
              boxShadow: [BoxShadow(color: gold.withValues(alpha: .08), blurRadius: 24, offset: const Offset(0, 9))],
            ),
            child: Row(children: [
              Container(
                width: 67, height: 67,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Color(0xFFF7E6A5), Color(0xFF9A6B36)]), boxShadow: [BoxShadow(color: gold.withValues(alpha: .22), blurRadius: 18)]),
                child: const Icon(Icons.person_rounded, color: Color(0xFF2A2117), size: 36),
              ),
              const SizedBox(width: 15),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('BIENVENIDO A STYLO', style: TextStyle(color: Color(0xFFF3D99A), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.25)),
                const SizedBox(height: 5),
                Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFC2B5A2), fontSize: 10)),
              ])),
            ]),
          ),
          if (!profileSaved) ...[
            sectionLabel('TUS DATOS', 'Información personal'),
            if (loading)
              const Center(child: Padding(padding: EdgeInsets.all(22), child: CircularProgressIndicator(color: gold)))
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withValues(alpha: .16))),
                child: Column(children: [
                  TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nombre completo', prefixIcon: Icon(Icons.badge_outlined, color: gold))),
                  const SizedBox(height: 12),
                  TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Teléfono', prefixIcon: Icon(Icons.phone_iphone_rounded, color: gold))),
                  const SizedBox(height: 14),
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    onPressed: saving ? null : save,
                    icon: saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: dark)) : const Icon(Icons.check_rounded, size: 18),
                    label: Text(saving ? 'GUARDANDO...' : 'GUARDAR MIS DATOS'),
                    style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: dark),
                  )),
                ]),
              ),
          ],
          if (profileSaved)
            profileAction(
              icon: Icons.edit_outlined,
              title: 'Editar mis datos',
              detail: 'Actualiza tu nombre o teléfono',
              onTap: () => setState(() => profileSaved = false),
            ),
          if (widget.professionalMode) ...[
            sectionLabel('HERRAMIENTAS', 'Tu espacio Stylo'),
            profileAction(icon: Icons.storefront_rounded, title: 'Registrar / editar barbería', detail: 'Administra la información de tu negocio', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateShopPage()))),
            profileAction(icon: Icons.content_cut_rounded, title: 'Gestionar mis servicios', detail: 'Actualiza servicios, precios y duración', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageServicesPage()))),
            profileAction(icon: Icons.account_balance_rounded, title: 'Configurar Pago Móvil', detail: 'Publica los datos de pago de tu negocio', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessPaymentInfoPage()))),
          ],
          sectionLabel('SESIÓN Y SEGURIDAD', 'Tu espacio actual'),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF332C23), Color(0xFF2A2117)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: gold.withValues(alpha: .18)),
            ),
            child: Row(children: [
              Container(
                width: 43, height: 43,
                decoration: BoxDecoration(color: gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(14)),
                child: Icon(widget.professionalMode ? Icons.storefront_rounded : Icons.person_rounded, color: gold),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.professionalMode ? 'Modo profesional activo' : 'Modo cliente activo',
                  style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                const Text('Tu experiencia queda fija durante esta sesión. Para entrar al otro espacio, cierra sesión y vuelve a iniciar eligiendo el modo.',
                  style: TextStyle(color: muted, fontSize: 10, height: 1.4)),
              ])),
            ]),
          ),
          const SizedBox(height: 19),
          profileAction(icon: Icons.logout_rounded, title: 'Cerrar sesión', detail: 'Salir de tu cuenta Stylo', danger: true, onTap: () async {
            await StyloPushNotifications.instance.unregisterCurrentDevice();
            await Supabase.instance.client.auth.signOut();
          }),
          const SizedBox(height: 10),
          const Center(child: Text('STYLO · EL ARTE DE VERTE BIEN', style: TextStyle(color: muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1.2))),
        ],
      ),
    );
  }
}

class BusinessPaymentInfoPage extends StatefulWidget {
  const BusinessPaymentInfoPage({super.key});
  @override
  State<BusinessPaymentInfoPage> createState() => _BusinessPaymentInfoPageState();
}
class _BusinessPaymentInfoPageState extends State<BusinessPaymentInfoPage> {
  final bank = TextEditingController(), phone = TextEditingController(), document = TextEditingController(), holder = TextEditingController(), instructions = TextEditingController();
  bool loading = true, saving = false, enabled = false;
  String? shopId, shopName;
  String documentType = 'V';
  @override
  void initState() { super.initState(); load(); }
  @override
  void dispose() { bank.dispose(); phone.dispose(); document.dispose(); holder.dispose(); instructions.dispose(); super.dispose(); }
  Future<void> load() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser!;
      final shops = await client.from('barbershops').select('id,name').eq('owner_id', user.id).order('created_at').limit(1);
      if (shops.isNotEmpty) {
        shopId = shops.first['id'].toString(); shopName = shops.first['name']?.toString();
        final row = await client.from('shop_payment_methods').select().eq('shop_id', shopId!).eq('method', 'pago_movil').maybeSingle();
        if (row != null) {
          enabled = row['is_enabled'] == true;
          bank.text = (row['bank_name'] ?? '').toString(); phone.text = (row['phone_number'] ?? '').toString();
          documentType = (row['document_type'] ?? 'V').toString(); document.text = (row['document_number'] ?? '').toString();
          holder.text = (row['account_holder'] ?? '').toString(); instructions.text = (row['instructions'] ?? '').toString();
        }
      }
    } catch (_) { if (mounted) showMessage(context, 'No pudimos cargar los datos de Pago Móvil.'); }
    if (mounted) setState(() => loading = false);
  }
  Future<void> save() async {
    if (shopId == null) return;
    if (enabled && [bank.text, phone.text, document.text, holder.text].any((v) => v.trim().isEmpty)) {
      showMessage(context, 'Completa banco, teléfono, documento y titular.'); return;
    }
    setState(() => saving = true);
    try {
      await Supabase.instance.client.from('shop_payment_methods').upsert({
        'shop_id': shopId, 'method': 'pago_movil', 'is_enabled': enabled,
        'bank_name': bank.text.trim(), 'phone_number': phone.text.trim(),
        'document_type': documentType, 'document_number': document.text.trim(),
        'account_holder': holder.text.trim(), 'instructions': instructions.text.trim(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'shop_id,method');
      if (mounted) showMessage(context, enabled ? 'Datos de Pago Móvil publicados.' : 'Datos de Pago Móvil desactivados.');
    } on PostgrestException catch (e) { if (mounted) showMessage(context, 'No se pudieron guardar: ${e.message}'); }
    catch (_) { if (mounted) showMessage(context, 'No se pudieron guardar los datos.'); }
    finally { if (mounted) setState(() => saving = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pago Móvil del negocio')),
    body: loading ? const Center(child: CircularProgressIndicator(color: gold)) : shopId == null
      ? const EmptyPanel(title: 'Registra primero tu establecimiento', detail: 'Después podrás publicar los datos para que tus clientes te paguen directamente.')
      : ListView(padding: const EdgeInsets.all(20), children: [
        Text(shopName ?? 'Mi establecimiento', style: const TextStyle(color: ink, fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Estos datos se mostrarán a tus clientes. El pago se realiza directamente entre el cliente y tu negocio; Stylo no recibe, guarda ni procesa dinero.', style: TextStyle(color: muted)),
        const SizedBox(height: 14),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: enabled, onChanged: (v) => setState(() => enabled = v), title: const Text('Mostrar Pago Móvil a mis clientes')),
        if (enabled) ...[
          TextField(controller: bank, decoration: const InputDecoration(labelText: 'Banco')),
          const SizedBox(height: 9), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Teléfono afiliado')),
          const SizedBox(height: 9), DropdownButtonFormField<String>(initialValue: documentType, decoration: const InputDecoration(labelText: 'Tipo de documento'), items: const [DropdownMenuItem(value: 'V', child: Text('V')), DropdownMenuItem(value: 'E', child: Text('E')), DropdownMenuItem(value: 'J', child: Text('J')), DropdownMenuItem(value: 'G', child: Text('G'))], onChanged: (v) => setState(() => documentType = v ?? 'V')),
          const SizedBox(height: 9), TextField(controller: document, decoration: const InputDecoration(labelText: 'Número de documento')),
          const SizedBox(height: 9), TextField(controller: holder, decoration: const InputDecoration(labelText: 'Titular de la cuenta')),
          const SizedBox(height: 9), TextField(controller: instructions, maxLines: 2, decoration: const InputDecoration(labelText: 'Instrucciones adicionales (opcional)')),
        ],
        const SizedBox(height: 18),
        FilledButton(onPressed: saving ? null : save, style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: gold), child: Text(saving ? 'GUARDANDO...' : 'GUARDAR DATOS')),
      ]),
  );
}

class CreateShopPage extends StatefulWidget {
  const CreateShopPage({super.key});
  @override
  State<CreateShopPage> createState() => _CreateShopPageState();
}
class _CreateShopPageState extends State<CreateShopPage> {
  static const timezoneOptions = <String, String>{
    'America/Caracas': 'Caracas · Venezuela',
    'America/New_York': 'Miami · Nueva York',
    'America/Chicago': 'Chicago',
    'America/Denver': 'Denver',
    'America/Los_Angeles': 'Los Ángeles',
    'America/Bogota': 'Bogotá',
    'America/Mexico_City': 'Ciudad de México',
    'America/Santiago': 'Santiago',
    'America/Panama': 'Panamá',
    'Europe/Madrid': 'Madrid',
  };
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), description = TextEditingController(), address = TextEditingController(), city = TextEditingController(), country = TextEditingController(), phone = TextEditingController(), image = TextEditingController();
  String timezone = 'America/Caracas';
  bool loading = false, loadingExisting = true, hasExistingShop = false;
  @override
  void initState() { super.initState(); loadExisting(); }
  Future<void> loadExisting() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final rows = await Supabase.instance.client.from('barbershops').select()
            .eq('owner_id', user.id).order('created_at').limit(1);
        if (rows.isNotEmpty) {
          hasExistingShop = true;
          final shop = rows.first;
          name.text = (shop['name'] ?? '').toString();
          description.text = (shop['description'] ?? '').toString();
          address.text = (shop['address'] ?? '').toString();
          city.text = (shop['city'] ?? '').toString();
          country.text = (shop['country'] ?? '').toString();
          timezone = (shop['timezone'] ?? 'America/Caracas').toString();
          phone.text = (shop['phone'] ?? '').toString();
          image.text = (shop['image_url'] ?? '').toString();
        }
      }
    } catch (_) { if (mounted) showMessage(context, 'No pudimos cargar los datos anteriores de tu barbería.'); }
    finally { if (mounted) setState(() => loadingExisting = false); }
  }
  @override
  void dispose() { name.dispose(); description.dispose(); address.dispose(); city.dispose(); country.dispose(); phone.dispose(); image.dispose(); super.dispose(); }
  Future<void> create() async {
    if (!form.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final client = Supabase.instance.client;
      final shopData = {
        'owner_id': user.id, 'name': name.text.trim(), 'description': description.text.trim(),
        'address': address.text.trim(), 'city': city.text.trim(), 'country': country.text.trim(),
        'timezone': timezone,
        'phone': phone.text.trim(), 'image_url': image.text.trim().isEmpty ? null : image.text.trim(),
      };
      // Reuse the owner's existing shop instead of creating duplicate listings.
      final existingShops = await client.from('barbershops').select('id')
          .eq('owner_id', user.id).order('created_at').limit(1);
      final isUpdate = existingShops.isNotEmpty;
      final shop = !isUpdate
          ? await client.from('barbershops').insert(shopData).select().single()
          : await client.from('barbershops').update(shopData)
              .eq('id', existingShops.first['id']).select().single();
      final existing = await Supabase.instance.client.from('barbers').select('id').eq('user_id', user.id).maybeSingle();
      if (existing == null) {
        await Supabase.instance.client.from('barbers').insert({'user_id': user.id, 'shop_id': shop['id'], 'display_name': name.text.trim()});
      } else {
        await Supabase.instance.client.from('barbers').update({'shop_id': shop['id'], 'display_name': name.text.trim(), 'is_active': true}).eq('user_id', user.id);
      }
      if (!mounted) return;
      showMessage(context, isUpdate ? 'Barbería actualizada.' : 'Barbería creada. Ahora agrega tus servicios.');
      if (isUpdate) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CreateServicePage(shop: shop)));
      }
    } on PostgrestException catch (e) { if (mounted) showMessage(context, 'No se pudo registrar: ${e.message}'); }
    catch (_) { if (mounted) showMessage(context, 'No se pudo registrar la barbería.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(hasExistingShop ? 'Editar mi barbería' : 'Registrar barbería')),
    body: Form(key: form, child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A3125), Color(0xFF3A3024)]),
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: gold.withValues(alpha: .28)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: gold.withValues(alpha: .17), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.storefront_rounded, color: Color(0xFFF3D99A), size: 24)),
          const SizedBox(height: 15),
          const Text('TU MARCA MERECE\nSER DESCUBIERTA', style: TextStyle(color: Colors.white, fontSize: 24, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -.4)),
          const SizedBox(height: 8),
          const Text('Crea una presencia que refleje la calidad de tu trabajo y ayude a nuevos clientes a encontrarte.', style: TextStyle(color: Color(0xFFE1D4BF), fontSize: 12, height: 1.5)),
          const SizedBox(height: 14),
          const Row(children: [Icon(Icons.auto_awesome_rounded, color: Color(0xFFF3D99A), size: 14), SizedBox(width: 6), Text('PERFIL PROFESIONAL STYLO', style: TextStyle(color: Color(0xFFF3D99A), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.1))]),
        ]),
      ),
      if (loadingExisting) const Padding(padding: EdgeInsets.only(top: 14), child: LinearProgressIndicator(color: gold)),
      const SizedBox(height: 22),
      _ShopFormSection(
        number: '01', title: 'Identidad del negocio', subtitle: 'Cuéntales quién eres y qué hace especial tu barbería.',
        children: [
          TextFormField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nombre de la barbería', prefixIcon: Icon(Icons.storefront_outlined)), validator: (v) => v == null || v.trim().length < 2 ? 'Escribe el nombre' : null),
          const SizedBox(height: 12),
          TextFormField(controller: description, textCapitalization: TextCapitalization.sentences, maxLines: 3, decoration: const InputDecoration(labelText: 'Descripción', hintText: 'Describe el ambiente, tu experiencia y tu especialidad...', alignLabelWithHint: true, prefixIcon: Icon(Icons.edit_note_rounded))),
        ],
      ),
      const SizedBox(height: 15),
      _ShopFormSection(
        number: '02', title: 'Dónde encontrarte', subtitle: 'Esta información ayudará a los clientes a ubicarte.',
        children: [
          TextFormField(controller: address, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Dirección', prefixIcon: Icon(Icons.location_on_outlined))),
          const SizedBox(height: 12),
          TextFormField(controller: city, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Ciudad', prefixIcon: Icon(Icons.location_city_outlined)), validator: (v) => v == null || v.trim().isEmpty ? 'Escribe la ciudad' : null),
          const SizedBox(height: 12),
          TextFormField(controller: country, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'País', prefixIcon: Icon(Icons.public_rounded)), validator: (v) => v == null || v.trim().isEmpty ? 'Escribe el país' : null),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: timezoneOptions.containsKey(timezone) ? timezone : 'America/Caracas',
            decoration: const InputDecoration(labelText: 'Zona horaria del negocio', prefixIcon: Icon(Icons.schedule_rounded)),
            items: timezoneOptions.entries.map((entry) => DropdownMenuItem(value: entry.key, child: Text(entry.value))).toList(),
            onChanged: (value) => setState(() => timezone = value ?? 'America/Caracas'),
          ),
        ],
      ),
      const SizedBox(height: 15),
      _ShopFormSection(
        number: '03', title: 'Contacto e imagen', subtitle: 'Dale a tu perfil una imagen que invite a conocer el local.',
        children: [
          TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Teléfono', prefixIcon: Icon(Icons.phone_outlined))),
          const SizedBox(height: 12),
          TextFormField(controller: image, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'URL de foto de portada', hintText: 'https://...', prefixIcon: Icon(Icons.image_outlined))),
          const SizedBox(height: 9),
          const Text('Consejo: utiliza una fotografía horizontal, luminosa y de buena calidad de tu propio establecimiento.', style: TextStyle(color: muted, fontSize: 10, height: 1.4)),
        ],
      ),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: loading || loadingExisting ? null : create,
        icon: loading ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: dark)) : const Icon(Icons.check_circle_outline_rounded),
        style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: dark, padding: const EdgeInsets.symmetric(vertical: 18)),
        label: Text(loading ? 'GUARDANDO...' : hasExistingShop ? 'GUARDAR CAMBIOS' : 'PUBLICAR MI BARBERÍA', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .4)),
      )),
      const SizedBox(height: 9),
      const Text('Podrás actualizar estos datos y agregar una galería de fotos cuando quieras.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 10)),
    ])),
  );
}
class _ShopFormSection extends StatelessWidget {
  final String number, title, subtitle;
  final List<Widget> children;
  const _ShopFormSection({required this.number, required this.title, required this.subtitle, required this.children});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withValues(alpha: .13))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 30, height: 30, alignment: Alignment.center, decoration: BoxDecoration(color: gold.withValues(alpha: .15), borderRadius: BorderRadius.circular(10)), child: Text(number, style: const TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.w900))),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 6),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 10, height: 1.4)),
      const SizedBox(height: 15),
      ...children,
    ]),
  );
}

class OpeningHoursPage extends StatefulWidget {
  final Map<String, dynamic> shop;
  const OpeningHoursPage({super.key, required this.shop});

  @override
  State<OpeningHoursPage> createState() => _OpeningHoursPageState();
}

class _OpeningHoursPageState extends State<OpeningHoursPage> {
  static const dayNames = [
    'Domingo', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado',
  ];
  List<Map<String, dynamic>> hours = [];
  bool loading = true, saving = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  TimeOfDay parseTime(String value) {
    final parts = value.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String toSqlTime(TimeOfDay value) =>
      value.hour.toString().padLeft(2, '0') + ':' +
      value.minute.toString().padLeft(2, '0') + ':00';

  Future<void> load() async {
    try {
      final rows = await Supabase.instance.client
          .from('shop_opening_hours')
          .select('id, weekday, is_closed, opens_at, closes_at')
          .eq('shop_id', widget.shop['id'])
          .order('weekday');
      if (!mounted) return;
      setState(() {
        hours = List<Map<String, dynamic>>.from(rows);
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
        showMessage(context, 'No pudimos cargar los horarios.');
      }
    }
  }

  void updateDay(int index, Map<String, dynamic> changes) {
    setState(() => hours[index] = {...hours[index], ...changes});
  }

  Future<void> chooseTime(int index, String field) async {
    final current = parseTime(hours[index][field].toString());
    final selected = await showTimePicker(context: context, initialTime: current);
    if (selected == null || !mounted) return;
    final openValue = field == 'opens_at'
        ? toSqlTime(selected)
        : hours[index]['opens_at'].toString();
    final closeValue = field == 'closes_at'
        ? toSqlTime(selected)
        : hours[index]['closes_at'].toString();
    final open = parseTime(openValue);
    final close = parseTime(closeValue);
    if (close.hour * 60 + close.minute <= open.hour * 60 + open.minute) {
      showMessage(context, 'La hora de cierre debe ser posterior a la apertura.');
      return;
    }
    updateDay(index, {
      (field == 'opens_at' ? 'opens_at' : 'closes_at'): toSqlTime(selected),
    });
  }

  Future<void> save() async {
    if (hours.length != 7) {
      showMessage(context, 'No se pudo cargar la semana completa. Actualiza la pantalla.');
      return;
    }
    for (final day in hours) {
      if (day['is_closed'] != true) {
        final open = parseTime(day['opens_at'].toString());
        final close = parseTime(day['closes_at'].toString());
        if (close.hour * 60 + close.minute <= open.hour * 60 + open.minute) {
          showMessage(context, 'Revisa la apertura y el cierre de cada día.');
          return;
        }
      }
    }
    setState(() => saving = true);
    try {
      for (final day in hours) {
        await Supabase.instance.client.from('shop_opening_hours').update({
          'is_closed': day['is_closed'] == true,
          'opens_at': day['opens_at'],
          'closes_at': day['closes_at'],
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }).eq('id', day['id']);
      }
      if (mounted) showMessage(context, 'Horarios guardados.');
    } on PostgrestException catch (e) {
      if (mounted) showMessage(context, 'No se pudieron guardar los horarios: ' + e.message);
    } catch (_) {
      if (mounted) showMessage(context, 'No se pudieron guardar los horarios.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Horarios de atención')),
    body: loading
        ? const Center(child: CircularProgressIndicator(color: gold))
        : ListView(padding: const EdgeInsets.all(18), children: [
            Text(widget.shop['name']?.toString() ?? 'Mi barbería',
                style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('Define cuándo pueden solicitar citas. Solo el dueño puede cambiar estos horarios.',
                style: TextStyle(color: muted)),
            const SizedBox(height: 16),
            if (hours.length != 7)
              const EmptyPanel(title: 'Horarios incompletos', detail: 'No se pudo cargar la configuración semanal. Vuelve a intentarlo.'),
            for (var i = 0; i < hours.length; i++)
              Card(
                color: paper,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(
                        dayNames[(hours[i]['weekday'] as num).toInt()],
                        style: const TextStyle(color: ink, fontWeight: FontWeight.w800),
                      )),
                      const Text('Cerrado', style: TextStyle(color: muted, fontSize: 12)),
                      Switch(
                        value: hours[i]['is_closed'] == true,
                        activeThumbColor: gold,
                        onChanged: saving ? null : (value) => updateDay(i, {'is_closed': value}),
                      ),
                    ]),
                    if (hours[i]['is_closed'] != true)
                      Row(children: [
                        Expanded(child: OutlinedButton.icon(
                          onPressed: saving ? null : () => chooseTime(i, 'opens_at'),
                          icon: const Icon(Icons.wb_sunny_outlined, size: 17),
                          label: Text(parseTime(hours[i]['opens_at'].toString()).format(context)),
                        )),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('a', style: TextStyle(color: muted)),
                        ),
                        Expanded(child: OutlinedButton.icon(
                          onPressed: saving ? null : () => chooseTime(i, 'closes_at'),
                          icon: const Icon(Icons.nights_stay_outlined, size: 17),
                          label: Text(parseTime(hours[i]['closes_at'].toString()).format(context)),
                        )),
                      ]),
                  ]),
                ),
              ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: saving || loading || hours.length != 7 ? null : save,
              style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: gold),
              child: Text(saving ? 'GUARDANDO...' : 'GUARDAR HORARIOS'),
            ),
          ]),
  );
}

class CreateServicePage extends StatefulWidget {
  final Map<String, dynamic> shop;
  final Map<String, dynamic>? service;
  const CreateServicePage({super.key, required this.shop, this.service});
  @override
  State<CreateServicePage> createState() => _CreateServicePageState();
}
class _CreateServicePageState extends State<CreateServicePage> {
  final name = TextEditingController(), description = TextEditingController(), price = TextEditingController(), duration = TextEditingController(text: '30');
  String currency = 'USD'; bool loading = false;
  @override
  void initState() {
    super.initState();
    final service = widget.service;
    if (service != null) {
      name.text = (service['name'] ?? '').toString();
      description.text = (service['description'] ?? '').toString();
      price.text = (service['price'] ?? '').toString();
      duration.text = (service['duration_minutes'] ?? 30).toString();
      currency = (service['currency'] ?? 'USD').toString();
    }
  }
  @override
  void dispose() { name.dispose(); description.dispose(); price.dispose(); duration.dispose(); super.dispose(); }
  Future<void> save() async {
    final amount = double.tryParse(price.text.replaceAll(',', '.')), minutes = int.tryParse(duration.text);
    if (name.text.trim().length < 2 || amount == null || amount < 0 || minutes == null || minutes < 5 || minutes > 480) { showMessage(context, 'Revisa nombre, precio y duración (5 a 480 minutos).'); return; }
    setState(() => loading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      // Los dueños pueden publicar servicios generales aunque no trabajen como barberos.
      // Si la cuenta también tiene perfil de barbero, el servicio queda asignado a esa persona.
      final barber = await Supabase.instance.client.from('barbers').select('id').eq('user_id', user.id).maybeSingle();
      final serviceData = {
        'shop_id': widget.shop['id'], 'barber_id': barber?['id'], 'name': name.text.trim(),
        'description': description.text.trim(), 'price': amount, 'currency': currency, 'duration_minutes': minutes,
      };
      if (widget.service == null) {
        await Supabase.instance.client.from('barber_services').insert(serviceData);
      } else {
        await Supabase.instance.client.from('barber_services').update(serviceData).eq('id', widget.service!['id']);
      }
      if (mounted) {
        if (widget.service == null) {
          name.clear(); description.clear(); price.clear(); duration.text = '30';
          showMessage(context, 'Servicio agregado. Puedes agregar otro.');
        } else {
          showMessage(context, 'Servicio actualizado.');
          Navigator.pop(context, true);
        }
      }
    } on PostgrestException catch (e) { if (mounted) showMessage(context, 'No se pudo guardar: ${e.message}'); }
    catch (_) { if (mounted) showMessage(context, 'No se pudo guardar el servicio.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.service == null ? 'Agregar servicios' : 'Editar servicio')), body: ListView(padding: const EdgeInsets.all(20), children: [
    Text(widget.shop['name']?.toString() ?? 'Tu barbería', style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w900)),
    const SizedBox(height: 6), const Text('Publica los servicios que pueden reservar tus clientes.', style: TextStyle(color: muted)),
    const SizedBox(height: 18), TextField(controller: name, decoration: const InputDecoration(labelText: 'Nombre del servicio')),
    const SizedBox(height: 10), TextField(controller: description, maxLines: 2, decoration: const InputDecoration(labelText: 'Descripción')),
    const SizedBox(height: 10), TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Precio')),
    const SizedBox(height: 10), DropdownButtonFormField<String>(initialValue: currency, decoration: const InputDecoration(labelText: 'Moneda'), items: const [DropdownMenuItem(value: 'USD', child: Text('USD · Dólares')), DropdownMenuItem(value: 'VES', child: Text('VES · Bolívares'))], onChanged: (v) => setState(() => currency = v ?? 'USD')),
    const SizedBox(height: 10), TextField(controller: duration, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Duración en minutos')),
    const SizedBox(height: 18), FilledButton(onPressed: loading ? null : save, style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: gold), child: Text(loading ? 'GUARDANDO...' : widget.service == null ? 'AGREGAR SERVICIO' : 'GUARDAR CAMBIOS')),
    const SizedBox(height: 8), OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('TERMINAR')),
  ]));
}

class ManageServicesPage extends StatefulWidget {
  const ManageServicesPage({super.key});
  @override
  State<ManageServicesPage> createState() => _ManageServicesPageState();
}
class _ManageServicesPageState extends State<ManageServicesPage> {
  late Future<List<Map<String, dynamic>>> services;
  Map<String, dynamic>? shop;
  @override
  void initState() { super.initState(); services = load(); }
  Future<List<Map<String, dynamic>>> load() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser!;
    final owned = await client.from('barbershops').select().eq('owner_id', user.id).order('created_at').limit(1);
    if (owned.isNotEmpty) {
      shop = Map<String, dynamic>.from(owned.first);
      final rows = await client.from('barber_services').select().eq('shop_id', shop!['id']).order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    }
    final barber = await client.from('barbers').select('id, shop_id').eq('user_id', user.id).maybeSingle();
    if (barber == null || barber['shop_id'] == null) return [];
    final shopRow = await client.from('barbershops').select().eq('id', barber['shop_id']).maybeSingle();
    shop = shopRow == null ? null : Map<String, dynamic>.from(shopRow);
    final rows = await client.from('barber_services').select().eq('barber_id', barber['id']).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }
  Future<void> refresh() async { setState(() => services = load()); await services; }
  Future<void> toggle(Map<String, dynamic> service) async {
    try {
      await Supabase.instance.client.from('barber_services').update({'is_active': !(service['is_active'] == true)}).eq('id', service['id']);
      if (mounted) showMessage(context, service['is_active'] == true ? 'Servicio ocultado.' : 'Servicio publicado.');
      await refresh();
    } on PostgrestException catch (e) { if (mounted) showMessage(context, 'No se pudo actualizar: ${e.message}'); }
    catch (_) { if (mounted) showMessage(context, 'No se pudo actualizar el servicio.'); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mis servicios')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        await services;
        if (!context.mounted) return;
        final currentShop = shop;
        if (currentShop == null) { showMessage(context, 'Primero registra tu barbería.'); return; }
        await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateServicePage(shop: currentShop)));
        if (!context.mounted) return;
        await refresh();
      },
      backgroundColor: gold, foregroundColor: dark,
      icon: const Icon(Icons.add), label: const Text('AGREGAR'),
    ),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: services,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: gold));
        if (snap.hasError) return const Center(child: Text('No pudimos cargar tus servicios.'));
        final rows = snap.data ?? [];
        if (rows.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(24), child: EmptyPanel(title: 'Aún no tienes servicios', detail: 'Agrega tus cortes, barba y otros servicios para que puedan reservarlos.')));
        return RefreshIndicator(onRefresh: refresh, child: ListView(padding: const EdgeInsets.all(18), children: [
          for (final service in rows)
            Card(color: paper, child: ListTile(
              title: Text(service['name']?.toString() ?? 'Servicio', style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
              subtitle: Text('${service['currency'] ?? 'USD'} ${(service['price'] as num?)?.toStringAsFixed(2) ?? '0.00'} · ${service['duration_minutes'] ?? 30} min',
                style: const TextStyle(color: muted)),
              onTap: shop == null ? null : () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateServicePage(shop: shop!, service: service)));
                if (!context.mounted) return;
                await refresh();
              },
              trailing: Switch(value: service['is_active'] == true, activeThumbColor: gold, onChanged: (_) => toggle(service)),
            )),
        ]));
      },
    ),
  );
}


class ShopGalleryStrip extends StatefulWidget {
  final String shopId;
  const ShopGalleryStrip({super.key, required this.shopId});
  @override
  State<ShopGalleryStrip> createState() => _ShopGalleryStripState();
}
class _ShopGalleryStripState extends State<ShopGalleryStrip> {
  late Future<List<Map<String, dynamic>>> photos;
  @override
  void initState() { super.initState(); photos = loadPhotos(); }
  Future<List<Map<String, dynamic>>> loadPhotos() async {
    final rows = await Supabase.instance.client.from('shop_photos')
        .select('id, storage_path, sort_order').eq('shop_id', widget.shopId)
        .order('sort_order').order('created_at');
    return List<Map<String, dynamic>>.from(rows);
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: photos,
    builder: (context, snapshot) {
      final rows = snapshot.data ?? [];
      if (rows.isEmpty) return const SizedBox.shrink();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 22),
        const Text('Fotos de la barbería', style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        SizedBox(height: 164, child: ListView.separated(
          scrollDirection: Axis.horizontal, itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(width: 11),
          itemBuilder: (context, index) {
            final url = Supabase.instance.client.storage.from('shop-gallery').getPublicUrl(rows[index]['storage_path'].toString());
            return ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.network(url, width: 230, height: 164, fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(width: 230, height: 164, color: dark, child: const Icon(Icons.photo_outlined, color: muted))));
          },
        )),
      ]);
    },
  );
}

class ShopGalleryPage extends StatefulWidget {
  final Map<String, dynamic> shop;
  const ShopGalleryPage({super.key, required this.shop});
  @override
  State<ShopGalleryPage> createState() => _ShopGalleryPageState();
}
class _ShopGalleryPageState extends State<ShopGalleryPage> {
  final picker = ImagePicker();
  List<Map<String, dynamic>> photos = [];
  bool loading = true, uploading = false;
  String? error;
  @override
  void initState() { super.initState(); loadPhotos(); }

  Future<void> loadPhotos() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) throw Exception('Inicia sesión para administrar tus fotos.');
      final owned = await client.from('barbershops').select('id')
          .eq('id', widget.shop['id']).eq('owner_id', user.id).maybeSingle();
      if (owned == null) throw Exception('Solo el dueño puede administrar esta galería.');
      final rows = await client.from('shop_photos').select('id, storage_path, sort_order, created_at')
          .eq('shop_id', widget.shop['id']).order('sort_order').order('created_at');
      if (!mounted) return;
      setState(() { photos = List<Map<String, dynamic>>.from(rows); loading = false; error = null; });
    } catch (e) {
      if (!mounted) return;
      setState(() { loading = false; error = e.toString(); });
    }
  }

  Future<void> addPhotos() async {
    if (uploading) return;
    try {
      final selected = await picker.pickMultiImage(imageQuality: 85, maxWidth: 2000, maxHeight: 2000);
      if (selected.isEmpty || !mounted) return;
      setState(() => uploading = true);
      final client = Supabase.instance.client;
      final user = client.auth.currentUser!;
      for (var i = 0; i < selected.length; i++) {
        final file = selected[i];
        final rawExtension = file.name.split('.').last.toLowerCase();
        final extension = ['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(rawExtension) ? rawExtension : 'jpg';
        final contentType = switch (extension) {
          'png' => 'image/png', 'webp' => 'image/webp', 'heic' => 'image/heic', _ => 'image/jpeg',
        };
        final path = '${widget.shop['id']}/${user.id}_${DateTime.now().microsecondsSinceEpoch}_$i.$extension';
        await client.storage.from('shop-gallery').uploadBinary(path, await file.readAsBytes(),
          fileOptions: FileOptions(contentType: contentType));
        await client.from('shop_photos').insert({
          'shop_id': widget.shop['id'], 'storage_path': path, 'sort_order': photos.length + i,
        });
      }
      if (mounted) showMessage(context, selected.length == 1 ? 'Foto agregada.' : 'Fotos agregadas.');
      await loadPhotos();
    } catch (_) {
      if (mounted) showMessage(context, 'No se pudieron subir las fotos. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  Future<void> deletePhoto(Map<String, dynamic> photo) async {
    try {
      final client = Supabase.instance.client;
      final path = photo['storage_path'].toString();
      await client.storage.from('shop-gallery').remove([path]);
      await client.from('shop_photos').delete().eq('id', photo['id']);
      if (mounted) {
        setState(() => photos.removeWhere((item) => item['id'] == photo['id']));
        showMessage(context, 'Foto eliminada.');
      }
    } catch (_) {
      if (mounted) showMessage(context, 'No se pudo eliminar la foto.');
    }
  }

  Future<void> reorderPhotos(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    setState(() { final item = photos.removeAt(oldIndex); photos.insert(newIndex, item); });
    try {
      for (var i = 0; i < photos.length; i++) {
        await Supabase.instance.client.from('shop_photos').update({'sort_order': i}).eq('id', photos[i]['id']);
      }
    } catch (_) {
      if (mounted) showMessage(context, 'No se pudo guardar el nuevo orden.');
      await loadPhotos();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Fotos de mi barbería')),
    body: loading ? const Center(child: CircularProgressIndicator(color: gold))
      : error != null ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center)))
      : ListView(padding: const EdgeInsets.all(20), children: [
        Text(widget.shop['name']?.toString() ?? 'Mi barbería', style: const TextStyle(color: ink, fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text('Comparte la entrada, el local, el ambiente y tus trabajos. Solo tú puedes administrar estas fotos.', style: TextStyle(color: muted)),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: uploading ? null : addPhotos,
          icon: uploading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: dark)) : const Icon(Icons.add_photo_alternate_outlined),
          label: Text(uploading ? 'SUBIENDO FOTOS...' : 'AGREGAR FOTOS'),
        ),
        const SizedBox(height: 18),
        if (photos.isEmpty) const EmptyPanel(title: 'Tu galería está vacía', detail: 'Agrega fotos para que los clientes conozcan tu barbería antes de reservar.'),
        if (photos.isNotEmpty) ...[
          const Text('Mantén presionada una foto para cambiar su orden.', style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 10),
          ReorderableListView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), buildDefaultDragHandles: false,
            itemCount: photos.length, onReorder: reorderPhotos,
            itemBuilder: (context, index) {
              final photo = photos[index];
              final url = Supabase.instance.client.storage.from('shop-gallery').getPublicUrl(photo['storage_path'].toString());
              return Card(key: ValueKey(photo['id']), color: paper, child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                leading: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(url, width: 76, height: 68, fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(width: 76, height: 68, color: dark, child: const Icon(Icons.photo_outlined, color: muted)))),
                title: Text('Foto ${index + 1}', style: const TextStyle(color: ink, fontWeight: FontWeight.w700)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(tooltip: 'Eliminar foto', onPressed: () => deletePhoto(photo), icon: const Icon(Icons.delete_outline, color: muted)),
                  ReorderableDragStartListener(index: index, child: const Padding(padding: EdgeInsets.all(10), child: Icon(Icons.drag_handle_rounded, color: gold))),
                ]),
              ));
            },
          ),
        ],
      ]),
  );
}

class EmptyPanel extends StatelessWidget {
  final String title, detail; final String? action; final VoidCallback? onAction;
  const EmptyPanel({super.key, required this.title, required this.detail, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withValues(alpha: .18))), child: Column(children: [
    const Icon(Icons.content_cut, color: gold, size: 34), const SizedBox(height: 10),
    Text(title, textAlign: TextAlign.center, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 16)),
    const SizedBox(height: 6), Text(detail, textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 12)),
    if (action != null && onAction != null) ...[const SizedBox(height: 12), FilledButton(onPressed: onAction, style: FilledButton.styleFrom(backgroundColor: dark, foregroundColor: gold), child: Text(action!))],
  ]));
}
void showMessage(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      backgroundColor: const Color(0xFF3A3024),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: gold.withValues(alpha: .24)),
      ),
    ));
}
