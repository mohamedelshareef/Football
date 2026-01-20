import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/squad_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';

class JoinSquadScreen extends StatefulWidget {
  final String? initialCode;

  const JoinSquadScreen({super.key, this.initialCode});

  @override
  State<JoinSquadScreen> createState() => _JoinSquadScreenState();
}

class _JoinSquadScreenState extends State<JoinSquadScreen> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.initialCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cyberpunk Pin Theme
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 60,
      textStyle: const TextStyle(
        fontSize: 22,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppTheme.primary, width: 2),
      boxShadow: [
        BoxShadow(
          color: AppTheme.primary.withValues(alpha: 0.2),
          blurRadius: 12,
          spreadRadius: 2,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Stack(
        children: [
          // Ambient BG
          Positioned(
            top: -100,
            right: -50,
            child: Opacity(
              opacity: 0.15,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primary,
                ).withBlur(radius: 100),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  // Top Nav
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                          ),
                        ),
                        Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.workspace_premium,
                                  color: const Color(0xFFCC9A38),
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'PREMIUM ACCESS',
                                  style: TextStyle(
                                    color: const Color(
                                      0xFFCC9A38,
                                    ).withValues(alpha: 0.8),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'JOIN SQUAD',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.home, color: Colors.white),
                          onPressed: () => context.go('/'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Headline
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      children: [
                        const TextSpan(text: 'Enter '),
                        TextSpan(
                          text: 'Invite Code',
                          style: TextStyle(color: AppTheme.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Enter the 6-character code provided by your squad captain to join.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Pin Input
                  Pinput(
                    controller: _codeController,
                    length: 6,
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: focusedPinTheme,
                    textCapitalization: TextCapitalization.characters,
                    onCompleted: (pin) {
                      context.read<SquadBloc>().add(JoinSquad(pin));
                    },
                  ),

                  const SizedBox(height: 48),

                  // Submit Button
                  BlocConsumer<SquadBloc, SquadState>(
                    listener: (context, state) {
                      if (state is SquadOperationSuccess) {
                        // Refresh Auth Profile to update squad status in HomeScreen
                        context.read<AuthBloc>().add(AuthCheckRequested());

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Joined "${state.squad.name}"!'),
                            backgroundColor: AppTheme.primary,
                          ),
                        );
                        context.go('/squad/lobby/${state.squad.id}');
                      } else if (state is SquadError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.message),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      return Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.3),
                              blurRadius: 20,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: state is SquadLoading
                              ? null
                              : () {
                                  if (_codeController.text.length == 6) {
                                    context.read<SquadBloc>().add(
                                      JoinSquad(_codeController.text),
                                    );
                                  }
                                },
                          child: state is SquadLoading
                              ? const CircularProgressIndicator(
                                  color: AppTheme.backgroundDark,
                                )
                              : const Text('JOIN SQUAD'),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: AppTheme.surfaceDark,
                          title: const Text(
                            'Invite Code',
                            style: TextStyle(color: Colors.white),
                          ),
                          content: const Text(
                            'Ask your Squad Captain for the 6-digit invite code. They can find it in the Squad Lobby.',
                            style: TextStyle(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => context.pop(),
                              child: const Text(
                                'OK',
                                style: TextStyle(color: AppTheme.primary),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text(
                      'Where can I find the code?',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 12,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Footer
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: Image.asset(
                            'assets/images/usa_flag.png',
                            width: 20,
                            height: 14,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'WORLD CUP 2026 EDITION',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension BlurExtension on BoxDecoration {
  BoxDecoration blur({double radius = 0}) {
    return this;
  }
}
