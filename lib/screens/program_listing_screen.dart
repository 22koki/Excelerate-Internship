import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../models/program.dart';
import '../routes/app_routes.dart';
import '../services/program_repository.dart';

class ProgramListingScreen extends StatefulWidget {
  const ProgramListingScreen({super.key});

  @override
  State<ProgramListingScreen> createState() =>
      _ProgramListingScreenState();
}

class _ProgramListingScreenState extends State<ProgramListingScreen> {
  late Future<List<Program>> _programsFuture;

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  void _loadPrograms() {
    _programsFuture = ProgramRepository().loadPrograms();
  }

  void _retryLoading() {
    setState(() {
      _loadPrograms();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ExScaffold(
      appBar: AppBar(
        title: Text(
          'Programs',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Program>>(
        future: _programsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(ExSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: ExSpacing.md),
                    Text(
                      'Failed to load programs',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: ExSpacing.sm),
                    Text(
                      'Please check your connection or try again.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: ExSpacing.md),
                    ElevatedButton.icon(
                      onPressed: _retryLoading,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final programs = snapshot.data ?? [];

          if (programs.isEmpty) {
            return const Center(
              child: Text('No programs are available.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(ExSpacing.md),
            itemCount: programs.length,
            itemBuilder: (context, index) {
              final program = programs[index];

              return Padding(
                padding: const EdgeInsets.only(
                  bottom: ExSpacing.md,
                ),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(ExSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          program.title,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: ExSpacing.sm),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: ExSpacing.sm),
                            Expanded(
                              child: Text(
                                'Starts: ${program.startDate}',
                                style: textTheme.bodyMedium?.copyWith(
                                  color:
                                      colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: ExSpacing.md),
                        Text(
                          program.description,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: ExSpacing.md),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.details,
                                arguments: program,
                              );
                            },
                            child: const Text('View Details'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}