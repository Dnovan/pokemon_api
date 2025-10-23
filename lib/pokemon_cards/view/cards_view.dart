import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/widgets/bottom_loader.dart';
import 'package:pokecard_dex/pokemon_cards/widgets/card_list_item.dart';
import 'package:pokecard_dex/pokemon_cards/widgets/filter_drawer.dart';

class CardsView extends StatefulWidget {
  const CardsView({super.key});
  @override
  State<CardsView> createState() => _CardsViewState();
}

class _CardsViewState extends State<CardsView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PokéCard Dex'),
        bottom: PreferredSize( // Desafío 5: Barra de Búsqueda
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              onChanged: (query) {
                context.read<PokemonCardBloc>().add(SearchQueryChanged(query));
              },
              decoration: InputDecoration(
                hintText: 'Search by name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20.0)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
      drawer: FilterDrawer(), // Desafío 6: Drawer
      body: BlocBuilder<PokemonCardBloc, PokemonCardState>(
        builder: (context, state) {
          switch (state.status) {
            case PokemonCardStatus.failure:
              return const Center(child: Text('Failed to fetch cards'));
            case PokemonCardStatus.initial:
            case PokemonCardStatus.loading:
               return const Center(child: CircularProgressIndicator());
            case PokemonCardStatus.success:
              if (state.cards.isEmpty) {
                return const Center(child: Text('No cards found'));
              }
              // Desafío 2: Pull-to-Refresh
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<PokemonCardBloc>().add(CardsRefreshed());
                },
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: state.hasReachedMax ? state.cards.length : state.cards.length + 1,
                  itemBuilder: (BuildContext context, int index) {
                    return index >= state.cards.length
                        ? const BottomLoader()
                        : CardListItem(card: state.cards[index]);
                  },
                ),
              );
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController..removeListener(_onScroll)..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<PokemonCardBloc>().add(CardsFetched());
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }
}