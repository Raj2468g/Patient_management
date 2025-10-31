import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/patient.dart';

class PrescriptionScreen extends StatelessWidget {
  final Patient patient;
  const PrescriptionScreen({super.key, required this.patient});

  Future<void> _generateAndPrintPdf(BuildContext context) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Medical Prescription", style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 20),
            pw.Text("Patient: ${patient.name}", style: const pw.TextStyle(fontSize: 16)),
            pw.Text("Age: ${patient.age} years • Gender: ${patient.gender}"),
            pw.Text("Date: ${DateTime.now().toString().split(' ')[0]}"),
            pw.SizedBox(height: 30),
            pw.Text("Medications:", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Bullet(text: "Paracetamol 500mg - 1 tablet 3 times daily"),
            pw.Bullet(text: "Amoxicillin 250mg - 1 capsule 2 times daily"),
            pw.Bullet(text: "Ibuprofen 400mg - As needed for pain"),
            pw.SizedBox(height: 40),
            pw.Text("Notes: Take with food. Complete full course.", style: const pw.TextStyle(fontSize: 14)),
            pw.Spacer(),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text("Dr. Signature: ____________________", style: const pw.TextStyle(fontSize: 14)),
            ),
          ],
        ),
      ),
    );

    // Print directly
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Prescription_${patient.name.replaceAll(' ', '_')}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Prescription"),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _generateAndPrintPdf(context),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _generateAndPrintPdf(context), // Can be enhanced to share
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Patient: ${patient.name}", style: Theme.of(context).textTheme.titleLarge),
            Text("Age: ${patient.age} • ${patient.gender}"),
            const SizedBox(height: 30),
            const Text("Medications:", style: TextStyle(fontWeight: FontWeight.bold)),
            const Text("• Paracetamol 500mg - 3x daily"),
            const Text("• Amoxicillin 250mg - 2x daily"),
            const SizedBox(height: 20),
            const Text("Notes: Take with food. Complete full course."),
          ],
        ),
      ),
    );
  }
}