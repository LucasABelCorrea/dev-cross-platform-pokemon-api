import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quem_e_esse_pokemon/models/pokemon.dart';
import 'package:quem_e_esse_pokemon/screens/pokemon_quiz/game_status.dart';
import 'package:quem_e_esse_pokemon/services/pokemon_service.dart';

class PokemonQuizScreen extends StatefulWidget {
  const PokemonQuizScreen({super.key});

  @override
  State<PokemonQuizScreen> createState() => _PokemonQuizScreenState();
}

class _PokemonQuizScreenState extends State<PokemonQuizScreen> {
  PokemonService pokemonService = PokemonService();

  final TextEditingController answerController = TextEditingController();

  final Random random = Random();

  Pokemon? pokemon;

  GameStatus status = GameStatus.loading;

  int score = 0;
  int hits = 0;
  int errors = 0;

  String userAnswer = '';
  String? hint;

  @override
  void initState() {
    super.initState();

    loadPokemon();
  }

  @override
  void dispose() {
    answerController.dispose();

    super.dispose();
  }

  Future<void> loadPokemon() async {
    setState(() {
      hint = null;
      userAnswer = '';
      answerController.clear();
    });

    try {
      final id = random.nextInt(151) + 1;

      final result = await pokemonService.getPokemon(id);

      if (!mounted) {
        return;
      }

      setState(() {
        pokemon = result;
        status = GameStatus.loading;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível carregar o Pokemon!')),
      );
    }
  }

  String normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('♀', '-f')
        .replaceAll('♂', '-m')
        .replaceAll(' ', '-');
  }

  void checkAnswer() {
    final currentPokemon = pokemon;

    if (currentPokemon == null) {
      return;
    }

    final answer = answerController.text.trim();

    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do Pokemon.')),
      );

      return;
    }

    setState(() {
      userAnswer = answer;

      if (normalize(answer) == normalize(currentPokemon.name)) {
        status == GameStatus.correct;

        hits++;

        score += 10;
      } else {
        status = GameStatus.wrong;

        errors++;

        // Significa: diminua 5 pontos mas nunca deixe o score ficar abaixo de 0
        score = max(0, score - 5);
      }
    });
  }

  void showHint() {
    final currentPokemon = pokemon;

    if (currentPokemon == null) {
      return;
    }

    final firstLetter = currentPokemon.name[0].toUpperCase();

    final types = currentPokemon.types.join(' / ');

    setState(() {
      hint = 'Começa com "$firstLetter" e possui o tipo $types.';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (status == GameStatus.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Quem é esse Pokémon?"),
        actions: [
          TextButton(onPressed: loadPokemon, child: const Text("Pular")),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text(
                    "Pontos: $score | Acertos: $hits | Errors: $errors",
                  ),
                ),

                SizedBox(height: 24),

                Center(
                  // Image.network é utilizado para exibir uma imagem que está na internet através de uma URL
                  child: Image.network(
                    pokemon!.imageUrl,
                    height: 280,
                    color: status == GameStatus.playing ? Colors.black : null,
                    colorBlendMode: status == GameStatus.playing
                        ? BlendMode.srcIn
                        : null,
                  ),
                ),

                SizedBox(height: 24),



                // PAREI NO FINAL DO TÓPICO 9
              ],
            ),
          ),
        ),
      ),
    );
  }
}
