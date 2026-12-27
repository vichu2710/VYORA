import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseKey,
  );

  runApp(const VyoraApp());
}

final supabase = Supabase.instance.client;

class VyoraApp extends StatelessWidget {
  const VyoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VYORA',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF100D20),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B5CFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const AuthPage(),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> login(bool createAccount) async {
        if (!email.text.contains('@') || password.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email and 6+ character password type pannunga')),
      );
      return;
        }
    setState(() => loading = true);
    try {
      if (createAccount) {
        await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text.trim(),
        );
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text.trim(),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentUser != null) {
          return const HomePage();
        }

        return Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  const Icon(Icons.public, size: 75,
                      color: Color(0xFFB78AFF)),
                  const SizedBox(height: 15),
                  const Text('VYORA',
                      style: TextStyle(fontSize: 36,
                          fontWeight: FontWeight.bold)),
                  const Text('Your World. One Experience.'),
                  const SizedBox(height: 35),
                  TextField(
                    controller: email,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (loading)
                    const CircularProgressIndicator()
                  else ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => login(false),
                        child: const Text('Login'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => login(true),
                      child: const Text('Create Account'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final search = TextEditingController();
  List<dynamic> businesses = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBusinesses();
  }

  Future<void> loadBusinesses() async {
    try {
      final result = await supabase
          .from('businesses')
          .select()
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          businesses = result;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> book(dynamic business) async {
    try {
      await supabase.from('bookings').insert({
        'business_id': business['id'],
        'customer_id': supabase.auth.currentUser!.id,
        'message': 'Booking request from VYORA',
        'status': 'pending',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking request sent!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = businesses.where((b) {
      final name = (b['name'] ?? '').toString().toLowerCase();
      final category =
          (b['category'] ?? '').toString().toLowerCase();
      final query = search.text.toLowerCase();
      return name.contains(query) || category.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('VYORA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => supabase.auth.signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadBusinesses,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Your World. One Experience.',
                style: TextStyle(fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search services near you...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Explore',
                style: TextStyle(fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                'Food', 'Shops', 'Repair',
                'Education', 'Services'
              ].map((item) => Chip(label: Text(item))).toList(),
            ),
            const SizedBox(height: 20),
            const Text('Local Businesses',
                style: TextStyle(fontSize: 20,
                    fontWeight: FontWeight.bold)),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('No businesses found.'),
              )
            else
              ...filtered.map((business) => Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.store),
                  ),
                  title: Text(business['name'] ?? 'Business'),
                  subtitle: Text(
                    '${business['category'] ?? ''}\n'
                    '${business['city'] ?? ''}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: () => book(business),
                  ),
                ),
              )),
          ],
        ),
      ),
    );
  }
}
