import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:glassmorphism/glassmorphism.dart';
import '../models/patient.dart';
import '../providers/patient_provider.dart';
import '../screens/patient_detail_screen.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;

  const PatientCard({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GlassmorphicContainer(
        width: double.infinity,
        height: 160,
        borderRadius: 20,
        blur: 20,
        alignment: Alignment.center,
        border: 2,
        linearGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(isDark ? 0.1 : 0.2),
            Colors.white.withOpacity(isDark ? 0.05 : 0.1),
          ],
        ),
        borderGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.5),
            Colors.white.withOpacity(0.2),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 600),
                  pageBuilder: (_, __, ___) => PatientDetailScreen(patient: patient),
                  transitionsBuilder: (_, a, __, c) =>
                      FadeTransition(opacity: a, child: c),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Hero Avatar
                  Hero(
                    tag: patient.heroTag,
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        patient.name.isNotEmpty ? patient.name[0].toUpperCase() : '?',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Hero(
                          tag: '${patient.heroTag}-name',
                          child: Material(
                            color: Colors.transparent,
                            child: Text(
                              patient.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(FontAwesomeIcons.cakeCandles, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text('${patient.age} yrs', style: theme.textTheme.bodyMedium),
                            const SizedBox(width: 12),
                            Icon(
                              patient.gender == 'Male'
                                  ? FontAwesomeIcons.mars
                                  : patient.gender == 'Female'
                                      ? FontAwesomeIcons.venus
                                      : FontAwesomeIcons.venusMars,
                              size: 14,
                              color: patient.gender == 'Male'
                                  ? Colors.blue
                                  : patient.gender == 'Female'
                                      ? Colors.pink
                                      : Colors.purple,
                            ),
                            const SizedBox(width: 4),
                            Text(patient.gender, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (patient.phone.isNotEmpty)
                          Row(
                            children: [
                              Icon(Icons.phone, size: 16, color: Colors.green),
                              const SizedBox(width: 6),
                              Text(
                                patient.phone,
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white70),
                    color: theme.cardColor.withOpacity(0.9),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _showDeleteDialog(context);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red[400]),
                            const SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red[400])),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Patient?'),
        content: Text('Remove ${patient.name} permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<PatientProvider>().deletePatient(patient.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}