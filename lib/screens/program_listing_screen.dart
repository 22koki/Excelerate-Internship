import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../models/program.dart';
import '../routes/app_routes.dart';
import '../services/program_repository.dart';

class ProgramListingScreen extends StatefulWidget {
  const ProgramListingScreen({super.key});

  /*
   * Compatibility list used by the current Home Screen.
   *
   * The Home Screen currently accesses:
   * ProgramListingScreen.programs[index]
   */
  static List<Program> programs = [];

  /*
   * Stores the shared loading operation so the JSON file is not loaded
   * repeatedly by different parts of the application.
   */
  static Future<List<Program>>? _sharedProgramsFuture;

  /// Loads programs from JSON and stores them in the shared list.
  static Future<List<Program>> loadPrograms() {
    _sharedProgramsFuture ??=
        ProgramRepository().loadPrograms().then((loadedPrograms) {
      programs = loadedPrograms;
      return loadedPrograms;
    });

    return _sharedProgramsFuture!;
  }

  /// Loads program data before the Home Screen is displayed.
  static Future<void> initializePrograms() async {
    await loadPrograms();
  }

  /// Clears the previous request and loads the JSON data again.
  static Future<List<Program>> reloadPrograms() {
    _sharedProgramsFuture = null;
    programs = [];

    return loadPrograms();
  }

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
    _programsFuture = ProgramListingScreen.loadPrograms();
  }

  void _retryLoading() {
    setState(() {
      _programsFuture = ProgramListingScreen.reloadPrograms();
    });
  }

  /*
   * Converts the program date into a clean format such as:
   * August 5, 2026
   *
   * This works whether startDate is a DateTime or a String.
   */
  String _formatStartDate(Object? startDate) {
    if (startDate == null) {
      return 'Date not available';
    }

    DateTime? parsedDate;

    if (startDate is DateTime) {
      parsedDate = startDate;
    } else {
      parsedDate = DateTime.tryParse(startDate.toString());
    }

    /*
     * If the date cannot be parsed, display its original value instead
     * of causing the screen to crash.
     */
    if (parsedDate == null) {
      return startDate.toString();
    }

    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final month = months[parsedDate.month - 1];

    return '$month ${parsedDate.day}, ${parsedDate.year}';
  }

  Future<void> _refreshPrograms() async {
    final refreshedPrograms =
        await ProgramListingScreen.reloadPrograms();

    if (!mounted) {
      return;
    }

    setState(() {
      _programsFuture = Future.value(refreshedPrograms);
    });
  }

  void _openProgramDetails(Program program) {
    Navigator.pushNamed(
      context,
      AppRoutes.details,
      arguments: program,
    );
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
          /*
           * Loading state
           */
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: ExSpacing.md),
                  Text(
                    'Loading programs...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          /*
           * Error state
           */
          if (snapshot.hasError) {
            return Center(
              child: SingleChildScrollView(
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
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: ExSpacing.sm),
                    Text(
                      'The program information could not be loaded. '
                      'Please try again.',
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

          /*
           * Empty state
           */
          if (programs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(ExSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 48,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: ExSpacing.md),
                    Text(
                      'No programs are available.',
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          /*
           * Loaded state
           */
          return RefreshIndicator(
            onRefresh: _refreshPrograms,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(ExSpacing.md),
              itemCount: programs.length,
              separatorBuilder: (context, index) {
                return const SizedBox(height: ExSpacing.md);
              },
              itemBuilder: (context, index) {
                final program = programs[index];
                final formattedDate =
                    _formatStartDate(program.startDate);

                return Card(
                  clipBehavior: Clip.antiAlias,
                  margin: EdgeInsets.zero,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: ExSpacing.sm),
                            Expanded(
                              child: Text(
                                'Starts: $formattedDate',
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
                              _openProgramDetails(program);
                            },
                            child: const Text('View Details'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}