import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/payouts_bloc.dart';
import '../../data/repositories/payouts_repository.dart';
import '../../domain/entities/payout.dart';

class AdminPayoutsScreen extends StatelessWidget {
  const AdminPayoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PayoutsBloc(repository: PayoutsRepository())..add(LoadPayouts()),
      child: const _AdminPayoutsView(),
    );
  }
}

class _AdminPayoutsView extends StatelessWidget {
  const _AdminPayoutsView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PayoutsBloc, PayoutsState>(
      listener: (context, state) {
        if (state is PayoutsActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.primary,
            ),
          );
        } else if (state is PayoutsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Payouts Management')),
        body: BlocBuilder<PayoutsBloc, PayoutsState>(
          builder: (context, state) {
            if (state is PayoutsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is PayoutsLoaded) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<PayoutsBloc>().add(LoadPayouts());
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildStatCard(context, state.payouts),
                    const SizedBox(height: 24),
                    Text(
                      'All Requests',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    if (state.payouts.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('No payout requests found'),
                        ),
                      )
                    else
                      ...state.payouts.map((p) => _buildPayoutItem(context, p)),
                  ],
                ),
              );
            } else if (state is PayoutsError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, List<Payout> payouts) {
    final pendingTotal = payouts
        .where((p) => p.status == 'PENDING')
        .fold(0.0, (sum, p) => sum + p.amount);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary),
      ),
      child: Column(
        children: [
          const Text('Total Pending Payouts'),
          const SizedBox(height: 8),
          Text(
            '\$${pendingTotal.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutItem(BuildContext context, Payout payout) {
    final color = Utils.getStatusColor(payout.status);
    final isPending = payout.status == 'PENDING';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[800],
          child: const Icon(Icons.attach_money, color: Colors.white),
        ),
        title: Text(
          payout.userDisplayName ?? 'User ${payout.userId.substring(0, 5)}',
        ),
        subtitle: Text(
          '${payout.status} • ${DateFormat.yMMMd().format(payout.requestedAt)}',
          style: TextStyle(color: color, fontSize: 12),
        ),
        trailing: Text(
          '\$${payout.amount.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        children: [
          if (isPending)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      context.read<PayoutsBloc>().add(
                        ProcessPayout(payout.id, 'REJECTED'),
                      );
                    },
                    child: const Text(
                      'Reject',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      context.read<PayoutsBloc>().add(
                        ProcessPayout(payout.id, 'PROCESSED'),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text('Mark Processed'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class Utils {
  static Color getStatusColor(String status) {
    switch (status) {
      case 'PROCESSED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      case 'PENDING':
      default:
        return Colors.orange;
    }
  }
}
