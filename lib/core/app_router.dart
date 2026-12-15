import 'package:go_router/go_router.dart';

import '../models/product.dart';
import '../screens/capsule_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/profile_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const CatalogScreen()),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final idParam = state.pathParameters['id'] ?? '172';
          final productId = int.tryParse(idParam) ?? 172;
          final extraProduct = state.extra is Product
              ? state.extra as Product
              : null;

          return ProductDetailScreen(
            productId: productId,
            initialProduct: extraProduct,
          );
        },
      ),
      GoRoute(
        path: '/store/product/:id',
        redirect: (context, state) {
          final id = state.pathParameters['id'] ?? '172';
          return '/product/$id';
        },
      ),
      GoRoute(
        path: '/capsule',
        builder: (context, state) => const CapsuleScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => const CatalogScreen(),
  );
}
