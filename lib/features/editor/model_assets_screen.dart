import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/language_controller.dart';
import '../../core/l10n/model_strings.dart';
import '../../core/storage/roomcraft_storage.dart';
import '../../core/theme/app_theme.dart';
import 'model3d.dart';
import 'model_asset.dart';
import 'model_file_picker.dart';

class _ImportArgs {
  const _ImportArgs(this.bytes, this.name, this.maxTriangles, this.zUp);

  final Uint8List bytes;
  final String name;
  final int maxTriangles;
  final bool zUp;
}

class _ImportOutcome {
  const _ImportOutcome.ok(this.asset, this.originalTriangles) : error = null;
  const _ImportOutcome.fail(this.error) : asset = null, originalTriangles = 0;

  final ModelAsset? asset;
  final int originalTriangles;
  final String? error;
}

_ImportOutcome _importAsset(_ImportArgs a) {
  final parsed = parseModelData(bytes: a.bytes);
  final raw = parsed.mesh;

  if (raw == null) return _ImportOutcome.fail(parsed.error ?? parseInvalid);

  try {
    final asset = buildModelAsset(
      raw,
      name: a.name,
      maxTriangles: a.maxTriangles,
      zUp: a.zUp,
    );

    if (asset == null) return _ImportOutcome.fail(parseEmpty);

    return _ImportOutcome.ok(asset, raw.triangleCount);
  } catch (_) {
    return const _ImportOutcome.fail(parseInvalid);
  }
}

/// Pustaka aset 3D tersimpan: impor OBJ/STL, beri nama, optimasi ukuran,
/// pakai berkali-kali, dan hapus. Menutup dengan [ModelAsset] bila pengguna
/// memilih sebuah aset untuk dipasang di ruangan.
class ModelAssetsScreen extends StatefulWidget {
  const ModelAssetsScreen({super.key});

  @override
  State<ModelAssetsScreen> createState() => _ModelAssetsScreenState();
}

class _ModelAssetsScreenState extends State<ModelAssetsScreen> {
  final TextEditingController _nameCtl = TextEditingController();

  List<ModelAsset> _assets = [];
  Uint8List? _pendingBytes;
  String _pendingName = '';
  bool _pendingZUp = false;
  int _quality = modelQualityMedium;
  ModelAsset? _preview;
  int _originalTriangles = 0;
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _assets = RoomcraftStorage.loadModelAssets();
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    super.dispose();
  }

  String _stripExt(String name) {
    final dot = name.lastIndexOf('.');

    return dot > 0 ? name.substring(0, dot) : name;
  }

  String _errorText(String code) {
    final s = context.l10n;

    return switch (code) {
      parseUnsupported => s.modelUnsupported,
      parseEmpty => s.modelEmpty,
      parseTooComplex => s.modelTooComplex,
      'too_big' => s.modelTooBig,
      _ => s.modelInvalid,
    };
  }

  /// Menolak hasil impor lama bila pengguna sudah mengganti berkas atau detail.
  int _importSeq = 0;

  Future<void> _rebuildPending() async {
    final bytes = _pendingBytes;

    if (bytes == null) return;

    final seq = ++_importSeq;
    setState(() => _busy = true);

    _ImportOutcome outcome;

    try {
      outcome = await compute(
        _importAsset,
        _ImportArgs(
          bytes,
          _nameCtl.text.trim().isEmpty ? _pendingName : _nameCtl.text.trim(),
          _quality,
          _pendingZUp,
        ),
      );
    } catch (_) {
      outcome = const _ImportOutcome.fail(parseInvalid);
    }

    if (!mounted || seq != _importSeq) return;

    setState(() {
      _busy = false;

      if (outcome.asset == null) {
        _preview = null;
        _message = _errorText(outcome.error ?? parseInvalid);
      } else {
        _preview = outcome.asset;
        _originalTriangles = outcome.originalTriangles;
        _message = null;
      }
    });
  }

  Future<void> _pick() async {
    final s = context.l10n;

    try {
      final picked = await pickModelFile();

      if (picked == null || !mounted) return;

      final ext = picked.name.toLowerCase().split('.').last;
      final name = _stripExt(picked.name);

      setState(() {
        _pendingBytes = picked.bytes;
        _pendingName = name.isEmpty ? s.modelDefaultName : name;
        _pendingZUp = ext == 'stl';
        _nameCtl.text = _pendingName;
        _preview = null;
        _message = null;
      });

      await _rebuildPending();
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() => _message = _errorText(e.message));
    } catch (e) {
      if (!mounted) return;
      setState(() => _message = s.modelFailed(e));
    }
  }

  Future<void> _save() async {
    final asset = _preview;

    if (asset == null) return;

    final name = _nameCtl.text.trim();

    if (name.isEmpty) {
      setState(() => _message = context.l10n.modelNameRequired);
      return;
    }

    final named = ModelAsset(
      id: asset.id,
      name: name,
      model: asset.model,
      widthCm: asset.widthCm,
      lengthCm: asset.lengthCm,
      heightCm: asset.heightCm,
    );

    final assets = [named, ..._assets];

    setState(() {
      _assets = assets;
      _pendingBytes = null;
      _preview = null;
      _message = null;
      _nameCtl.clear();
    });

    await RoomcraftStorage.saveModelAssets(assets);

    if (!mounted) return;

    final optimized = _originalTriangles > named.triangleCount
        ? ' · ${context.l10n.modelOptimized(_originalTriangles, named.triangleCount)}'
        : '';

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${named.name}$optimized')));
  }

  Future<void> _rename(ModelAsset asset) async {
    final ctl = TextEditingController(text: asset.name);

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.ivory,
        title: Text(context.l10n.modelRename),
        content: TextField(
          controller: ctl,
          autofocus: true,
          decoration: const InputDecoration(isDense: true),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, ctl.text.trim()),
            child: Text(context.l10n.apply),
          ),
        ],
      ),
    );

    ctl.dispose();

    if (name == null || name.isEmpty || !mounted) return;

    final assets = [
      for (final a in _assets)
        a.id == asset.id
            ? ModelAsset(
                id: a.id,
                name: name,
                model: a.model,
                widthCm: a.widthCm,
                lengthCm: a.lengthCm,
                heightCm: a.heightCm,
              )
            : a,
    ];

    setState(() => _assets = assets);
    await RoomcraftStorage.saveModelAssets(assets);
  }

  Future<void> _delete(ModelAsset asset) async {
    final s = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.ivory,
        title: Text(s.modelDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    final assets = _assets.where((a) => a.id != asset.id).toList();

    setState(() => _assets = assets);
    await RoomcraftStorage.saveModelAssets(assets);

    messenger.showSnackBar(SnackBar(content: Text(asset.name)));
  }

  Widget _qualityChip(int value, String label) => ChoiceChip(
    label: Text(label),
    selected: _quality == value,
    onSelected: (_) {
      setState(() => _quality = value);
      unawaited(_rebuildPending());
    },
  );

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final preview = _preview;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.forest,
        elevation: 0,
        title: Text(
          s.modelAssetsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          FilledButton.icon(
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.folder_open, size: 18),
            label: Text(s.modelImportFile),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.forest,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _message!,
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ),
          if (preview != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameCtl,
                    decoration: InputDecoration(
                      labelText: s.modelName,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.modelQuality,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      _qualityChip(modelQualityLow, s.modelQualityLow),
                      _qualityChip(modelQualityMedium, s.modelQualityMedium),
                      _qualityChip(modelQualityHigh, s.modelQualityHigh),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.modelDimensions(
                      preview.widthCm,
                      preview.lengthCm,
                      preview.heightCm,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    s.modelDetails(preview.triangleCount, preview.sizeKb),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  if (_originalTriangles > preview.triangleCount)
                    Text(
                      s.modelOptimized(
                        _originalTriangles,
                        preview.triangleCount,
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.forest,
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _save,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: Text(s.modelSave),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (_assets.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  s.modelAssetsEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
            )
          else
            for (final asset in _assets) ...[
              _AssetCard(
                asset: asset,
                onUse: () => Navigator.pop(context, asset),
                onRename: () => unawaited(_rename(asset)),
                onDelete: () => unawaited(_delete(asset)),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard({
    required this.asset,
    required this.onUse,
    required this.onRename,
    required this.onDelete,
  });

  final ModelAsset asset;
  final VoidCallback onUse;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.ivory,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.view_in_ar_outlined,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.forest,
                  ),
                ),
                Text(
                  s.modelDimensions(
                    asset.widthCm,
                    asset.lengthCm,
                    asset.heightCm,
                  ),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                Text(
                  s.modelDetails(asset.triangleCount, asset.sizeKb),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: s.modelRename,
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onRename,
          ),
          IconButton(
            tooltip: s.delete,
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: onDelete,
          ),
          FilledButton(
            onPressed: onUse,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(s.modelUse),
          ),
        ],
      ),
    );
  }
}
