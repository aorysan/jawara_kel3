/// Cloudinary Configuration
/// Ganti dengan credentials dari Cloudinary dashboard Anda
class CloudinaryConfig {
  // IMPORTANT: Ganti nilai ini dengan credentials Cloudinary Anda
  static const String cloudName = 'dffksudyq'; // Ganti dengan cloud name Anda
  static const String apiKey = '198228995681873'; // Ganti dengan API key Anda
  // API Secret tidak digunakan di client-side (unsigned upload)

  // Upload preset name (buat di Cloudinary dashboard)
  // Settings > Upload > Upload presets > Add upload preset
  // - Signing Mode: Unsigned
  // - Folder: marketplace_products (optional)
  static const String uploadPreset = 'marketplace_preset';

  // Backend API URL untuk delete image (opsional)
  // Jika null/empty, delete hanya menghapus dari Firestore (soft delete)
  // Contoh: 'https://your-backend.com/api/cloudinary/delete'
  static const String? backendDeleteApiUrl = null;

  // Auto-cleanup strategy
  // - 'soft': Hanya hapus dari Firestore, manual cleanup di Cloudinary
  // - 'backend': Gunakan backend API untuk auto-delete (jika tersedia)
  static const String deleteStrategy = 'soft'; // 'soft' atau 'backend'
}

