import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';

abstract class PokemonCardRepository {
  Future<List<PokemonCard>> getCards({
    required int page,
    int pageSize = 20,
    String? query,
    Set<String>? types,
  });

  // Para Desafío 1
  Future<PokemonCard> getCardById(String id);
}