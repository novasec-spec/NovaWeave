import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/storage/local_store.dart';
import 'core/theme/app_theme.dart';
import 'features/community/community_store.dart';
import 'features/learn/learn_store.dart';
import 'features/marketplace/marketplace_store.dart';
import 'features/profile/profile_store.dart';
import 'features/research/research_service.dart';

/// Root widget. Owns the router and wires every feature store into the tree.
class NovaWeaveApp extends StatefulWidget {
  const NovaWeaveApp({super.key, required this.store});

  final LocalStore store;

  @override
  State<NovaWeaveApp> createState() => _NovaWeaveAppState();
}

class _NovaWeaveAppState extends State<NovaWeaveApp> {
  late final GoRouter _router = buildAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ResearchService>(
          create: (_) => ResearchService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider<ProfileStore>(
          create: (_) => ProfileStore(widget.store)..load(),
        ),
        ChangeNotifierProvider<CommunityStore>(
          create: (_) => CommunityStore(widget.store)..load(),
        ),
        ChangeNotifierProvider<MarketplaceStore>(
          create: (_) => MarketplaceStore(widget.store)..load(),
        ),
        ChangeNotifierProvider<LearnStore>(
          create: (_) => LearnStore(widget.store)..load(),
        ),
      ],
      child: MaterialApp.router(
        title: 'NovaWeave',
        debugShowCheckedModeBanner: false,
        theme: NovaTheme.light(),
        darkTheme: NovaTheme.dark(),
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}
