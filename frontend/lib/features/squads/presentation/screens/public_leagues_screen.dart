import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/squad_bloc.dart';
import '../../data/repositories/squads_repository.dart';

class PublicLeaguesScreen extends StatefulWidget {
  const PublicLeaguesScreen({super.key});

  @override
  State<PublicLeaguesScreen> createState() => _PublicLeaguesScreenState();
}

class _PublicLeaguesScreenState extends State<PublicLeaguesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SquadBloc>().add(LoadPublicSquads());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Public Leagues'),
        leading: const BackButton(),
      ),
      body: BlocConsumer<SquadBloc, SquadState>(
        listener: (context, state) {
          if (state is SquadOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Joined ${state.squad.name}!'),
                backgroundColor: AppTheme.primary,
              ),
            );
            context.go('/squad/lobby/${state.squad.id}');
          } else if (state is SquadError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SquadLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PublicSquadsLoaded) {
            if (state.squads.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.people_outline,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No public leagues found.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              );
            }
            return ListView.separated(
              itemCount: state.squads.length,
              padding: const EdgeInsets.all(16),
              separatorBuilder: (c, i) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final squad = state.squads[index];
                return _buildSquadCard(context, squad);
              },
            );
          }
          return const Center(child: Text('Pull to refresh'));
        },
      ),
    );
  }

  Widget _buildSquadCard(BuildContext context, Squad squad) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shield, color: AppTheme.primary),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    squad.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Public League',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              // Join directly using code
              context.read<SquadBloc>().add(JoinSquad(squad.code));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('JOIN'),
          ),
        ],
      ),
    );
  }
}
