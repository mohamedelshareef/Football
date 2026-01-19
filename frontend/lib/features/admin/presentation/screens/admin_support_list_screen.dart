import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../support/presentation/bloc/support_bloc.dart';

class AdminSupportListScreen extends StatefulWidget {
  const AdminSupportListScreen({super.key});

  @override
  State<AdminSupportListScreen> createState() => _AdminSupportListScreenState();
}

class _AdminSupportListScreenState extends State<AdminSupportListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SupportBloc>().add(LoadAllTickets());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(title: const Text('Support Tickets')),
      body: BlocConsumer<SupportBloc, SupportState>(
        listener: (context, state) {
          if (state is SupportOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.primary,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SupportLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SupportLoaded) {
            if (state.tickets.isEmpty) {
              return const Center(
                child: Text(
                  'No tickets found',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }
            return ListView.separated(
              itemCount: state.tickets.length,
              separatorBuilder: (c, i) =>
                  const Divider(height: 1, color: Colors.white10),
              itemBuilder: (context, index) {
                final ticket = state.tickets[index];
                return ListTile(
                  title: Text(
                    ticket.subject,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    '${ticket.message}\nID: ${ticket.id.substring(0, 8)}...',
                    style: const TextStyle(color: Colors.white54),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ticket.status == 'OPEN'
                              ? Colors.green
                              : Colors.grey,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          ticket.status,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (ticket.status == 'OPEN') ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(
                            Icons.check_circle_outline,
                            color: AppTheme.primary,
                          ),
                          onPressed: () {
                            context.read<SupportBloc>().add(
                              ResolveTicket(ticket.id),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          }
          return const Center(child: Text('Something went wrong'));
        },
      ),
    );
  }
}
