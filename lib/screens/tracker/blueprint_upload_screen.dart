import 'dart:io';
import '../../app/theme.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'tracker_screen.dart';

class _ScreenshotEntry {
  const _ScreenshotEntry.remote(this.source) : file = null;
  const _ScreenshotEntry.local(XFile image)
      : source = null,
        file = image;

  final String? source;
  final XFile? file;

  bool get isRemote => source != null;
  String get path => source ?? file!.path;
}

class BlueprintUploadScreen extends StatefulWidget {
  const BlueprintUploadScreen({super.key, this.blueprint});

  final TrackerBlueprint? blueprint;

  @override
  State<BlueprintUploadScreen> createState() => _BlueprintUploadScreenState();
}

class _BlueprintUploadScreenState extends State<BlueprintUploadScreen> {
  static Color get _background => EFBSTheme.background;
  static Color get _surface => EFBSTheme.surface;
  static const Color _accent = Color(0xFFF2C94C);
  static const Color _muted = Color(0xFF9CA3A8);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _codeController = TextEditingController();
  final _picker = ImagePicker();

  String _selectedRegion = 'Wuling';
  String _selectedArea = 'Main PAC';

  List<String> get _availableAreas => _selectedRegion == 'Valley-IV'
      ? const ['Main PAC', 'Sub PAC', 'Central Valley']
      : const ['Main PAC', 'Sub PAC', 'Valley Pass'];
  // A single ordered list preserves the original order of remote and local images.
  final List<_ScreenshotEntry> _screenshots = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final blueprint = widget.blueprint;
    if (blueprint != null) {
      _nameController.text = blueprint.outputName;
      _descriptionController.text = blueprint.description;
      _codeController.text = blueprint.blueprintCode ?? '';
      _selectedRegion = blueprint.region;
      _selectedArea = blueprint.area;
      if (!_availableAreas.contains(_selectedArea)) {
        _selectedArea = _availableAreas.first;
      }
      _screenshots.addAll(blueprint.screenshots.map((path) {
        final isRemote = path.startsWith('http://') || path.startsWith('https://');
        return isRemote
            ? _ScreenshotEntry.remote(path)
            : _ScreenshotEntry.local(XFile(path));
      }));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _chooseScreenshots() async {
    final remaining = 10 - _screenshots.length;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can upload up to 10 photos.')),
      );
      return;
    }
    final images = await _picker.pickMultiImage(
      imageQuality: 88,
      maxWidth: 2400,
      limit: remaining,
    );
    if (images.isNotEmpty && mounted) {
      setState(() => _screenshots.addAll(images.take(remaining).map(_ScreenshotEntry.local)));
    }
  }

  void _removeScreenshot(int index) {
    setState(() => _screenshots.removeAt(index));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_screenshots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a factory screenshot.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final blueprint = TrackerBlueprint(
      id: widget.blueprint?.id ?? 'local-${DateTime.now().microsecondsSinceEpoch}',
      outputName: _nameController.text.trim(),
      area: _selectedArea,
      region: _selectedRegion,
      // Production fields are not editable in this form yet.
      // Preserve existing values instead of wiping them during an edit.
      machine: widget.blueprint?.machine ?? 'Not specified',
      craftTime: widget.blueprint?.craftTime ?? 'Not specified',
      materials: widget.blueprint?.materials ?? const [],
      description: _descriptionController.text.trim(),
      blueprintCode: _codeController.text.trim(),
      screenshotUrl: _screenshots.first.path,
      screenshotUrls: _screenshots.map((image) => image.path).toList(),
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
        title: Text(widget.blueprint == null ? 'Upload Blueprint' : 'Edit Blueprint'),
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
            _label('MAP / REGION', required: true),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedRegion,
              dropdownColor: _surface,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: _decoration('Select map / region'),
              items: const [
                DropdownMenuItem(value: 'Wuling', child: Text('Wuling')),
                DropdownMenuItem(value: 'Valley-IV', child: Text('Valley-IV')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedRegion = value;
                    if (!_availableAreas.contains(_selectedArea)) {
                      _selectedArea = _availableAreas.first;
                    }
                  });
                }
              },
            ),
            const SizedBox(height: 18),
            _label('PRODUCTION AREA', required: true),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('$_selectedRegion-$_selectedArea'),
              initialValue: _selectedArea,
              dropdownColor: _surface,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: _decoration('Select production area'),
              items: _availableAreas
                  .map((area) => DropdownMenuItem(value: area, child: Text(area)))
                  .toList(),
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
            _screenshotsPicker(),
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
                icon: Icon(widget.blueprint == null ? Icons.cloud_upload_outlined : Icons.save_outlined, size: 18),
                label: Text(
                  widget.blueprint == null ? 'SUBMIT BLUEPRINT' : 'SAVE CHANGES',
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

  Widget _screenshotsPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _screenshots.length >= 10
              ? null
              : _chooseScreenshots,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 112,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _accent.withValues(alpha: 0.35)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_photo_alternate_outlined, color: _accent, size: 30),
                const SizedBox(height: 7),
                Text(
                  _screenshots.length >= 10
                      ? 'Maximum 10 photos reached'
                      : 'Choose factory screenshots',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text('${_screenshots.length}/10 photos selected · You can select multiple images',
                  style: const TextStyle(color: _muted, fontSize: 9)),
              ],
            ),
          ),
        ),
        if (_screenshots.isNotEmpty) ...[
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _screenshots.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final screenshot = _screenshots[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: screenshot.isRemote
                        ? Image.network(
                            screenshot.path,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: _surface,
                              child: const Icon(Icons.broken_image_outlined, color: _muted),
                            ),
                          )
                        : Image.file(
                            File(screenshot.path),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: _surface,
                              child: const Icon(Icons.broken_image_outlined, color: _muted),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: InkWell(
                      onTap: () => _removeScreenshot(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 5,
                    bottom: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(5)),
                      child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 9)),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}
