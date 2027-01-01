import 'app_strings.dart';

/// Teks pustaka aset 3D.
extension ModelStrings on AppStrings {
  String _s(String en, String id) => language == AppLanguage.id ? id : en;

  String get modelAssetsMenu => _s('3D assets', 'Aset 3D');
  String get modelAssetsTitle => _s('3D assets', 'Aset 3D');
  String get modelAssetsEmpty => _s(
    'No saved 3D assets yet. Import an OBJ or STL file.',
    'Belum ada aset 3D tersimpan. Impor berkas OBJ atau STL.',
  );
  String get modelImportFile => _s('Import 3D file', 'Impor berkas 3D');
  String get modelName => _s('Name', 'Nama');
  String get modelDefaultName => _s('3D model', 'Model 3D');
  String get modelQuality => _s('Detail / size', 'Detail / ukuran');
  String get modelQualityLow => _s('Light', 'Ringan');
  String get modelQualityMedium => _s('Balanced', 'Seimbang');
  String get modelQualityHigh => _s('High', 'Tinggi');
  String get modelSave => _s('Save asset', 'Simpan aset');
  String get modelUse => _s('Add to room', 'Tambahkan ke ruangan');
  String get modelRename => _s('Rename', 'Ubah nama');
  String get modelDeleteConfirm => _s(
    'Delete this asset? Models already placed in rooms keep working.',
    'Hapus aset ini? Model yang sudah dipasang di ruangan tetap berfungsi.',
  );
  String modelDetails(int tris, double kb) => _s(
    '$tris triangles · ${kb.toStringAsFixed(0)} KB',
    '$tris segitiga · ${kb.toStringAsFixed(0)} KB',
  );
  String modelDimensions(double w, double d, double h) => _s(
    '${w.round()} × ${d.round()} × ${h.round()} cm',
    '${w.round()} × ${d.round()} × ${h.round()} cm',
  );
  String modelOptimized(int from, int to) =>
      _s('Optimized $from → $to triangles', 'Dioptimasi $from → $to segitiga');

  String get modelUnsupported => _s(
    'Unsupported format. Use OBJ or STL.',
    'Format tidak didukung. Pakai OBJ atau STL.',
  );
  String get modelEmpty => _s(
    'No 3D shapes were found in this file.',
    'Tidak ada bentuk 3D di berkas ini.',
  );
  String get modelInvalid =>
      _s('The file could not be read.', 'Berkas tidak bisa dibaca.');
  String get modelTooBig => _s(
    'The file is too large (max 40 MB).',
    'Berkas terlalu besar (maks. 40 MB).',
  );
  String get modelTooComplex => _s(
    'The model has too many triangles (max 120,000). Use a lower-detail file.',
    'Model memiliki terlalu banyak segitiga (maks. 120.000). Gunakan berkas yang lebih ringan.',
  );
  String modelFailed(Object error) => _s('Failed: $error', 'Gagal: $error');
  String get modelNameRequired =>
      _s('Give the asset a name.', 'Beri nama aset ini.');
}
