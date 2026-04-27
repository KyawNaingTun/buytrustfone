import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/providers/profile_provider.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(currentUserProfileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileEditProfile)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _ErrorView(
          error: err is AppException ? err.message : err.toString(),
          onRetry: () => ref.invalidate(currentUserProfileProvider),
        ),
        data: (profile) => _ProfileForm(profile: profile),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final UserModel profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _countryController;

  final _imagePicker = ImagePicker();
  bool _saving = false;
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name ?? '');
    _cityController = TextEditingController(text: widget.profile.city ?? '');
    _stateController = TextEditingController(text: widget.profile.state ?? '');
    _countryController =
        TextEditingController(text: widget.profile.country ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final result = await ref.read(profileRepositoryProvider).updateProfile(
          userId: widget.profile.id,
          name: _nameController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          country: _countryController.text.trim(),
        );
    if (!mounted) return;
    result.fold(
      (failure) => _snack(failure.message),
      (_) {
        ref.invalidate(currentUserProfileProvider);
        _snack(AppLocalizations.of(context).profileSaved);
      },
    );
    setState(() => _saving = false);
  }

  Future<void> _pickAndUploadAvatar() async {
    final source = await _chooseImageSource();
    if (source == null) return;
    final picked = await _imagePicker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
    );
    if (picked == null) return;
    setState(() => _uploadingAvatar = true);
    final result = await ref.read(profileRepositoryProvider).uploadAvatar(
          userId: widget.profile.id,
          localPath: picked.path,
        );
    if (!mounted) return;
    result.fold(
      (failure) => _snack(failure.message),
      (_) => ref.invalidate(currentUserProfileProvider),
    );
    setState(() => _uploadingAvatar = false);
  }

  Future<ImageSource?> _chooseImageSource() async {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.createPickCamera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.createPickGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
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
    final email = ref.watch(currentUserProvider)?.email;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Center(
            child: _AvatarEditor(
              avatarUrl: widget.profile.avatarUrl,
              name: widget.profile.name,
              uploading: _uploadingAvatar,
              onTap: _uploadingAvatar ? null : _pickAndUploadAvatar,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _uploadingAvatar ? null : _pickAndUploadAvatar,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(
                _uploadingAvatar
                    ? l10n.profileUploadingAvatar
                    : l10n.profileAvatarUpdate,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (email != null)
            _ReadOnlyField(label: l10n.authEmail, value: email),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.authName),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l10n.authNameRequired
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cityController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.profileCity),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _stateController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.profileState),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _countryController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(labelText: l10n.profileCountry),
            onFieldSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 24),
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
                : Text(l10n.profileSave),
          ),
        ],
      ),
    );
  }
}

class _AvatarEditor extends StatelessWidget {
  const _AvatarEditor({
    required this.avatarUrl,
    required this.name,
    required this.uploading,
    required this.onTap,
  });

  final String? avatarUrl;
  final String? name;
  final bool uploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          SizedBox(
            width: 112,
            height: 112,
            child: _AvatarImage(avatarUrl: avatarUrl, name: name),
          ),
          if (uploading)
            const Positioned.fill(
              child: ColoredBox(
                color: Colors.black45,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.camera_alt,
                size: 16,
                color: theme.colorScheme.onPrimary,
              ),
            ),
        ],
      ),
    );
  }
}

class _AvatarImage extends StatelessWidget {
  const _AvatarImage({required this.avatarUrl, required this.name});

  final String? avatarUrl;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial =
        (name == null || name!.trim().isEmpty) ? '?' : name![0].toUpperCase();
    if (avatarUrl == null || avatarUrl!.isEmpty) {
      return CircleAvatar(
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Text(
          initial,
          style: TextStyle(
            color: theme.colorScheme.onSecondaryContainer,
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: avatarUrl!,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: Colors.black12),
        errorWidget: (_, _, _) => CircleAvatar(child: Text(initial)),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        enabled: false,
      ),
      child: Text(
        value,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(error, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
