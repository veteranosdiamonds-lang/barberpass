import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  if (supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
  }

  runApp(const BarberPass());
}

const ink = Color(0xFF171512);
const cream = Color(0xFFF5F0E8);
const paper = Color(0xFFFFFCF7);
const gold = Color(0xFFC69A58);
const muted = Color(0xFF81796E);

class BarberPass extends StatelessWidget {
  const BarberPass({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BARBERPASS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.light,
          surface: paper,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: ink,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: paper,
          indicatorColor: gold.withValues(alpha: .18),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selected = 0;

  void goTo(int index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onExplore: () => goTo(1)),
      const ExplorePage(),
      const BookingPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: selected, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Reservas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final VoidCallback onExplore;
  const HomePage({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.content_cut, color: gold, size: 23),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BARBERPASS',
                    style: TextStyle(
                      color: ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    'EL ARTE DE VERTE BIEN',
                    style: TextStyle(
                      color: muted,
                      fontSize: 9,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: () {},
                style: IconButton.styleFrom(
                  backgroundColor: paper,
                  foregroundColor: ink,
                ),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          const SizedBox(height: 25),
          ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(
              children: [
                SizedBox(
                  height: 270,
                  width: double.infinity,
                  child: Image.network(
                    'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=1200&q=85',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: ink,
                      child: const Center(
                        child: Icon(Icons.content_cut, color: gold, size: 70),
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 270,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: .12),
                        Colors.black.withValues(alpha: .82),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 22,
                  right: 22,
                  bottom: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: gold,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'TU ESTILO, TU MOMENTO',
                          style: TextStyle(
                            color: ink,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'TU PRÓXIMO CORTE\nCOMIENZA AQUÍ.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 29,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Encuentra tu estilo. Reserva con los mejores.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 15),
                      FilledButton(
                        onPressed: onExplore,
                        style: FilledButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: ink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 19,
                            vertical: 13,
                          ),
                        ),
                        child: const Text(
                          'EXPLORAR BARBERÍAS',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: .5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const SectionHeading(
            title: 'Encuentra tu experiencia',
            subtitle: 'Todo lo que necesitas para verte impecable.',
          ),
          const SizedBox(height: 15),
          const Row(
            children: [
              CategoryTile(icon: Icons.content_cut, label: 'Cortes'),
              SizedBox(width: 10),
              CategoryTile(icon: Icons.face_retouching_natural, label: 'Barba'),
              SizedBox(width: 10),
              CategoryTile(icon: Icons.spa_outlined, label: 'Cuidado'),
            ],
          ),
          const SizedBox(height: 28),
          const SectionHeading(
            title: 'Barberías destacadas',
            subtitle: 'Lugares que elevan tu estilo.',
          ),
          const SizedBox(height: 15),
          const BarberCard(
            name: 'The Golden Barber',
            detail: 'Clásico · Moderno · Premium',
            rating: '4.9',
            image:
                'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?w=700&q=80',
          ),
          const BarberCard(
            name: 'Black Diamond Studio',
            detail: 'Especialistas en fades',
            rating: '4.8',
            image:
                'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=700&q=80',
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onExplore,
            style: OutlinedButton.styleFrom(
              foregroundColor: ink,
              side: const BorderSide(color: gold),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('VER TODAS LAS BARBERÍAS'),
          ),
        ],
      ),
    );
  }
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String query = '';

  final shops = const [
    BarberInfo(
      name: 'The Golden Barber',
      detail: 'Clásico · Moderno · Premium',
      rating: '4.9',
      image:
          'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=700&q=80',
    ),
    BarberInfo(
      name: 'Black Diamond Studio',
      detail: 'Especialistas en fades',
      rating: '4.8',
      image:
          'https://images.unsplash.com/photo-1621605815971-fbc98d665033?w=700&q=80',
    ),
    BarberInfo(
      name: 'Urban Cuts',
      detail: 'Estilo urbano y contemporáneo',
      rating: '4.7',
      image:
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?w=700&q=80',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = shops
        .where((shop) => shop.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Descubre tu barbería',
            style: TextStyle(
              color: ink,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Encuentra profesionales cerca de ti.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              hintText: 'Buscar barberías...',
              prefixIcon: const Icon(Icons.search, color: gold),
              filled: true,
              fillColor: paper,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          for (final shop in filtered)
            BarberCard(
              name: shop.name,
              detail: shop.detail,
              rating: shop.rating,
              image: shop.image,
            ),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                'No encontramos resultados. Prueba con otro nombre.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
            ),
        ],
      ),
    );
  }
}

class BookingPage extends StatelessWidget {
  const BookingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: .16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: ink,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tus próximas citas',
                style: TextStyle(
                  color: ink,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Aquí aparecerán tus reservas y podrás tener tus citas siempre organizadas.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            'Mi perfil',
            style: TextStyle(
              color: ink,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 25),
          Center(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: gold,
                shape: BoxShape.circle,
              ),
              child: const CircleAvatar(
                radius: 43,
                backgroundColor: ink,
                child: Icon(Icons.person, color: gold, size: 43),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Bienvenido a BARBERPASS',
              style: TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 25),
          const ProfileOption(
            icon: Icons.person_outline,
            title: 'Datos personales',
          ),
          const ProfileOption(icon: Icons.history, title: 'Historial de citas'),
          const ProfileOption(
            icon: Icons.notifications_outlined,
            title: 'Notificaciones',
          ),
          const ProfileOption(
            icon: Icons.settings_outlined,
            title: 'Configuración',
          ),
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const SectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    );
  }
}

class CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const CategoryTile({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: gold.withValues(alpha: .2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: gold, size: 27),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BarberInfo {
  final String name;
  final String detail;
  final String rating;
  final String image;

  const BarberInfo({
    required this.name,
    required this.detail,
    required this.rating,
    required this.image,
  });
}

class BarberCard extends StatelessWidget {
  final String name;
  final String detail;
  final String rating;
  final String image;

  const BarberCard({
    super.key,
    required this.name,
    required this.detail,
    required this.rating,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: gold.withValues(alpha: .16)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          SizedBox(
            width: 104,
            height: 112,
            child: Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: ink,
                child: const Icon(Icons.content_cut, color: gold, size: 34),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: gold, size: 17),
                      const SizedBox(width: 3),
                      Text(
                        rating,
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'VER PERFIL',
                        style: TextStyle(
                          color: gold,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .7,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}

class ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;

  const ProfileOption({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: paper,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: Icon(icon, color: gold),
        title: Text(
          title,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: muted),
      ),
    );
  }
}
