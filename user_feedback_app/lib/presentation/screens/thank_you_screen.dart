import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'user_details_screen.dart';

/// Screen 5: Thank You Screen.
///
/// Displays a thank-you message upon successful submission and
/// automatically redirects back to the [UserDetailsScreen] to accept
/// another entry.
class ThankYouScreen extends StatefulWidget {
  const ThankYouScreen({super.key});

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  Timer? _redirectTimer;

  static const _redirectDelay = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);

    _redirectTimer = Timer(_redirectDelay, () {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const UserDetailsScreen()),
          (route) => route.isFirst,
        );
      }
    });
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scale,
                child: Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    color: AppTheme.secondary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    size: 70,
                    color: AppTheme.secondary,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Thank you!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Your feedback has been recorded successfully.\n'
                'Returning to start a new entry...',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () {
                  _redirectTimer?.cancel();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (_) => const UserDetailsScreen()),
                    (route) => route.isFirst,
                  );
                },
                child: const Text('Add another entry now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
