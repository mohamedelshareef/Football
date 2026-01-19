import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../matches/presentation/bloc/match_bloc.dart';

class AdminMatchListScreen extends StatelessWidget {
  const AdminMatchListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ideally filter by tournament, for now fetch all
    context.read<MatchBloc>().add(LoadMatches('all'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Matches'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/admin/matches/new'),
          ),
        ],
      ),
      body: BlocBuilder<MatchBloc, MatchState>(
        builder: (context, state) {
          if (state is MatchLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is MatchLoaded) {
            return ListView.builder(
              itemCount: state.matches.length,
              itemBuilder: (context, index) {
                final match = state.matches[index];
                return ListTile(
                  title: Text(
                    '${match.homeTeam.name} vs ${match.awayTeam.name}',
                  ),
                  subtitle: Text('${match.status} - ${match.startTime}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${match.homeScore} - ${match.awayScore}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => context.push(
                          '/admin/matches/${match.id}/edit',
                          extra: match,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          if (state is MatchError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text('No matches found'));
        },
      ),
    );
  }
}
