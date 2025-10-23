import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';

class FilterDrawer extends StatelessWidget {
  FilterDrawer({super.key});

  final List<String> allTypes = [
    'Colorless', 'Darkness', 'Dragon', 'Fairy', 'Fighting', 'Fire',
    'Grass', 'Lightning', 'Metal', 'Psychic', 'Water'
  ];

  @override
  Widget build(BuildContext context) {
    final activeFilters = context.select((PokemonCardBloc bloc) => bloc.state.activeFilters);

    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.deepPurple),
            child: Text('Filter by Type', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ...allTypes.map((type) {
            return CheckboxListTile(
              title: Text(type),
              value: activeFilters.contains(type),
              onChanged: (bool? value) {
                final newFilters = Set<String>.from(activeFilters);
                if (value == true) {
                  newFilters.add(type);
                } else {
                  newFilters.remove(type);
                }
                context.read<PokemonCardBloc>().add(FilterChanged(newFilters));
              },
            );
          }).toList(),
        ],
      ),
    );
  }
}