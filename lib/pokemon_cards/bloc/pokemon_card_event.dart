part of 'pokemon_card_bloc.dart';

sealed class PokemonCardEvent extends Equatable {
  const PokemonCardEvent();
  @override
  List<Object> get props => [];
}

final class CardsFetched extends PokemonCardEvent {}
final class CardsRefreshed extends PokemonCardEvent {} // Desafío 2
final class SearchQueryChanged extends PokemonCardEvent { // Desafío 5
  const SearchQueryChanged(this.query);
  final String query;
  @override
  List<Object> get props => [query];
}
final class FilterChanged extends PokemonCardEvent { // Desafío 6
  const FilterChanged(this.types);
  final Set<String> types;
  @override
  List<Object> get props => [types];
}