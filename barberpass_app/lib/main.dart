import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:material_ui/material_ui.dart';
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
  String search = '';

  final pages = const [
    HomePage(),
    ExplorePage(),
    BookingPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selected,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: gold.withValues(alpha: 0.2),
        selectedIndex: selected,
        onDestinationSelected: (value) {
          setState(() => selected = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: gold),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Reservas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Row(
            children: [
              const Icon(Icons.content_cut, color: gold, size: 30),
              const SizedBox(width: 10),
              const Text(
                'BARBERPASS',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            'TU PRÓXIMO CORTE\nCOMIENZA AQUÍ.',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Descubre barberías y reserva tu próximo estilo.',
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: gold.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TU ESTILO, TU MOMENTO',
                  style: TextStyle(color: gold, letterSpacing: 1),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Encuentra al barbero perfecto.',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {},
                  child: const Text('EXPLORAR BARBERÍAS'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const SectionTitle(title: 'Categorías'),
          const SizedBox(height: 15),
          const Row(
            children: [
              CategoryItem(icon: Icons.content_cut, label: 'Cortes'),
              CategoryItem(icon: Icons.face, label: 'Barba'),
              CategoryItem(icon: Icons.spa, label: 'Cuidado'),
            ],
          ),
          const SizedBox(height: 30),
          const SectionTitle(title: 'Barberías destacadas'),
          const SizedBox(height: 15),
          const BarberCard(
            name: 'The Golden Barber',
            detail: 'Cortes clásicos y modernos',
            rating: '4.9',
          ),
          const BarberCard(
            name: 'Black Diamond Studio',
            detail: 'Estilo y personalidad',
            rating: '4.8',
          ),
        ],
      ),
    );
  }
}

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            'Explorar',
            style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextField(
            decoration: InputDecoration(
              hintText: 'Buscar barberías o barberos',
              prefixIcon: const Icon(Icons.search, color: gold),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 25),
          const BarberCard(
            name: 'The Golden Barber',
            detail: 'Corte, barba y tratamientos',
            rating: '4.9',
          ),
          const BarberCard(
            name: 'Black Diamond Studio',
            detail: 'Especialistas en fades',
            rating: '4.8',
          ),
          const BarberCard(
            name: 'Urban Cuts',
            detail: 'Estilo urbano',
            rating: '4.7',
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
    return const SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_month, color: gold, size: 65),
              SizedBox(height: 20),
              Text(
                'Mis reservas',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                'Aquí podrás consultar tus citas y próximas reservas.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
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
        children: const [
          Text(
            'Mi perfil',
            style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 30),
          CircleAvatar(
            radius: 42,
            backgroundColor: panel,
            child: Icon(Icons.person, color: gold, size: 45),
          ),
          SizedBox(height: 15),
          Center(
            child: Text(
              'Usuario BARBERPASS',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 30),
          ProfileOption(icon: Icons.person_outline, title: 'Datos personales'),
          ProfileOption(icon: Icons.history, title: 'Historial'),
          ProfileOption(icon: Icons.notifications_outlined, title: 'Notificaciones'),
          ProfileOption(icon: Icons.settings_outlined, title: 'Configuración'),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
    );
  }
}

class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const CategoryItem({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(icon, color: gold, size: 28),
          ),
          const SizedBox(height: 9),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class BarberCard extends StatelessWidget {
  final String name;
  final String detail;
  final String rating;

  const BarberCard({
    super.key,
    required this.name,
    required this.detail,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: dark,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.storefront, color: gold, size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(detail, style: const TextStyle(color: Colors.white60)),
              ],
            ),
          ),
          Row(
            children: [
              const Icon(Icons.star, color: gold, size: 16),
              Text(rating),
            ],
          ),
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
    return ListTile(
      leading: Icon(icon, color: gold),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
