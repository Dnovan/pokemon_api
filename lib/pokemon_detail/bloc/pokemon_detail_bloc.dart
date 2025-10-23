import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

part 'pokemon_detail_event.dart';
part 'pokemon_detail_state.dart';

class PokemonDetailBloc extends Bloc<PokemonDetailEvent, PokemonDetailState> {
  PokemonDetailBloc({required PokemonCardRepository pokemonCardRepository})
      : _pokemonCardRepository = pokemonCardRepository,
        super(const PokemonDetailState()) {
    on<PokemonDetailFetched>(_onPokemonDetailFetched);
  }

  final PokemonCardRepository _pokemonCardRepository;

  Future<void> _onPokemonDetailFetched(
    PokemonDetailFetched event,
    Emitter<PokemonDetailState> emit,
  ) async {
    emit(state.copyWith(status: PokemonDetailStatus.loading));
    try {
      final card = await _pokemonCardRepository.getCardById(event.cardId);
      emit(state.copyWith(status: PokemonDetailStatus.success, card: card));
    } catch (_) {
      emit(state.copyWith(status: PokemonDetailStatus.failure));
    }
  }
}