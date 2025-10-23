part of 'pokemon_detail_bloc.dart';

sealed class PokemonDetailEvent extends Equatable {
  const PokemonDetailEvent();
  @override
  List<Object> get props => [];
}
final class PokemonDetailFetched extends PokemonDetailEvent {
  const PokemonDetailFetched(this.cardId);
  final String cardId;
  @override
  List<Object> get props => [cardId];
}