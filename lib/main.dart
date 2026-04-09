import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'form_schema.dart';
import 'inspection_form_controller.dart';

void main() {
  runApp(const OmsInspectionApp());
}

class OmsInspectionApp extends StatelessWidget {
  const OmsInspectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InspectionFormController(),
      child: MaterialApp(
        title: 'OMS Inspection',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E5AA8),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF4F7FC),
          cardTheme: const CardThemeData(
            color: Colors.white,
            margin: EdgeInsets.zero,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD0DBEB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFF1E5AA8),
                width: 1.4,
              ),
            ),
          ),
          useMaterial3: true,
        ),
        home: const InspectionFormPage(),
      ),
    );
  }
}

class InspectionFormPage extends StatelessWidget {
  const InspectionFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<InspectionFormController>();
    final groupedSections = <String, List<ChecklistSection>>{};
    for (final section in kSections) {
      groupedSections.putIfAbsent(section.process, () => []).add(section);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('OMS Inspection Form'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _ProgressCard(controller: controller),
          const SizedBox(height: 16),
          _HeaderCard(controller: controller),
          const SizedBox(height: 16),
          ...groupedSections.entries.map(
            (entry) =>
                _ProcessGroupCard(process: entry.key, sections: entry.value),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: controller.isSaving
                ? null
                : () async {
                    try {
                      final path = await context
                          .read<InspectionFormController>()
                          .saveExcel();
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Excel saved to $path'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } catch (error) {
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Unable to save Excel: $error'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Theme.of(context).colorScheme.error,
                        ),
                      );
                    }
                  },
            icon: controller.isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
            label: Text(
              controller.isSaving ? 'Saving...' : 'Save Excel to Downloads',
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessGroupCard extends StatelessWidget {
  const _ProcessGroupCard({required this.process, required this.sections});

  final String process;
  final List<ChecklistSection> sections;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ExpansionTile(
        initiallyExpanded: true,
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          process,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF173A67),
          ),
        ),
        subtitle: Text(
          '${sections.length} sub-process${sections.length == 1 ? '' : 'es'}',
          style: const TextStyle(
            color: Color(0xFF5A6F8E),
            fontWeight: FontWeight.w600,
          ),
        ),
        children: sections
            .map((section) => _SectionCard(section: section))
            .toList(),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.controller});

  final InspectionFormController controller;

  @override
  Widget build(BuildContext context) {
    final percentage = (controller.progress * 100).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E5AA8), Color(0xFF4A8BD8)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Form Progress',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            controller.progressText,
            style: const TextStyle(color: Color(0xFFDCE8FA)),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: controller.progress,
              minHeight: 10,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.controller});

  final InspectionFormController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Site Details',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF173A67),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFE9F1FC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Fill the site information first, then complete the checklist sections and capture images where required.',
                style: TextStyle(color: Color(0xFF365C90)),
              ),
            ),
            const SizedBox(height: 16),
            ...kHeaderLabels.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: controller.headerControllers[entry.key],
                  onChanged: (_) => controller.markDirty(),
                  decoration: InputDecoration(labelText: entry.value),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final ChecklistSection section;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: const Color(0xFFF8FBFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFD8E2F0)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          section.subProcess,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        children: section.fields
            .map((field) => _FieldTile(field: field))
            .toList(),
      ),
    );
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({required this.field});

  final ChecklistField field;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<InspectionFormController>();

    switch (field.type) {
      case OmsFieldType.text:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: controller.valueControllers[field.id],
            onChanged: (_) => controller.markDirty(),
            maxLines: field.label == 'Remark' ? 3 : 1,
            decoration: InputDecoration(labelText: field.label),
          ),
        );
      case OmsFieldType.number:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: controller.valueControllers[field.id],
            onChanged: (_) => controller.markDirty(),
            keyboardType: TextInputType.numberWithOptions(
              decimal: field.allowDecimal,
            ),
            decoration: InputDecoration(labelText: field.label),
          ),
        );
      case OmsFieldType.choice:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DropdownButtonFormField<String>(
            initialValue: (controller.choiceValues[field.id] ?? '').isEmpty
                ? null
                : controller.choiceValues[field.id],
            decoration: InputDecoration(labelText: field.label),
            items: field.options
                .map(
                  (option) => DropdownMenuItem<String>(
                    value: option,
                    child: Text(option),
                  ),
                )
                .toList(),
            onChanged: (value) => controller.setChoice(field.id, value ?? ''),
          ),
        );
      case OmsFieldType.boolean:
        final checked = controller.boolValues[field.id] ?? false;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => controller.toggleBoolean(field.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: checked ? const Color(0xFFF2F7FF) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: checked
                      ? const Color(0xFF80A9DD)
                      : const Color(0xFFD6E0EF),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      field.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ),
                  Checkbox(
                    value: checked,
                    onChanged: (_) => controller.toggleBoolean(field.id),
                    activeColor: const Color(0xFF1E5AA8),
                  ),
                ],
              ),
            ),
          ),
        );
      case OmsFieldType.location:
        final coordinates = controller.valueControllers[field.id]!.text.trim();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD6E0EF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF1E1E1E)),
                  ),
                  child: Text(
                    field.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  coordinates.isEmpty
                      ? 'Coordinates not captured yet'
                      : coordinates,
                  style: TextStyle(
                    color: coordinates.isEmpty
                        ? const Color(0xFF6A778A)
                        : const Color(0xFF173A67),
                    fontWeight: coordinates.isEmpty
                        ? FontWeight.w400
                        : FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: controller.isFetchingLocation
                      ? null
                      : () async {
                          try {
                            await context
                                .read<InspectionFormController>()
                                .updateCurrentLocation();
                          } catch (error) {
                            if (!context.mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Unable to fetch location: $error',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                  icon: controller.isFetchingLocation
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: Text(
                    controller.isFetchingLocation
                        ? 'Getting location...'
                        : 'Use current location',
                  ),
                ),
              ],
            ),
          ),
        );
      case OmsFieldType.image:
        final image = controller.imageValues[field.id];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD6E0EF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF1FB),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.image_outlined,
                        color: Color(0xFF1E5AA8),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        field.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFE),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDCE6F3)),
                  ),
                  child: image == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 38,
                              color: Color(0xFF6C87AC),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No image selected',
                              style: TextStyle(color: Color(0xFF6C87AC)),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(
                            File(image.path),
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                if (image != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      image.name,
                      style: const TextStyle(
                        color: Color(0xFF5B6D87),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context
                            .read<InspectionFormController>()
                            .pickImage(field.id),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(image == null ? 'Capture' : 'Retake'),
                      ),
                    ),
                    if (image != null) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => context
                              .read<InspectionFormController>()
                              .removeImage(field.id),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
    }
  }
}
