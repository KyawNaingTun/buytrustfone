import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/models/device_model.dart';
import '../../domain/providers/device_provider.dart';
import '../widgets/location_pickers.dart';

class CreateDeviceScreen extends ConsumerStatefulWidget {
  const CreateDeviceScreen({super.key});

  @override
  ConsumerState<CreateDeviceScreen> createState() => _CreateDeviceScreenState();
}

class _CreateDeviceScreenState extends ConsumerState<CreateDeviceScreen> {
  final _basicsFormKey = GlobalKey<FormState>();
  final _pricingFormKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _ramController = TextEditingController();
  final _storageController = TextEditingController();
  final _batteryController = TextEditingController();
  final _cameraController = TextEditingController();
  final _displayController = TextEditingController();
  final _processorController = TextEditingController();

  final _priceController = TextEditingController();
  final _storeWarrantyMonthsController = TextEditingController(text: '0');

  String? _brandId;
  String? _categoryId;
  String? _conditionId;
  int? _countryId;
  int? _stateId;
  int? _cityId;
  String _warranty = 'none';
  bool _hasCertificate = false;

  final _images = <XFile>[];
  final _imagePicker = ImagePicker();

  int _currentStep = 0;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    _ramController.dispose();
    _storageController.dispose();
    _batteryController.dispose();
    _cameraController.dispose();
    _displayController.dispose();
    _processorController.dispose();
    _priceController.dispose();
    _storeWarrantyMonthsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 90,
    );
    if (picked == null) return;
    setState(() => _images.add(picked));
  }

  void _showImagePickerSheet() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.createPickCamera),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.createPickGallery),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        final basicsValid =
            _basicsFormKey.currentState?.validate() ?? false;
        if (!basicsValid) return false;
        if (_countryId == null || _stateId == null || _cityId == null) {
          _snack(AppLocalizations.of(context).createValidationLocationRequired);
          return false;
        }
        return true;
      case 1:
        return true;
      case 2:
        return _pricingFormKey.currentState?.validate() ?? false;
      case 3:
        if (_images.isEmpty) {
          _snack(AppLocalizations.of(context).createValidationImageRequired);
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  Future<void> _submit() async {
    if (!_validateCurrentStep()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _snack(AppLocalizations.of(context).createSignInRequired);
      return;
    }

    setState(() => _submitting = true);
    try {
      final repo = ref.read(deviceRepositoryProvider);
      final lang = ref.read(langProvider);
      final specs = DeviceSpecsModel(
        ram: _nullIfEmpty(_ramController.text),
        storage: _nullIfEmpty(_storageController.text),
        battery: _nullIfEmpty(_batteryController.text),
        camera: _nullIfEmpty(_cameraController.text),
        display: _nullIfEmpty(_displayController.text),
        processor: _nullIfEmpty(_processorController.text),
      );

      final createResult = await repo.createDevice(
        sellerId: user.id,
        title: _titleController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        lang: lang,
        countryId: _countryId!,
        stateId: _stateId!,
        cityId: _cityId!,
        brandId: _brandId,
        model: _nullIfEmpty(_modelController.text),
        year: int.tryParse(_yearController.text.trim()),
        description: _nullIfEmpty(_descriptionController.text),
        categoryId: _categoryId,
        conditionId: _conditionId,
        specifications: _hasAnySpec(specs) ? specs : null,
        warranty: _warranty,
        storeWarrantyMonths:
            int.tryParse(_storeWarrantyMonthsController.text.trim()) ?? 0,
        hasCertificate: _hasCertificate,
      );

      final device = createResult.getOrElse(
        (failure) => throw AppException(failure.message),
      );

      final uploadResult = await repo.uploadDeviceImages(
        deviceId: device.id,
        localPaths: _images.map((x) => x.path).toList(),
      );
      uploadResult.getOrElse(
        (failure) => throw AppException(failure.message),
      );

      ref.invalidate(activeDevicesProvider);
      ref.invalidate(devicesBySellerProvider(user.id));

      if (!mounted) return;
      _snack(AppLocalizations.of(context).createSubmitted);
      context.go('/my-devices');
    } on AppException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String? _nullIfEmpty(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool _hasAnySpec(DeviceSpecsModel s) {
    return s.ram != null ||
        s.storage != null ||
        s.battery != null ||
        s.camera != null ||
        s.display != null ||
        s.processor != null;
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brandsAsync = ref.watch(brandsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final conditionsAsync = ref.watch(conditionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createTitle)),
      body: AbsorbPointer(
        absorbing: _submitting,
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: () {
            if (!_validateCurrentStep()) return;
            if (_currentStep < 3) {
              setState(() => _currentStep += 1);
            } else {
              _submit();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) setState(() => _currentStep -= 1);
          },
          onStepTapped: (step) {
            if (step < _currentStep || _validateCurrentStep()) {
              setState(() => _currentStep = step);
            }
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  FilledButton(
                    onPressed: details.onStepContinue,
                    child: _submitting && _currentStep == 3
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_currentStep == 3 ? l10n.submit : l10n.next),
                  ),
                  if (_currentStep > 0) ...[
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: details.onStepCancel,
                      child: Text(l10n.back),
                    ),
                  ],
                ],
              ),
            );
          },
          steps: [
            Step(
              title: Text(l10n.createStepBasics),
              isActive: _currentStep >= 0,
              content: _buildBasicsStep(
                l10n: l10n,
                brandsAsync: brandsAsync,
                categoriesAsync: categoriesAsync,
                conditionsAsync: conditionsAsync,
              ),
            ),
            Step(
              title: Text(l10n.createStepSpecs),
              isActive: _currentStep >= 1,
              content: _buildSpecsStep(l10n),
            ),
            Step(
              title: Text(l10n.createStepPricing),
              isActive: _currentStep >= 2,
              content: _buildPricingStep(l10n),
            ),
            Step(
              title: Text(l10n.createStepImages),
              isActive: _currentStep >= 3,
              content: _buildImagesStep(l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicsStep({
    required AppLocalizations l10n,
    required AsyncValue<List<BrandModel>> brandsAsync,
    required AsyncValue<List<CategoryModel>> categoriesAsync,
    required AsyncValue<List<ConditionModel>> conditionsAsync,
  }) {
    return Form(
      key: _basicsFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _titleController,
            decoration: InputDecoration(labelText: l10n.createFieldTitle),
            textCapitalization: TextCapitalization.sentences,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l10n.createValidationTitleRequired
                : null,
          ),
          const SizedBox(height: 12),
          _AsyncDropdown<BrandModel>(
            label: l10n.createFieldBrand,
            async: brandsAsync,
            value: _brandId,
            itemLabel: (b) => b.name,
            itemValue: (b) => b.id,
            onChanged: (v) => setState(() => _brandId = v),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _modelController,
            decoration: InputDecoration(labelText: l10n.createFieldModel),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _yearController,
            decoration: InputDecoration(labelText: l10n.createFieldYear),
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final n = int.tryParse(v.trim());
              if (n == null) return l10n.createValidationYearInvalid;
              return null;
            },
          ),
          const SizedBox(height: 12),
          _AsyncDropdown<CategoryModel>(
            label: l10n.createFieldCategory,
            async: categoriesAsync,
            value: _categoryId,
            itemLabel: (c) => c.name,
            itemValue: (c) => c.id,
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          const SizedBox(height: 12),
          _AsyncDropdown<ConditionModel>(
            label: l10n.createFieldCondition,
            async: conditionsAsync,
            value: _conditionId,
            itemLabel: (c) => c.name,
            itemValue: (c) => c.id,
            onChanged: (v) => setState(() => _conditionId = v),
          ),
          const SizedBox(height: 12),
          LocationPickers(
            countryId: _countryId,
            stateId: _stateId,
            cityId: _cityId,
            onChanged: (country, state, city) => setState(() {
              _countryId = country;
              _stateId = state;
              _cityId = city;
            }),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(labelText: l10n.createFieldDescription),
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }

  Widget _buildSpecsStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _ramController,
          decoration: InputDecoration(
            labelText: l10n.specRam,
            hintText: l10n.specRamHint,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _storageController,
          decoration: InputDecoration(
            labelText: l10n.specStorage,
            hintText: l10n.specStorageHint,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _processorController,
          decoration: InputDecoration(
            labelText: l10n.specProcessor,
            hintText: l10n.specProcessorHint,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _displayController,
          decoration: InputDecoration(
            labelText: l10n.specDisplay,
            hintText: l10n.specDisplayHint,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _cameraController,
          decoration: InputDecoration(
            labelText: l10n.specCamera,
            hintText: l10n.specCameraHint,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _batteryController,
          decoration: InputDecoration(
            labelText: l10n.specBattery,
            hintText: l10n.specBatteryHint,
          ),
        ),
      ],
    );
  }

  Widget _buildPricingStep(AppLocalizations l10n) {
    final warrantyOptions = <_Option>[
      _Option('none', l10n.warrantyNone),
      _Option('1_month', l10n.warranty1Month),
      _Option('3_months', l10n.warranty3Months),
      _Option('6_months', l10n.warranty6Months),
      _Option('12_months', l10n.warranty12Months),
    ];
    return Form(
      key: _pricingFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _priceController,
            decoration: InputDecoration(
              labelText: l10n.createFieldPrice,
              prefixText: '\$ ',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return l10n.createValidationPriceRequired;
              }
              final n = double.tryParse(v.trim());
              if (n == null || n <= 0) {
                return l10n.createValidationPriceInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _warranty,
            decoration: InputDecoration(labelText: l10n.createFieldWarranty),
            items: warrantyOptions
                .map(
                  (o) => DropdownMenuItem(
                    value: o.value,
                    child: Text(o.label),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _warranty = v ?? 'none'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _storeWarrantyMonthsController,
            decoration: InputDecoration(
              labelText: l10n.createFieldStoreWarrantyMonths,
            ),
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final n = int.tryParse(v.trim());
              if (n == null || n < 0) {
                return l10n.createValidationNumberInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.createHasCertificate),
            value: _hasCertificate,
            onChanged: (v) => setState(() => _hasCertificate = v),
          ),
        ],
      ),
    );
  }

  Widget _buildImagesStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.createImagesHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ..._images.asMap().entries.map(
                  (entry) => _ImageThumb(
                    file: File(entry.value.path),
                    isPrimary: entry.key == 0,
                    coverLabel: l10n.createImageCover,
                    onRemove: () =>
                        setState(() => _images.removeAt(entry.key)),
                  ),
                ),
            if (_images.length < 10)
              InkWell(
                onTap: _showImagePickerSheet,
                child: Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add_a_photo),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Option {
  const _Option(this.value, this.label);

  final String value;
  final String label;
}

class _AsyncDropdown<T> extends StatelessWidget {
  const _AsyncDropdown({
    required this.label,
    required this.async,
    required this.value,
    required this.itemLabel,
    required this.itemValue,
    required this.onChanged,
  });

  final String label;
  final AsyncValue<List<T>> async;
  final String? value;
  final String Function(T) itemLabel;
  final String Function(T) itemValue;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return async.when(
      loading: () => InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (err, _) => InputDecorator(
        decoration: InputDecoration(labelText: label, errorText: '$err'),
        child: const SizedBox.shrink(),
      ),
      data: (items) => DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: items
            .map(
              (item) => DropdownMenuItem(
                value: itemValue(item),
                child: Text(itemLabel(item)),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _ImageThumb extends StatelessWidget {
  const _ImageThumb({
    required this.file,
    required this.isPrimary,
    required this.coverLabel,
    required this.onRemove,
  });

  final File file;
  final bool isPrimary;
  final String coverLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(file, width: 90, height: 90, fit: BoxFit.cover),
        ),
        if (isPrimary)
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                coverLabel,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        Positioned(
          top: 0,
          right: 0,
          child: InkWell(
            onTap: onRemove,
            child: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.black54,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
