import 'package:dio/dio.dart' as dio_package;
import 'package:pokecard_dex/pokemon_cards/data/models/pokemon_card_model.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

class PokemonCardRepositoryImpl implements PokemonCardRepository {
  PokemonCardRepositoryImpl({dio_package.Dio? dio})
      : _dio = dio ?? dio_package.Dio();

  final dio_package.Dio _dio;
  final String _baseUrl = 'https://api.pokemontcg.io/v2';

  @override
  Future<List<PokemonCard>> getCards({
    required int page,
    int pageSize = 20,
    String? query,
    Set<String>? types,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'pageSize': pageSize,
        'orderBy': 'name',
      };

      String apiQuery = '';
      if (query != null && query.isNotEmpty) {
        apiQuery += 'name:"$query*" ';
      }
      if (types != null && types.isNotEmpty) {
        apiQuery += 'types:(${types.join(" OR ")})';
      }

      if (apiQuery.isNotEmpty) {
        queryParameters['q'] = apiQuery.trim();
      }

      final response = await _dio.get('$_baseUrl/cards', queryParameters: queryParameters);

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['data'] as List;
        return results
            .map((cardData) => PokemonCardModel.fromJson(cardData as Map<String, dynamic>).toEntity())
            .toList();
      } else {
        throw Exception('Failed to load Pokémon cards');
      }
    } on dio_package.DioException catch (e) {
      throw Exception('Failed to load Pokémon cards: ${e.message}');
    }
  }

  @override
  Future<PokemonCard> getCardById(String id) async {
    try {
      final response = await _dio.get('$_baseUrl/cards/$id');
      if (response.statusCode == 200 && response.data != null) {
        return PokemonCardModel.fromJson(response.data['data'] as Map<String, dynamic>).toEntity();
      } else {
        throw Exception('Failed to load card details');
      }
    } on dio_package.DioException catch (e) {
      throw Exception('Failed to load card details: ${e.message}');
    }
  }
}