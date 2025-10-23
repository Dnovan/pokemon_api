import 'package:go_router/go_router.dart';
import 'package:pokecard_dex/pokemon_cards/view/cards_page.dart';
import 'package:pokecard_dex/pokemon_detail/view/pokemon_detail_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const CardsPage(),
    ),
    GoRoute(
      path: '/details/:cardId',
      builder: (context, state) {
        final cardId = state.pathParameters['cardId']!;
        return PokemonDetailPage(cardId: cardId);
      },
    ),
  ],
);