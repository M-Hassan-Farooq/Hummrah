import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/driver_license_submission.dart';
import '../../services/license_ocr_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/image_upload_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

/// Reusable two-stage license entry and manual-review submission screen.
class DriverLicenseScreen extends StatefulWidget {
  const DriverLicenseScreen({
    super.key,
    required this.accountName,
    required this.onSubmit,
    this.initialSubmission,
    this.progressStep,
  });

  final String accountName;
  final ValueChanged<DriverLicenseSubmission> onSubmit;
  final DriverLicenseSubmission? initialSubmission;
  final int? progressStep;

  @override
  State<DriverLicenseScreen> createState() => _DriverLicenseScreenState();
}

class _DriverLicenseScreenState extends State<DriverLicenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _numberController;
  final _expiryController = TextEditingController();
  DateTime? _expiryDate;
  String? _expiryError;
  String? _frontPhotoPath;
  String? _backPhotoPath;
  OcrComparison? _comparison;
  bool _isChecking = false;
  bool _photoUnclear = false;
  bool _photoTooSmall = false;
  bool _showedPhotoTips = false;
  int _scanRevision = 0;
  bool _showDetails = true;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSubmission;
    _numberController = TextEditingController(text: initial?.number ?? '');
    _expiryDate = initial?.expiryDate;
    if (_expiryDate != null) _expiryController.text = _dateText(_expiryDate!);
    _frontPhotoPath = initial?.frontPhotoPath;
    _backPhotoPath = initial?.backPhotoPath;
    if (_expiryDate != null && _isExpired(_expiryDate!)) {
      _expiryError = 'This license has expired. Enter a future expiry date.';
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  bool _isExpired(DateTime date) {
    final expiry = DateUtils.dateOnly(date);
    final today = DateUtils.dateOnly(DateTime.now());
    return expiry.isBefore(today);
  }

  String _dateText(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> _pickExpiryDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final existing = _expiryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: existing != null && !DateUtils.dateOnly(existing).isBefore(today)
          ? existing
          : today,
      firstDate: today,
      lastDate: DateTime(today.year + 30, today.month, today.day),
      helpText: 'Select license expiry date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _expiryDate = DateUtils.dateOnly(picked);
      _expiryController.text = _dateText(_expiryDate!);
      _expiryError = _isExpired(picked)
          ? 'This license has expired. Enter a future expiry date.'
          : null;
      _comparison = null;
    });
  }

  Future<void> _continueToPhoto() async {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    final date = _parseTypedDate(_expiryController.text);
    final dateError = date == null
        ? 'Enter a valid date as DD/MM/YYYY.'
        : _isExpired(date)
            ? 'This license has expired. Enter a future expiry date.'
            : null;
    setState(() {
      _expiryDate = date;
      _expiryError = dateError;
    });
    if (!valid || dateError != null) return;

    setState(() => _showDetails = false);
    final frontPath = _frontPhotoPath;
    if (frontPath != null) await _runOcr(File(frontPath));
  }

  DateTime? _parseTypedDate(String value) {
    final match = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{2}|\d{4})$')
        .firstMatch(value.trim());
    if (match == null) return null;
    final day = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    var year = int.tryParse(match.group(3)!);
    if (day == null || month == null || year == null) return null;
    if (match.group(3)!.length == 2) year += year < 70 ? 2000 : 1900;
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return DateUtils.dateOnly(parsed);
  }

  Future<void> _runOcr(File file) async {
    final revision = ++_scanRevision;
    setState(() {
      _isChecking = true;
      _comparison = null;
    });
    try {
      final dimensions = await _imageDimensions(file);
      if (!mounted || revision != _scanRevision) return;
      if (dimensions != null && (dimensions.$1 < 800 || dimensions.$2 < 800)) {
        setState(() {
          _frontPhotoPath = null;
          _photoUnclear = true;
          _photoTooSmall = true;
          _comparison = null;
        });
        return;
      }
      final result = await LicenseOcrService.scan(file);
      if (!mounted || revision != _scanRevision) return;
      final rawText = result.rawText;
      // A native OCR failure has no text at all; keep that path quiet and let
      // the user submit for manual review. A completed but weak scan is warned.
      final unclear = rawText != null &&
          (rawText.replaceAll(RegExp(r'\s'), '').length < 15 ||
              !RegExp(r'\d').hasMatch(rawText));
      if (!result.hasReadableFields) {
        setState(() {
          _comparison = null;
          _photoUnclear = unclear;
          _photoTooSmall = false;
        });
        return;
      }
      final expiry = _expiryDate;
      if (expiry == null) return;
      final comparison = LicenseOcrService.compare(
        _numberController.text.trim(),
        _dateText(expiry),
        widget.accountName,
        result,
      );
      setState(() {
        _comparison = comparison;
        _photoUnclear = unclear || !comparison.licenseNumber.found ||
            !comparison.expiryDate.found || !comparison.name.found;
        _photoTooSmall = false;
      });
    } catch (_) {
      // A scan failure quietly falls back to manual review.
      if (mounted && revision == _scanRevision) {
        setState(() {
          _comparison = null;
          _photoUnclear = false;
        });
      }
    } finally {
      if (mounted && revision == _scanRevision) {
        setState(() => _isChecking = false);
      }
    }
  }

  Future<(int, int)?> _imageDimensions(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        final frame = await codec.getNextFrame();
        final int width = frame.image.width;
        final int height = frame.image.height;
        return (width, height);
      } finally {
        codec.dispose();
      }
    } catch (_) {
      return null;
    }
  }

  Future<void> _showPhotoTips() async {
    _showedPhotoTips = true;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.space16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              height: 118,
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFF263238), borderRadius: BorderRadius.circular(16)),
              child: Center(child: Container(
                width: 210, height: 82,
                decoration: BoxDecoration(color: const Color(0xFFECEFF1), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 3)),
                child: const Stack(children: [
                  Center(child: Icon(Icons.badge_outlined, size: 42, color: Color(0xFF455A64))),
                  Positioned(left: 10, top: 8, child: Icon(Icons.crop_free, size: 16)),
                  Positioned(right: 10, bottom: 8, child: Icon(Icons.crop_free, size: 16)),
                ]),
              )),
            ),
            const SizedBox(height: AppTheme.space12),
            Text('Get a clear license photo', style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: AppTheme.space8),
            const _TipLine('Place the license on a flat, dark surface.'),
            const _TipLine('Use good lighting.'),
            const _TipLine('Avoid glare and shadows.'),
            const _TipLine('Keep all 4 corners and all text visible.'),
            const SizedBox(height: AppTheme.space12),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: () => Navigator.pop(sheetContext, ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined), label: const Text('Take photo'),
            )),
            TextButton.icon(
              onPressed: () => Navigator.pop(sheetContext, ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined), label: const Text('Choose from gallery'),
            ),
          ]),
        ),
      ),
    );
    if (source != null) await _pickFrontPhoto(source);
  }

  Future<void> _pickFrontPhoto(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 85, maxWidth: 2400);
      if (picked == null || !mounted) return;
      setState(() {
        _frontPhotoPath = picked.path;
        _photoUnclear = false;
        _photoTooSmall = false;
      });
      await _runOcr(File(picked.path));
    } catch (_) {
      if (mounted) AppSnackbar.showError(context, 'Could not read that photo. Try another one.');
    }
  }

  Future<void> _retakePhoto() async {
    if (!_showedPhotoTips) {
      await _showPhotoTips();
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked == null || !mounted) return;
      setState(() => _frontPhotoPath = picked.path);
      await _runOcr(File(picked.path));
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(context, 'Could not read that photo. Try another one.');
      }
    }
  }

  void _submitForManualReview() {
    final frontPath = _frontPhotoPath;
    final expiry = _expiryDate;
    if (frontPath == null || expiry == null) {
      AppSnackbar.showError(context, 'Add the front of your license first.');
      return;
    }
    widget.onSubmit(
      DriverLicenseSubmission(
        number: _numberController.text.trim(),
        expiryDate: expiry,
        frontPhotoPath: frontPath,
        backPhotoPath: _backPhotoPath,
        ocrMatch: _comparison?.ocrMatch ?? false,
        nameMatch: _comparison?.nameMatch ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: _showDetails ? 'Back' : 'Edit license details',
          onPressed: () {
            if (_showDetails) {
              Navigator.pop(context);
            } else {
              setState(() => _showDetails = true);
            }
          },
          icon: Icon(_showDetails ? Icons.arrow_back_rounded : Icons.edit_outlined),
        ),
        title: Text(_showDetails ? 'License Details' : 'License Photo'),
      ),
      body: DismissKeyboard(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.horizontalPadding,
                vertical: AppTheme.space16,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppTheme.maxFormWidth),
                child: _showDetails ? _buildDetailsStage(context) : _buildPhotoStage(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsStage(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.progressStep != null) ...[
            StepProgressBar(currentStep: widget.progressStep!, totalSteps: 7),
            const SizedBox(height: AppTheme.space24),
          ],
          Text('Enter your license details',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppTheme.space8),
          Text(
            'We’ll check these details against the front photo. You can still submit for manual review if OCR cannot read it.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppTheme.space24),
          CustomTextField(
            controller: _numberController,
            label: 'License number',
            hint: 'Enter the number printed on your license',
            prefixIcon: Icons.badge_outlined,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            validator: (value) => (value ?? '').trim().isEmpty
                ? 'Enter your license number.'
                : null,
            onChanged: (_) => setState(() => _comparison = null),
          ),
          const SizedBox(height: AppTheme.space16),
          TextField(
            controller: _expiryController,
            keyboardType: TextInputType.datetime,
            maxLength: 10,
            decoration: InputDecoration(
              labelText: 'Expiry date',
              hintText: 'DD/MM/YYYY',
              prefixIcon: const Icon(Icons.calendar_month_outlined),
              suffixIcon: IconButton(
                tooltip: 'Choose expiry date',
                onPressed: _pickExpiryDate,
                icon: const Icon(Icons.edit_calendar_outlined),
              ),
              errorText: _expiryError,
              counterText: '',
            ),
            onChanged: (value) {
              final date = _parseTypedDate(value);
              setState(() {
                _expiryDate = date;
                _expiryError = date != null && _isExpired(date)
                    ? 'This license has expired. Enter a future expiry date.'
                    : null;
                _comparison = null;
              });
            },
          ),
          const SizedBox(height: AppTheme.space24),
          PrimaryButton(text: 'Continue to photo', onPressed: _continueToPhoto),
        ],
      ),
    );
  }

  Widget _buildPhotoStage(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.progressStep != null) ...[
          StepProgressBar(currentStep: widget.progressStep!, totalSteps: 7),
          const SizedBox(height: AppTheme.space24),
        ],
        Text('Add your license photo',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppTheme.space8),
        Text(
          'Use a clear photo of the front. The back is optional.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppTheme.space16),
        if (_frontPhotoPath == null)
          OutlinedButton.icon(
            onPressed: () => _showedPhotoTips ? _retakePhoto() : _showPhotoTips(),
            icon: const Icon(Icons.add_a_photo_outlined), label: const Text('Add photo'),
          )
        else ...[
          GestureDetector(
            onTap: () => showDialog<void>(context: context, builder: (dialogContext) => Dialog(
              child: InteractiveViewer(child: Image.file(File(_frontPhotoPath!), fit: BoxFit.contain)),
            )),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              child: Image.file(File(_frontPhotoPath!), width: double.infinity, height: 230, fit: BoxFit.cover),
            ),
          ),
          const Padding(padding: EdgeInsets.only(top: 6), child: Text('Make sure the text is sharp and readable.')),
          Align(alignment: Alignment.centerLeft, child: TextButton(
            onPressed: _showPhotoTips, child: const Text('Photo tips'),
          )),
          Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(
            onPressed: () => _showedPhotoTips ? _retakePhoto() : _showPhotoTips(),
            icon: const Icon(Icons.refresh_rounded), label: const Text('Retake / Change photo'),
          )),
        ],
        if (_photoUnclear && !_isChecking) ...[
          const SizedBox(height: AppTheme.space12),
          _buildUnclearCard(),
        ],
        if (_isChecking) ...[
          const SizedBox(height: AppTheme.space16),
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: AppTheme.space8),
          const Text('Checking your license...', textAlign: TextAlign.center),
        ],
        if (!_isChecking && _comparison != null) ...[
          const SizedBox(height: AppTheme.space16),
          _buildResultCard(context, _comparison!),
        ],
        const SizedBox(height: AppTheme.space16),
        ImageUploadCard(
          title: 'Back of license (optional)',
          subtitle: 'Add the back if it has extra details',
          imagePath: _backPhotoPath,
          onImageSelected: (path) => setState(() => _backPhotoPath = path),
        ),
        const SizedBox(height: AppTheme.space24),
        PrimaryButton(
          text: 'Submit for manual review',
          onPressed: _isChecking || _frontPhotoPath == null
              ? null
              : _submitForManualReview,
        ),
      ],
    );
  }

  Widget _buildUnclearCard() => Container(
    padding: const EdgeInsets.all(AppTheme.space16),
    decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: .15), borderRadius: BorderRadius.circular(AppTheme.borderRadius)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_photoTooSmall
          ? 'This photo is too small to read. Please retake it at a higher resolution.'
          : 'This photo looks blurry or hard to read. Retake it for faster approval.'),
      const SizedBox(height: AppTheme.space8),
      FilledButton(onPressed: _retakePhoto, child: const Text('Retake photo')),
      if (!_photoTooSmall)
        TextButton(onPressed: () => setState(() => _photoUnclear = false), child: const Text('Use this photo anyway')),
    ]),
  );

  Widget _buildResultCard(BuildContext context, OcrComparison comparison) {
    final isMatched = comparison.allMatched;
    const matchedColor = Color(0xFF2E7D32);
    final color = isMatched ? matchedColor : AppColors.error;
    return Container(
      padding: const EdgeInsets.all(AppTheme.space16),
      decoration: BoxDecoration(
        color: isMatched
            ? matchedColor.withValues(alpha: 0.08)
            : AppColors.softSurface,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: isMatched ? matchedColor : AppColors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isMatched ? 'Details matched' : 'Some details need a closer look',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color),
          ),
          const SizedBox(height: AppTheme.space12),
          _MatchRow(label: 'License number', match: comparison.licenseNumber),
          _MatchRow(label: 'Expiry date', match: comparison.expiryDate),
          _MatchRow(label: 'Name', match: comparison.name),
          if (!isMatched) ...[
            const SizedBox(height: AppTheme.space8),
            const Text(
              'You can retake the photo, edit your details, or continue with manual review.',
            ),
            const SizedBox(height: AppTheme.space8),
            Wrap(
              spacing: AppTheme.space8,
              children: [
                OutlinedButton.icon(
                  onPressed: _retakePhoto,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retake photo'),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showDetails = true),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit my details'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TipLine extends StatelessWidget {
  const _TipLine(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [const Icon(Icons.check_circle_outline, size: 18), const SizedBox(width: 8), Expanded(child: Text(text))]),
  );
}

class _MatchRow extends StatelessWidget {
  const _MatchRow({required this.label, required this.match});

  final String label;
  final OcrFieldMatch match;

  @override
  Widget build(BuildContext context) {
    const matchedColor = Color(0xFF2E7D32);
    final color = match.matched ? matchedColor : AppColors.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            match.matched ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: color,
            size: 19,
          ),
          const SizedBox(width: AppTheme.space8),
          Expanded(child: Text(label)),
          Text(match.matched ? 'Matched' : 'Not matched'),
        ],
      ),
    );
  }
}
