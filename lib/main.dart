import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/note_storage.dart';
import 'screens/home_screen.dart';
import 'screens/edit_screen.dart';
// studentName and studentId are in lib/config.dart

// studentName and studentId are defined in lib/config.dart

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NoteStorage>(
      // Don't call loadNotes() here to avoid double rebuilds.
      create: (_) => NoteStorage(),
      child: MaterialApp(
        title: 'Smart Note',
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (ctx) => const AppLoader(),
          EditScreen.routeName: (ctx) => const EditScreen(),
        },
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
      ),
    );
  }
}

/// AppLoader waits for persistent storage to be ready before showing HomeScreen.
class AppLoader extends StatefulWidget {
  const AppLoader({super.key});

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final storage = Provider.of<NoteStorage>(context, listen: false);
      await storage.loadNotes();
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56, color: Colors.red),
              const SizedBox(height: 12),
              const Text('Không thể tải dữ liệu.'),
              const SizedBox(height: 8),
              Text(_error!, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    // When loaded, navigate to HomeScreen and replace this route.
    // Use pushReplacement to avoid stacking routes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    });

    return const Scaffold();
  }
}
