import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'tracker_screen.dart';

class BlueprintUploadScreen extends StatefulWidget {
  const BlueprintUploadScreen({super.key});

  @override
  State<BlueprintUploadScreen> createState() => _BlueprintUploadScreenState();
}

class _BlueprintUploadScreenState extends State<BlueprintUploadScreen> {
  static const Color _background = Color(0xFF101214);
  static const Color _surface = Color(0xFF1B1F22);
  static const Color _raised = Color(0xFF252B2F);
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _codeController = TextEditingController();
  final _picker = ImagePicker();

  String _selectedArea = 'Main PAC';
  XFile? _screenshot;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _chooseScreenshot() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 2400,
    );
    if (image != null && mounted) {
      setState(() => _screenshot = image);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_screenshot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a factory screenshot.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final blueprint = TrackerBlueprint(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      outputName: _nameController.text.trim(),
      area: _selectedArea,
      machine: 'Not specified',
      craftTime: 'Not specified',
      materials: const [],
      description: _descriptionController.text.trim(),
      blueprintCode: _codeController.text.trim(),
      screenshotUrl: _screenshot!.path,
    );
    Navigator.of(context).pop(blueprint);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        title: const Text('Upload Blueprint'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            _intro(),
            const SizedBox(height: 22),
            _label('BLUEPRINT NAME', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: _decoration('Enter blueprint name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Blueprint name is required.'
                  : null,
            ),
            const SizedBox(height: 18),
            _label('PRODUCTION AREA', required: true),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedArea,
              dropdownColor: _surface,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: _decoration('Select production area'),
              items: const [
                DropdownMenuItem(value: 'Main PAC', child: Text('Main PAC')),
                DropdownMenuItem(value: 'Sub PAC', child: Text('Sub PAC')),
                DropdownMenuItem(value: 'Valley Pass', child: Text('Valley Pass')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _selectedArea = value);
              },
            ),
            const SizedBox(height: 18),
            _label('DESCRIPTION', required: false),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: _decoration('Describe your blueprint (optional)'),
            ),
            const SizedBox(height: 18),
            _label('FACTORY SCREENSHOT', required: true),
            const SizedBox(height: 8),
            _screenshotPicker(),
            const SizedBox(height: 18),
            _label('BLUEPRINT CODE', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _codeController,
              minLines: 4,
              maxLines: 8,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontFamily: 'monospace',
              ),
              decoration: _decoration('Paste your in-game blueprint code'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Blueprint code is required.'
                  : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: _background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                label: const Text(
                  'SUBMIT BLUEPRINT',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Frontend preview: submitted blueprints are kept in this screen session only. Account upload and permanent storage will be connected to the backend later.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 9, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _intro() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _accent.withValues(alpha: 0.2)),
      ),
      child: const Text(
        'Share your factory layout with the community. Add a screenshot and the blueprint code so other players can view and copy it.',
        style: TextStyle(color: _muted, fontSize: 10, height: 1.5),
      ),
    );
  }

  Widget _label(String text, {required bool required}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            color: _accent,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.7,
          ),
        ),
        if (required) ...[
          const SizedBox(width: 5),
          const Text('*', style: TextStyle(color: Colors.redAccent, fontSize: 11)),
        ] else ...[
          const SizedBox(width: 7),
          const Text('(OPTIONAL)', style: TextStyle(color: _muted, fontSize: 8)),
        ],
      ],
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted, fontSize: 10),
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.all(13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _accent),
      ),
    );
  }

  Widget _screenshotPicker() {
    return InkWell(
      onTap: _chooseScreenshot,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 190,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _screenshot == null
                ? Colors.white.withValues(alpha: 0.1)
                : _accent.withValues(alpha: 0.55),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _screenshot == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, color: _accent, size: 34),
                  SizedBox(height: 9),
                  Text(
                    'Choose factory screenshot',
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 5),
                  Text('Tap to select an image from your device', style: TextStyle(color: _muted, fontSize: 9)),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(_screenshot!.path), fit: BoxFit.contain),
                  Positioned(
                    right: 9,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: _background.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.edit, color: _accent, size: 16),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
