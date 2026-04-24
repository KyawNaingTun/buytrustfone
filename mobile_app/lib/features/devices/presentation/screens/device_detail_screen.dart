import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/models/device_model.dart';
import '../../domain/providers/device_provider.dart';

class DeviceDetailScreen extends ConsumerWidget {
  const DeviceDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(deviceDetailProvider(id));
    final l10n = AppLocalizations.of(context);
    final currentUserId = ref.watch(currentUserProvider)?.id;
    final loadedDevice = async.value;
    final canEdit = loadedDevice != null &&
        loadedDevice.sellerId == currentUserId &&
        (loadedDevice.status == 'active' || loadedDevice.status == 'pending');
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deviceDetailTitle),
        actions: [
          if (canEdit)
            IconButton(
              tooltip: l10n.myDevicesEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/devices/$id/edit'),
            ),
        ],
      ),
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
        data: (device) => _DeviceDetailBody(device: device),
      ),
    );
  }
}

class _DeviceDetailBody extends ConsumerStatefulWidget {
  const _DeviceDetailBody({required this.device});

  final DeviceModel device;

  @override
  ConsumerState<_DeviceDetailBody> createState() => _DeviceDetailBodyState();
}

class _DeviceDetailBodyState extends ConsumerState<_DeviceDetailBody> {
  bool _contactingSeller = false;

  Future<void> _contactSeller() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      context.push('/auth/login');
      return;
    }
    if (user.id == widget.device.sellerId) {
      _snack(AppLocalizations.of(context).deviceOwnListing);
      return;
    }
    setState(() => _contactingSeller = true);
    try {
      final conversationId = await _findOrCreateConversation(
        buyerId: user.id,
        sellerId: widget.device.sellerId,
        deviceId: widget.device.id,
      );
      if (!mounted) return;
      context.push('/chat/$conversationId');
    } on AppException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _contactingSeller = false);
    }
  }

  Future<String> _findOrCreateConversation({
    required String buyerId,
    required String sellerId,
    required String deviceId,
  }) async {
    final client = ref.read(supabaseClientProvider);
    final existing = await client
        .from(SupabaseTables.conversations)
        .select('id')
        .eq('device_id', deviceId)
        .eq('buyer_id', buyerId)
        .eq('seller_id', sellerId)
        .maybeSingle();
    if (existing != null && existing['id'] != null) {
      return existing['id'] as String;
    }
    final inserted = await client
        .from(SupabaseTables.conversations)
        .insert({
          'device_id': deviceId,
          'buyer_id': buyerId,
          'seller_id': sellerId,
        })
        .select('id')
        .single();
    return inserted['id'] as String;
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final price = NumberFormat.currency(symbol: '\$', decimalDigits: 0)
        .format(device.price);

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            _ImageCarousel(images: device.images),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(device.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (device.brand != null)
                        _Tag(icon: Icons.business, label: device.brand!.name),
                      if (device.model != null)
                        _Tag(icon: Icons.phone_iphone, label: device.model!),
                      if (device.year != null)
                        _Tag(
                          icon: Icons.calendar_today,
                          label: device.year.toString(),
                        ),
                      if (device.condition != null)
                        _Tag(
                          icon: Icons.verified,
                          label: device.condition!.name,
                        ),
                      if (device.category != null)
                        _Tag(
                          icon: Icons.category,
                          label: device.category!.name,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle(l10n.deviceDescription),
                  const SizedBox(height: 8),
                  Text(
                    (device.description?.trim().isNotEmpty ?? false)
                        ? device.description!
                        : l10n.deviceNoDescription,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  if (device.specifications != null) ...[
                    _SectionTitle(l10n.deviceSpecifications),
                    const SizedBox(height: 8),
                    _SpecsTable(specs: device.specifications!),
                    const SizedBox(height: 20),
                  ],
                  if (device.features.isNotEmpty) ...[
                    _SectionTitle(l10n.deviceFeatures),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: device.features
                          .map(
                            (f) => Chip(
                              label: Text(f),
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  _SectionTitle(l10n.deviceWarrantyAndCertificate),
                  const SizedBox(height: 8),
                  _WarrantyRow(
                    label: l10n.deviceWarranty,
                    value: _formatWarranty(l10n, device.warranty),
                  ),
                  if (device.storeWarrantyMonths > 0)
                    _WarrantyRow(
                      label: l10n.deviceStoreWarranty,
                      value: l10n.deviceStoreWarrantyMonths(
                        device.storeWarrantyMonths,
                      ),
                    ),
                  _WarrantyRow(
                    label: l10n.deviceCertificate,
                    value: device.hasCertificate
                        ? l10n.deviceCertificateAvailable
                        : l10n.deviceCertificateNone,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.deviceListedOn(
                      DateFormat.yMMMd(locale).format(device.createdAt),
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: SafeArea(
            child: FilledButton.icon(
              onPressed: _contactingSeller ? null : _contactSeller,
              icon: _contactingSeller
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chat_bubble_outline),
              label: Text(l10n.deviceContactSeller),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatWarranty(AppLocalizations l10n, String value) {
    return switch (value) {
      '1_month' => l10n.warranty1Month,
      '3_months' => l10n.warranty3Months,
      '6_months' => l10n.warranty6Months,
      '12_months' => l10n.warranty12Months,
      'none' => l10n.warrantyNone,
      _ => value,
    };
  }
}

class _ImageCarousel extends StatefulWidget {
  const _ImageCarousel({required this.images});

  final List<DeviceImageModel> images;

  @override
  State<_ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<_ImageCarousel> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Container(
        height: 280,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Center(child: Icon(Icons.smartphone, size: 80)),
      );
    }
    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => CachedNetworkImage(
              imageUrl: widget.images[i].url,
              fit: BoxFit.cover,
              width: double.infinity,
              placeholder: (_, _) => const ColoredBox(color: Colors.black12),
              errorWidget: (_, _, _) => const Icon(Icons.error),
            ),
          ),
          if (widget.images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.images.length, (i) {
                  final selected = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 8,
                    width: selected ? 20 : 8,
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : Colors.white54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSecondaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecsTable extends StatelessWidget {
  const _SpecsTable({required this.specs});

  final DeviceSpecsModel specs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = <(String, String)>[
      if (specs.ram != null) (l10n.specRam, specs.ram!),
      if (specs.storage != null) (l10n.specStorage, specs.storage!),
      if (specs.processor != null) (l10n.specProcessor, specs.processor!),
      if (specs.display != null) (l10n.specDisplay, specs.display!),
      if (specs.camera != null) (l10n.specCamera, specs.camera!),
      if (specs.battery != null) (l10n.specBattery, specs.battery!),
    ];
    if (rows.isEmpty) {
      return Text(l10n.deviceNoSpecs);
    }
    return Column(
      children: rows
          .map((r) => _WarrantyRow(label: r.$1, value: r.$2))
          .toList(),
    );
  }
}

class _WarrantyRow extends StatelessWidget {
  const _WarrantyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
