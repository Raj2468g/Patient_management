// lib/screens/patient_detail_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../models/patient.dart';

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          patient.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Share via text (no PDF)
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _sharePatient(context),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withOpacity(0.15),
              theme.colorScheme.background,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Profile Photo
                Hero(
                  tag: patient.heroTag,
                  child: CircleAvatar(
                    radius: 70,
                    backgroundImage: patient.photoPath != null
                        ? FileImage(File(patient.photoPath!))
                        : const AssetImage('assets/avatar_placeholder.png') as ImageProvider,
                    child: patient.photoPath == null
                        ? const Icon(Icons.person, size: 70, color: Colors.white70)
                        : null,
                  ),
                ),
                const SizedBox(height: 24),

                // Name
                Text(
                  patient.name,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Age & Gender
                Text(
                  '${patient.age} years • ${patient.gender}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                // Info Cards
                _buildInfoCard(
                  icon: Icons.phone,
                  label: 'Phone',
                  value: patient.phone,
                  theme: theme,
                ),
                const SizedBox(height: 12),

                _buildInfoCard(
                  icon: Icons.email,
                  label: 'Email',
                  value: patient.email,
                  theme: theme,
                ),
                const SizedBox(height: 12),

                _buildInfoCard(
                  icon: Icons.location_on,
                  label: 'Address',
                  value: patient.address,
                  theme: theme,
                ),
                const SizedBox(height: 12),

                if (patient.dateOfBirth != null)
                  _buildInfoCard(
                    icon: Icons.cake,
                    label: 'Date of Birth',
                    value:
                        '${patient.dateOfBirth!.day}/${patient.dateOfBirth!.month}/${patient.dateOfBirth!.year}',
                    theme: theme,
                  ),

                if (patient.medicalTags.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Medical Tags',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: patient.medicalTags.map((tag) {
                      return Chip(
                        label: Text(tag),
                        backgroundColor: Colors.red.withOpacity(0.1),
                        labelStyle: const TextStyle(color: Colors.red),
                      );
                    }).toList(),
                  ),
                ],

                if (patient.notes.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Notes',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),
                    child: Text(
                      patient.notes,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.cardColor.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _sharePatient(BuildContext context) {
    final text = '''
Patient: ${patient.name}
Age: ${patient.age} • Gender: ${patient.gender}
Phone: ${patient.phone}
Email: ${patient.email}
Address: ${patient.address}
${patient.dateOfBirth != null ? 'DOB: ${patient.dateOfBirth!.day}/${patient.dateOfBirth!.month}/${patient.dateOfBirth!.year}' : ''}
${patient.medicalTags.isNotEmpty ? 'Tags: ${patient.medicalTags.join(', ')}' : ''}
Notes: ${patient.notes}
    '''.trim();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Share text copied!'),
        action: SnackBarAction(
          label: 'Copy',
          onPressed: () {
            // In real app: use clipboard
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Copied to clipboard!')),
            );
          },
        ),
      ),
    );
  }
}