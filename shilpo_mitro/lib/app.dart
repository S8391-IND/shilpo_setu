import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/services/auth_service.dart';

final roleProvider = FutureProvider<String?>((ref) async {
  return await AuthService().getUserRole();
});

class AppWidget extends ConsumerWidget {
  const AppWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roleAsyncValue = ref.watch(roleProvider);

    return roleAsyncValue.when(
      data: (role) {
        ThemeData theme;
        if (role == 'buyer') {
          theme = AppTheme.buyerTheme;
        } else {
          theme = AppTheme.sellerTheme; // Default to seller theme
        }

        return MaterialApp.router(
          title: 'Shilpo Mitro',
          theme: theme,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            return child ?? const SizedBox.shrink();
          },
        );
      },
      loading: () => const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (e, st) => MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Error loading app: $e')),
        ),
      ),
    );
  }
}
