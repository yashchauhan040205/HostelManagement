import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'data/hostel_repository.dart';
import 'ui/home_screen.dart';
import 'ui/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const HostelAdminApp());
}

class HostelAdminApp extends StatefulWidget {
  const HostelAdminApp({super.key});

  @override
  State<HostelAdminApp> createState() => _HostelAdminAppState();
}

class _HostelAdminAppState extends State<HostelAdminApp> {
  late final HostelRepository _repo;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _repo = HostelRepository();
    _init();
  }

  Future<void> _init() async {
    await _repo.init();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _repo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Hostel Room Allocation – Admin Panel',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        appBarTheme: baseTheme.appBarTheme.copyWith(centerTitle: true),
      ),
      home: _loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _repo.adminLoggedIn
          ? HomeScreen(repo: _repo)
          : LoginScreen(repo: _repo),
    );
  }
}
