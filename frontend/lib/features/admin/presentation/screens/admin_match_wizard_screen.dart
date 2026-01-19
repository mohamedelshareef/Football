import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../matches/presentation/bloc/match_bloc.dart';
import '../../../matches/data/models/match.dart' show TournamentMatch;

class AdminMatchWizardScreen extends StatefulWidget {
  final TournamentMatch? match;
  final String? tournamentId; // Required if creating new match

  const AdminMatchWizardScreen({super.key, this.match, this.tournamentId});

  @override
  State<AdminMatchWizardScreen> createState() => _AdminMatchWizardScreenState();
}

class _AdminMatchWizardScreenState extends State<AdminMatchWizardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _homeTeamController = TextEditingController();
  final _awayTeamController = TextEditingController();
  final _homeScoreController = TextEditingController();
  final _awayScoreController = TextEditingController();
  String _status = 'SCHEDULED';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    if (widget.match != null) {
      _homeTeamController.text = widget.match!.homeTeam.name;
      _awayTeamController.text = widget.match!.awayTeam.name;
      _homeScoreController.text = widget.match!.homeScore?.toString() ?? '0';
      _awayScoreController.text = widget.match!.awayScore?.toString() ?? '0';
      _status = widget.match!.status;
      _selectedDate = widget.match!.startTime;
      _selectedTime = TimeOfDay.fromDateTime(widget.match!.startTime);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.match != null;

    return BlocListener<MatchBloc, MatchState>(
      listener: (context, state) {
        if (state is MatchOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.primary,
            ),
          );
          context.pop();
        } else if (state is MatchError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Update Match' : 'New Match')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                if (isEditing) ...[
                  Text(
                    'Update Result',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _homeScoreController,
                          decoration: const InputDecoration(
                            labelText: 'Home Score',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _awayScoreController,
                          decoration: const InputDecoration(
                            labelText: 'Away Score',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(labelText: 'Status'),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _status,
                        isDense: true,
                        dropdownColor: AppTheme.surfaceDark,
                        items: ['SCHEDULED', 'LIVE', 'FINISHED']
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _status = value!),
                      ),
                    ),
                  ),
                  const Divider(height: 48),
                ],

                // Metadata Fields (Available in both Create and Edit)
                if (!isEditing) ...[
                  TextFormField(
                    controller: _homeTeamController,
                    decoration: const InputDecoration(
                      labelText: 'Home Team Name',
                    ),
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _awayTeamController,
                    decoration: const InputDecoration(
                      labelText: 'Away Team Name',
                    ),
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                ],

                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        title: const Text('Date'),
                        subtitle: Text(
                          DateFormat('yyyy-MM-dd').format(_selectedDate),
                        ),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: _pickDate,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ListTile(
                        title: const Text('Time'),
                        subtitle: Text(_selectedTime.format(context)),
                        trailing: const Icon(Icons.access_time),
                        onTap: _pickTime,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final startTime = DateTime(
                        _selectedDate.year,
                        _selectedDate.month,
                        _selectedDate.day,
                        _selectedTime.hour,
                        _selectedTime.minute,
                      );

                      if (isEditing) {
                        context.read<MatchBloc>().add(
                          UpdateMatch(
                            matchId: widget.match!.id,
                            homeTeamName: _homeTeamController.text,
                            awayTeamName: _awayTeamController.text,
                            startTime: startTime,
                            homeScore: int.tryParse(_homeScoreController.text),
                            awayScore: int.tryParse(_awayScoreController.text),
                            status: _status,
                          ),
                        );
                      } else {
                        context.read<MatchBloc>().add(
                          CreateMatch(
                            tournamentId: widget.tournamentId!,
                            homeTeam: _homeTeamController.text,
                            awayTeam: _awayTeamController.text,
                            startTime: startTime,
                          ),
                        );
                      }
                    }
                  },
                  child: Text(
                    isEditing ? 'Update Date & Time' : 'Create Match',
                  ),
                ),
                if (isEditing) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<MatchBloc>().add(
                        UpdateMatchResult(
                          matchId: widget.match!.id,
                          homeScore:
                              int.tryParse(_homeScoreController.text) ?? 0,
                          awayScore:
                              int.tryParse(_awayScoreController.text) ?? 0,
                          status: _status,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    child: const Text('Update Result & Status (Only)'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
