import 'dart:convert';

import 'package:quem_e_esse_pokemon/models/pokemon.dart';

import 'package:http/http.dart' as http;

class PokemonService {
  static const String baseUrl = 'https://pokeapi.co/api/v2/pokemon';

  Future<Pokemon> getPokemon(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return Pokemon.fromJson(jsonDecode(response.body));
    }

    throw Exception('Pokemon não encontrado');
  }
}

