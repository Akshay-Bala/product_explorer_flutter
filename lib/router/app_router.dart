import 'package:go_router/go_router.dart';
import '../features/products/presentation/screens/product_list_screen.dart';
import '../features/products/presentation/screens/product_details_screen.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const ProductListScreen();
      },
    ),
    GoRoute(
      path: '/product/:id',
      builder: (context, state) {
        final productId = int.parse(state.pathParameters['id']!);

        return ProductDetailsScreen(productId: productId);
      },
    ),
  ],
);
