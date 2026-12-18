// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const BarberPass());

const gold = Color(0xFFD6A85F);
const dark = Color(0xFF101114);
const panel = Color(0xFF202126);

class BarberPass extends StatelessWidget {
  const BarberPass({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BARBERPASS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const Welcome(),
    );
  }
}

class Welcome extends StatelessWidget {
  const Welcome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.content_cut,
                  color: Colors.black,
                  size: 42,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'BARBERPASS',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'TU PRÓXIMO CORTE COMIENZA AQUÍ.',
                style: TextStyle(
                  color: gold,
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 55),
              const Text(
                'Bienvenido',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 9),
              const Text(
                '¿Cómo quieres utilizar BARBERPASS?',
                style: TextStyle(color: Colors.white60, fontSize: 15),
              ),
              const SizedBox(height: 25),
              RoleButton(
                icon: Icons.person_outline,
                title: 'SOY CLIENTE',
                subtitle: 'Encuentra barberías y reserva tu cita.',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Dashboard(isBarber: false),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              RoleButton(
                icon: Icons.storefront_outlined,
                title: 'SOY BARBERO',
                subtitle: 'Administra tu negocio y tus reservas.',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Dashboard(isBarber: true),
                  ),
                ),
              ),
              const Spacer(),
              const Center(
                child: Text(
                  'BARBERPASS  •  VERSIÓN 0.1',
                  style: TextStyle(color: Colors.white30, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoleButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const RoleButton({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: panel,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              Icon(icon, color: gold, size: 34),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: gold),
            ],
          ),
        ),
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  final bool isBarber;
  const Dashboard({super.key, required this.isBarber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BARBERPASS',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),
            Text(
              isBarber ? 'Tu negocio comienza aquí' : 'Encuentra tu barbería',
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              isBarber
                  ? 'Prepara tu perfil y organiza tus próximas citas.'
                  : 'Descubre servicios y encuentra tu próximo corte.',
              style: const TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold.withValues(alpha: 0.35)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.content_cut, color: gold, size: 42),
                  const SizedBox(height: 15),
                  Text(
                    isBarber ? 'Panel del barbero' : 'Explorar barberías',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Estamos preparando esta sección para conectar '
                    'clientes y barberías.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
