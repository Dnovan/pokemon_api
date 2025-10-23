// test/pokemon_cards/bloc/pokemon_card_bloc_test.dart

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

// Creamos una clase "falsa" (mock) para el repositorio.
// Esto nos permite simular las respuestas de la API sin conectarnos a internet.
class MockPokemonCardRepository extends Mock implements PokemonCardRepository {}

void main() {
  // `group` agrupa pruebas relacionadas.
  group('PokemonCardBloc', () {
    late PokemonCardRepository mockRepository;
    late List<PokemonCard> mockCards;

    // `setUp` se ejecuta antes de cada prueba individual.
    // Es perfecto para inicializar datos que se usan en varias pruebas.
    setUp(() {
      mockRepository = MockPokemonCardRepository();
      mockCards = List.generate(
        5,
        (i) => PokemonCard(id: 'id$i', name: 'name$i', imageUrl: 'url$i'),
      );
    });

    // Prueba 1: Verifica el estado inicial del BLoC.
    test('initial state is correct', () {
      expect(
        PokemonCardBloc(pokemonCardRepository: mockRepository).state,
        const PokemonCardState(),
      );
    });

    // `blocTest` es una herramienta especial para probar BLoCs.

    // Prueba 2: Simula el caso de éxito (la API responde bien).
    blocTest<PokemonCardBloc, PokemonCardState>(
      'emits [loading, success] when CardsRefreshed is added and repository succeeds',
      build: () {
        // Le decimos a nuestro repositorio falso qué responder cuando se llame a `getCards`.
        when(() => mockRepository.getCards(page: 1, query: '', types: {}))
            .thenAnswer((_) async => mockCards);
        return PokemonCardBloc(pokemonCardRepository: mockRepository);
      },
      // `act` es la acción que dispara la prueba.
      act: (bloc) => bloc.add(CardsRefreshed()),
      // `expect` es la secuencia de estados que esperamos que el BLoC emita.
      expect: () => [
        const PokemonCardState(status: PokemonCardStatus.loading, cards: [], hasReachedMax: false),
        PokemonCardState(
          status: PokemonCardStatus.success,
          cards: mockCards,
          hasReachedMax: false, // Falso porque la lista no está vacía
        ),
      ],
    );

    // Prueba 3: Simula un fallo de la API.
    blocTest<PokemonCardBloc, PokemonCardState>(
      'emits [loading, failure] when CardsRefreshed is added and repository throws exception',
      build: () {
        // Le decimos al repositorio falso que lance un error.
        when(() => mockRepository.getCards(page: 1, query: '', types: {}))
            .thenThrow(Exception('Failed'));
        return PokemonCardBloc(pokemonCardRepository: mockRepository);
      },
      act: (bloc) => bloc.add(CardsRefreshed()),
      expect: () => [
        const PokemonCardState(status: PokemonCardStatus.loading, cards: [], hasReachedMax: false),
        const PokemonCardState(status: PokemonCardStatus.failure, cards: [], hasReachedMax: false),
      ],
    );

    // Prueba 4: Simula que llegamos al final de la lista.
    blocTest<PokemonCardBloc, PokemonCardState>(
      'emits [loading, success with hasReachedMax=true] when CardsRefreshed returns an empty list',
      build: () {
        // Le decimos al repositorio falso que devuelva una lista vacía.
        when(() => mockRepository.getCards(page: 1, query: '', types: {}))
            .thenAnswer((_) async => []);
        return PokemonCardBloc(pokemonCardRepository: mockRepository);
      },
      act: (bloc) => bloc.add(CardsRefreshed()),
      expect: () => [
        const PokemonCardState(status: PokemonCardStatus.loading, cards: [], hasReachedMax: false),
        const PokemonCardState(
          status: PokemonCardStatus.success,
          cards: [],
          hasReachedMax: true,
        ),
      ],
    );
  });
}