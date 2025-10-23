import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokecard_dex/pokemon_detail/bloc/pokemon_detail_bloc.dart';

class PokemonDetailView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Card Details')),
      body: BlocBuilder<PokemonDetailBloc, PokemonDetailState>(
        builder: (context, state) {
          switch (state.status) {
            case PokemonDetailStatus.failure:
              return const Center(child: Text('Failed to fetch card details'));
            case PokemonDetailStatus.initial:
            case PokemonDetailStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case PokemonDetailStatus.success:
              final card = state.card;
              if (card == null) {
                return const Center(child: Text('Card not found'));
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.network(card.imageUrl),
                    const SizedBox(height: 16),
                    Text(card.name, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text('HP: ${card.hp ?? 'N/A'} - ${card.supertype ?? ''}'),
                    const SizedBox(height: 8),
                    Text('Types: ${card.types?.join(', ') ?? 'N/A'}'),
                    const SizedBox(height: 16),
                    if (card.flavorText != null)
                      Text(
                        card.flavorText!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}