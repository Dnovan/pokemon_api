import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'package:stream_transform/stream_transform.dart';

part 'pokemon_card_event.dart';
part 'pokemon_card_state.dart';

const _throttleDuration = Duration(milliseconds: 200);
const _debounceDuration = Duration(milliseconds: 500);

EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) => droppable<E>().call(events.throttle(duration), mapper);
}

EventTransformer<E> debounceRestartable<E>(Duration duration) {
  return (events, mapper) => restartable<E>().call(events.debounce(duration), mapper);
}

class PokemonCardBloc extends Bloc<PokemonCardEvent, PokemonCardState> {
  PokemonCardBloc({required PokemonCardRepository pokemonCardRepository})
      : _pokemonCardRepository = pokemonCardRepository,
        super(const PokemonCardState()) {
    on<CardsFetched>(_onCardsFetched, transformer: throttleDroppable(_throttleDuration));
    on<CardsRefreshed>(_onCardsRefreshed, transformer: droppable());
    on<SearchQueryChanged>(_onSearchQueryChanged, transformer: debounceRestartable(_debounceDuration));
    on<FilterChanged>(_onFilterChanged, transformer: droppable());
  }

  final PokemonCardRepository _pokemonCardRepository;

  Future<void> _onCardsFetched(CardsFetched event, Emitter<PokemonCardState> emit) async {
    if (state.hasReachedMax) return;
    try {
      final currentPage = (state.cards.length / 20).ceil() + 1;
      final cards = await _pokemonCardRepository.getCards(
        page: currentPage,
        query: state.query,
        types: state.activeFilters,
      );
      if (cards.isEmpty) {
        emit(state.copyWith(hasReachedMax: true));
      } else {
        emit(state.copyWith(
          status: PokemonCardStatus.success,
          cards: List.of(state.cards)..addAll(cards),
          hasReachedMax: false,
        ));
      }
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }
  
  Future<void> _onCardsRefreshed(CardsRefreshed event, Emitter<PokemonCardState> emit) async {
    emit(state.copyWith(status: PokemonCardStatus.loading, cards: [], hasReachedMax: false));
    try {
      final cards = await _pokemonCardRepository.getCards(
        page: 1,
        query: state.query,
        types: state.activeFilters,
      );
      emit(state.copyWith(
        status: PokemonCardStatus.success,
        cards: cards,
        hasReachedMax: cards.length < 20,
      ));
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }

  Future<void> _onSearchQueryChanged(SearchQueryChanged event, Emitter<PokemonCardState> emit) async {
    emit(state.copyWith(query: event.query, status: PokemonCardStatus.loading, cards: [], hasReachedMax: false));
    add(CardsRefreshed());
  }

  Future<void> _onFilterChanged(FilterChanged event, Emitter<PokemonCardState> emit) async {
    emit(state.copyWith(activeFilters: event.types, status: PokemonCardStatus.loading, cards: [], hasReachedMax: false));
    add(CardsRefreshed());
  }
}