import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

import 'form_schema.dart';

class InspectionFormController extends ChangeNotifier {
  InspectionFormController() {
    for (final key in kHeaderLabels.keys) {
      headerControllers[key] = TextEditingController();
    }

    for (final section in kSections) {
      for (final field in section.fields) {
        switch (field.type) {
          case OmsFieldType.text:
          case OmsFieldType.number:
          case OmsFieldType.location:
            valueControllers[field.id] = TextEditingController();
            break;
          case OmsFieldType.boolean:
            boolValues[field.id] = false;
            break;
          case OmsFieldType.choice:
            choiceValues[field.id] = '';
            break;
          case OmsFieldType.image:
            imageValues[field.id] = null;
            break;
        }
      }
    }
  }

  final ImagePicker _imagePicker = ImagePicker();
  final Map<String, TextEditingController> headerControllers = {};
  final Map<String, TextEditingController> valueControllers = {};
  final Map<String, bool> boolValues = {};
  final Map<String, String> choiceValues = {};
  final Map<String, XFile?> imageValues = {};

  bool isSaving = false;
  bool isFetchingLocation = false;

  int get totalFields =>
      kHeaderLabels.length +
      kSections.fold<int>(0, (sum, section) => sum + section.fields.length);

  int get completedFields {
    var completed = 0;

    for (final controller in headerControllers.values) {
      if (controller.text.trim().isNotEmpty) {
        completed++;
      }
    }

    for (final section in kSections) {
      for (final field in section.fields) {
        switch (field.type) {
          case OmsFieldType.text:
          case OmsFieldType.number:
          case OmsFieldType.location:
            if (valueControllers[field.id]!.text.trim().isNotEmpty) {
              completed++;
            }
            break;
          case OmsFieldType.boolean:
            if (boolValues[field.id] == true) {
              completed++;
            }
            break;
          case OmsFieldType.choice:
            if ((choiceValues[field.id] ?? '').isNotEmpty) {
              completed++;
            }
            break;
          case OmsFieldType.image:
            if (imageValues[field.id] != null) {
              completed++;
            }
            break;
        }
      }
    }

    return completed;
  }

  double get progress => totalFields == 0 ? 0 : completedFields / totalFields;

  String get progressText =>
      '$completedFields of $totalFields fields completed';

  void markDirty() {
    notifyListeners();
  }

  void updateHeader(String key, String value) {
    headerControllers[key]!.text = value;
    notifyListeners();
  }

  void updateValue(String key, String value) {
    valueControllers[key]!.text = value;
    notifyListeners();
  }

  void toggleBoolean(String key) {
    boolValues[key] = !(boolValues[key] ?? false);
    notifyListeners();
  }

  void setChoice(String key, String value) {
    choiceValues[key] = value;
    notifyListeners();
  }

  Future<void> pickImage(String fieldId) async {
    final cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) {
      throw Exception('Camera permission is required to capture images.');
    }

    final image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (image == null) {
      return;
    }

    imageValues[fieldId] = await _processCapturedImage(image, fieldId);
    notifyListeners();
  }

  void removeImage(String fieldId) {
    imageValues[fieldId] = null;
    notifyListeners();
  }

  Future<void> updateCurrentLocation() async {
    isFetchingLocation = true;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Please enable location services.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission was denied.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      valueControllers['node_location']!.text =
          '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
    } finally {
      isFetchingLocation = false;
      notifyListeners();
    }
  }

  Future<String> saveExcel() async {
    isSaving = true;
    notifyListeners();

    try {
      await _ensureStoragePermission();
      final downloadsDirectory = await _resolveDownloadDirectory();
      final exportDirectory = Directory(
        p.join(downloadsDirectory.path, 'OMS_Exports'),
      );
      final imagesDirectory = Directory(p.join(exportDirectory.path, 'images'));
      final file = File(
        p.join(exportDirectory.path, 'oms_inspection_data.xlsx'),
      );

      await exportDirectory.create(recursive: true);
      await imagesDirectory.create(recursive: true);

      final workbook = await _openOrCreateWorkbook(file);
      final sheet = workbook['Inspection'];
      if (sheet.maxRows == 0) {
        sheet.appendRow(
          _columnHeaders.map((header) => TextCellValue(header)).toList(),
        );
      }

      final rowValues = await _buildSubmissionRow(imagesDirectory);
      sheet.appendRow(rowValues.map((value) => TextCellValue(value)).toList());

      final bytes = workbook.encode();
      if (bytes == null) {
        throw Exception('Excel file could not be generated.');
      }

      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<Excel> _openOrCreateWorkbook(File file) async {
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      final workbook = Excel.decodeBytes(bytes);
      workbook['Inspection'];
      return workbook;
    }

    final workbook = Excel.createExcel();
    workbook.rename('Sheet1', 'Inspection');
    return workbook;
  }

  Future<List<String>> _buildSubmissionRow(Directory imagesDirectory) async {
    final row = <String>[
      DateTime.now().toIso8601String(),
      headerControllers['name']!.text.trim(),
      headerControllers['chak_no']!.text.trim(),
      headerControllers['area']!.text.trim(),
      headerControllers['village_name']!.text.trim(),
    ];

    for (final section in kSections) {
      for (final field in section.fields) {
        row.add(await _valueForExport(field, imagesDirectory));
      }
    }

    return row;
  }

  List<String> get _columnHeaders {
    final headers = <String>[
      'Submitted At',
      'Name',
      'Chak No',
      'Area',
      'Village Name',
    ];

    for (final section in kSections) {
      for (final field in section.fields) {
        headers.add(
          '${section.process} | ${section.subProcess} | ${field.label}',
        );
      }
    }

    return headers;
  }

  Future<String> _valueForExport(
    ChecklistField field,
    Directory imagesDirectory,
  ) async {
    switch (field.type) {
      case OmsFieldType.text:
      case OmsFieldType.number:
      case OmsFieldType.location:
        return valueControllers[field.id]!.text.trim();
      case OmsFieldType.boolean:
        return boolValues[field.id] == true ? 'Yes' : 'No';
      case OmsFieldType.choice:
        return choiceValues[field.id] ?? '';
      case OmsFieldType.image:
        final image = imageValues[field.id];
        if (image == null) {
          return '';
        }
        return (await _copyImageToExportFolder(
          image,
          field,
          imagesDirectory,
        )).path;
    }
  }

  Future<File> _copyImageToExportFolder(
    XFile image,
    ChecklistField field,
    Directory imagesDirectory,
  ) async {
    final extension = p.extension(image.path).isEmpty
        ? '.jpg'
        : p.extension(image.path);
    final fileName =
        '${_safeFileName(field.id)}_${DateTime.now().millisecondsSinceEpoch}$extension';
    return File(image.path).copy(p.join(imagesDirectory.path, fileName));
  }

  Future<XFile> _processCapturedImage(XFile image, String fieldId) async {
    final sourceBytes = await image.readAsBytes();
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) {
      return image;
    }

    img.Image working = decoded;
    if (working.width > 1600) {
      working = img.copyResize(working, width: 1600);
    }

    final timestamp = DateTime.now();
    final stamp =
        '${timestamp.day.toString().padLeft(2, '0')}-'
        '${timestamp.month.toString().padLeft(2, '0')}-'
        '${timestamp.year} '
        '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}:'
        '${timestamp.second.toString().padLeft(2, '0')}';

    final font = img.arial24;
    final textWidth = stamp.length * 14;
    final boxHeight = 40;
    final x = 16;
    final y = working.height - boxHeight - 16;

    img.fillRect(
      working,
      x1: x - 8,
      y1: y - 8,
      x2: x + textWidth + 8,
      y2: y + boxHeight,
      color: img.ColorUint8.rgba(0, 0, 0, 170),
    );
    img.drawString(
      working,
      stamp,
      font: font,
      x: x,
      y: y,
      color: img.ColorUint8.rgb(255, 255, 255),
    );

    var quality = 90;
    List<int> jpgBytes = img.encodeJpg(working, quality: quality);
    while (jpgBytes.length > 700 * 1024 && quality > 35) {
      quality -= 5;
      jpgBytes = img.encodeJpg(working, quality: quality);
    }

    if (jpgBytes.length > 700 * 1024) {
      var resized = working;
      while (jpgBytes.length > 700 * 1024 && resized.width > 900) {
        resized = img.copyResize(
          resized,
          width: (resized.width * 0.85).round(),
        );
        jpgBytes = img.encodeJpg(resized, quality: quality);
      }
    }

    final tempDirectory = await getTemporaryDirectory();
    final processedFile = File(
      p.join(
        tempDirectory.path,
        '${_safeFileName(fieldId)}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ),
    );
    await processedFile.writeAsBytes(jpgBytes, flush: true);
    return XFile(processedFile.path);
  }

  Future<void> _ensureStoragePermission() async {
    if (!Platform.isAndroid) {
      return;
    }

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 30) {
      final status = await Permission.manageExternalStorage.request();
      if (!status.isGranted) {
        throw Exception(
          'Please allow file access permission to save in Downloads.',
        );
      }
      return;
    }

    final status = await Permission.storage.request();
    if (!status.isGranted) {
      throw Exception('Storage permission is required to save the Excel file.');
    }
  }

  Future<Directory> _resolveDownloadDirectory() async {
    if (Platform.isAndroid) {
      const primaryPath = '/storage/emulated/0/Download';
      final primaryDirectory = Directory(primaryPath);
      if (await primaryDirectory.exists()) {
        return primaryDirectory;
      }

      final externalDirectory = await getExternalStorageDirectory();
      if (externalDirectory != null) {
        return externalDirectory;
      }
    }

    return getApplicationDocumentsDirectory();
  }

  String _safeFileName(String input) {
    return input.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }

  @override
  void dispose() {
    for (final controller in headerControllers.values) {
      controller.dispose();
    }
    for (final controller in valueControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
