import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../tournaments/presentation/bloc/tournament_bloc.dart';
import '../../../tournaments/data/models/tournament.dart';

class AdminTournamentWizardScreen extends StatefulWidget {
  final Tournament? tournament; // If null, creating new

  const AdminTournamentWizardScreen({super.key, this.tournament});

  @override
  State<AdminTournamentWizardScreen> createState() =>
      _AdminTournamentWizardScreenState();
}

class _AdminTournamentWizardScreenState
    extends State<AdminTournamentWizardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.tournament != null) {
      _nameController.text = widget.tournament!.name;
      _startDateController.text = widget.tournament!.startDate;
      _endDateController.text = widget.tournament!.endDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.tournament != null;

    return BlocListener<TournamentBloc, TournamentState>(
      listener: (context, state) {
        if (state is TournamentOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.primary,
            ),
          );
          context.pop();
        } else if (state is TournamentError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Tournament' : 'New Tournament'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tournament Name',
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _startDateController,
                  decoration: const InputDecoration(
                    labelText: 'Start Date (YYYY-MM-DD)',
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _endDateController,
                  decoration: const InputDecoration(
                    labelText: 'End Date (YYYY-MM-DD)',
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (isEditing) {
                        final updatedTournament = widget.tournament!.copyWith(
                          name: _nameController.text,
                          startDate: _startDateController.text,
                          endDate: _endDateController.text,
                        );
                        context.read<TournamentBloc>().add(
                          UpdateTournament(updatedTournament),
                        );
                      } else {
                        context.read<TournamentBloc>().add(
                          CreateTournament(
                            name: _nameController.text,
                            startDate: _startDateController.text,
                            endDate: _endDateController.text,
                          ),
                        );
                      }
                    }
                  },
                  child: Text(isEditing ? 'Update' : 'Create'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
