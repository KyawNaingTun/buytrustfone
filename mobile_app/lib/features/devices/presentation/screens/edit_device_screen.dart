import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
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

class EditDeviceScreen extends ConsumerWidget {
  const EditDeviceScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(deviceDetailProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text(err.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(deviceDetailProvider(id)),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        data: (device) => _EditDeviceForm(device: device),
      ),
    );
  }
}

class _EditDeviceForm extends ConsumerStatefulWidget {
  const _EditDeviceForm({required this.device});

  final DeviceModel device;

  @override
  ConsumerState<_EditDeviceForm> createState() => _EditDeviceFormState();
}

class _EditDeviceFormState extends ConsumerState<_EditDeviceForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final TextEditingController _descriptionController;

  late final TextEditingController _ramController;
  late final TextEditingController _storageController;
  late final TextEditingController _batteryController;
  late final TextEditingController _cameraController;
  late final TextEditingController _displayController;
  late final TextEditingController _processorController;

  late final TextEditingController _priceController;
  late final TextEditingController _storeWarrantyMonthsController;

  String? _brandId;
  String? _categoryId;
  String? _conditionId;
  int? _countryId;
  int? _stateId;
  int? _cityId;
  late String _warranty;
  late bool _hasCertificate;

  late List<DeviceImageModel> _existingImages;
  final _removedImageIds = <String>{};
  final _newImages = <XFile>[];
  final _imagePicker = ImagePicker();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final d = widget.device;
    _titleController = TextEditingController(text: d.title);
    _modelController = TextEditingController(text: d.model ?? '');
    _yearController = TextEditingController(
      text: d.year?.toString() ?? '',
    );
    _descriptionController = TextEditingController(text: d.description ?? '');

    final s = d.specifications;
    _ramController = TextEditingController(text: s?.ram ?? '');
    _storageController = TextEditingController(text: s?.storage ?? '');
    _batteryController = TextEditingController(text: s?.battery ?? '');
    _cameraController = TextEditingController(text: s?.camera ?? '');
    _displayController = TextEditingController(text: s?.display ?? '');
    _processorController = TextEditingController(text: s?.processor ?? '');

    _priceController = TextEditingController(
      text: d.price == d.price.truncateToDouble()
          ? d.price.toStringAsFixed(0)
          : d.price.toString(),
    );
    _storeWarrantyMonthsController = TextEditingController(
      text: d.storeWarrantyMonths.toString(),
    );

    _brandId = d.brand?.id;
    _categoryId = d.category?.id;
    _conditionId = d.condition?.id;
    _countryId = d.countryId;
    _stateId = d.stateId;
    _cityId = d.cityId;
    _warranty = d.warranty;
    _hasCertificate = d.hasCertificate;
    _existingImages = [...d.images]
      ..sort((a, b) {
        if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
        return a.sortOrder.compareTo(b.sortOrder);
      });
  }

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
    setState(() => _newImages.add(picked));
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

  int get _remainingImageCount =>
      _existingImages.length - _removedImageIds.length + _newImages.length;

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_countryId == null || _stateId == null || _cityId == null) {
      _snack(AppLocalizations.of(context).createValidationLocationRequired);
      return;
    }
    if (_remainingImageCount == 0) {
      _snack(AppLocalizations.of(context).createValidationImageRequired);
      return;
    }
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _snack(AppLocalizations.of(context).createSignInRequired);
      return;
    }
    setState(() => _saving = true);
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

      final updateResult = await repo.updateDevice(
        id: widget.device.id,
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
      updateResult.getOrElse(
        (failure) => throw AppException(failure.message),
      );

      for (final imageId in _removedImageIds) {
        final img = _existingImages.firstWhere((i) => i.id == imageId);
        final deleteResult = await repo.deleteDeviceImage(
          imageId: imageId,
          storagePath: _extractStoragePath(img.url),
        );
        deleteResult.getOrElse(
          (failure) => throw AppException(failure.message),
        );
      }

      if (_newImages.isNotEmpty) {
        final uploadResult = await repo.uploadDeviceImages(
          deviceId: widget.device.id,
          localPaths: _newImages.map((x) => x.path).toList(),
        );
        uploadResult.getOrElse(
          (failure) => throw AppException(failure.message),
        );
      }

      ref.invalidate(deviceDetailProvider(widget.device.id));
      ref.invalidate(activeDevicesProvider);
      ref.invalidate(devicesBySellerProvider(user.id));

      if (!mounted) return;
      _snack(AppLocalizations.of(context).editSaved);
      context.pop();
    } on AppException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _extractStoragePath(String publicUrl) {
    const marker = '/device-images/';
    final idx = publicUrl.indexOf(marker);
    if (idx < 0) return null;
    return publicUrl.substring(idx + marker.length);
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
    final theme = Theme.of(context);
    final brandsAsync = ref.watch(brandsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final conditionsAsync = ref.watch(conditionsProvider);
    final warrantyOptions = <_Option>[
      _Option('none', l10n.warrantyNone),
      _Option('1_month', l10n.warranty1Month),
      _Option('3_months', l10n.warranty3Months),
      _Option('6_months', l10n.warranty6Months),
      _Option('12_months', l10n.warranty12Months),
    ];

    return AbsorbPointer(
      absorbing: _saving,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(l10n.createStepBasics, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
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
                if (int.tryParse(v.trim()) == null) {
                  return l10n.createValidationYearInvalid;
                }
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
              decoration:
                  InputDecoration(labelText: l10n.createFieldDescription),
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),
            Text(l10n.createStepSpecs, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _specField(_ramController, l10n.specRam, l10n.specRamHint),
            const SizedBox(height: 12),
            _specField(
              _storageController,
              l10n.specStorage,
              l10n.specStorageHint,
            ),
            const SizedBox(height: 12),
            _specField(
              _processorController,
              l10n.specProcessor,
              l10n.specProcessorHint,
            ),
            const SizedBox(height: 12),
            _specField(
              _displayController,
              l10n.specDisplay,
              l10n.specDisplayHint,
            ),
            const SizedBox(height: 12),
            _specField(
              _cameraController,
              l10n.specCamera,
              l10n.specCameraHint,
            ),
            const SizedBox(height: 12),
            _specField(
              _batteryController,
              l10n.specBattery,
              l10n.specBatteryHint,
            ),
            const SizedBox(height: 24),
            Text(l10n.createStepPricing, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: l10n.createFieldPrice,
                prefixText: '\$ ',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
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
            const SizedBox(height: 24),
            Text(l10n.createStepImages, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              l10n.createImagesHint,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final img in _existingImages)
                  if (!_removedImageIds.contains(img.id))
                    _RemoteImageThumb(
                      imageUrl: img.url,
                      isPrimary: img.isPrimary,
                      coverLabel: l10n.createImageCover,
                      onRemove: () => setState(
                        () => _removedImageIds.add(img.id),
                      ),
                    ),
                for (var i = 0; i < _newImages.length; i++)
                  _LocalImageThumb(
                    file: File(_newImages[i].path),
                    onRemove: () =>
                        setState(() => _newImages.removeAt(i)),
                  ),
                if (_remainingImageCount < 10)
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
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.editSave),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specField(
    TextEditingController controller,
    String label,
    String hint,
  ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, hintText: hint),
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
      data: (items) {
        final hasValue = value != null &&
            items.any((item) => itemValue(item) == value);
        return DropdownButtonFormField<String>(
          initialValue: hasValue ? value : null,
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
        );
      },
    );
  }
}

class _RemoteImageThumb extends StatelessWidget {
  const _RemoteImageThumb({
    required this.imageUrl,
    required this.isPrimary,
    required this.coverLabel,
    required this.onRemove,
  });

  final String imageUrl;
  final bool isPrimary;
  final String coverLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            width: 90,
            height: 90,
            fit: BoxFit.cover,
            placeholder: (_, _) => const ColoredBox(color: Colors.black12),
            errorWidget: (_, _, _) => const Icon(Icons.broken_image),
          ),
        ),
        if (isPrimary)
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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

class _LocalImageThumb extends StatelessWidget {
  const _LocalImageThumb({required this.file, required this.onRemove});

  final File file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(file, width: 90, height: 90, fit: BoxFit.cover),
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
