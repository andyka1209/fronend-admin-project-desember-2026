import 'package:image_picker/image_picker.dart';

import '../models/catalog_models.dart';
import '../models/paged.dart';
import 'api_service.dart';

class CatalogService {
  static const int limit = 20;

  // includeInactive=true: admin melihat juga item yang sudah dihapus (soft delete).
  static Future<dynamic> _list(String resource, int page, String search, [Map<String, dynamic> extra = const {}]) {
    return ApiService.get('/catalog/$resource', query: {
      'page': page,
      'limit': limit,
      'search': search,
      'includeInactive': 'true',
      ...extra,
    });
  }

  static Future<Paged<CategoryItem>> categories({int page = 1, String search = ''}) async =>
      Paged.fromJson(await _list('categories', page, search), CategoryItem.fromJson);

  static Future<Paged<TicketItem>> tickets({int page = 1, String search = ''}) async =>
      Paged.fromJson(await _list('tickets', page, search), TicketItem.fromJson);

  static Future<Paged<ScheduleItem>> schedules({int page = 1, String search = ''}) async =>
      Paged.fromJson(await _list('schedules', page, search, {'sort': '-scheduleDate'}), ScheduleItem.fromJson);

  // Kategori bertipe tiket yang aktif (untuk pilihan di form tiket).
  static Future<List<CategoryItem>> ticketCategories() async {
    final data = await ApiService.get('/catalog/categories', query: {'limit': 100, 'type': 'ticket'});
    return Paged.fromJson(data, CategoryItem.fromJson).items;
  }

  // id == null -> tambah (POST), selain itu ubah (PATCH).
  static Future<void> save(String resource, {String? id, required Map<String, dynamic> body}) async {
    if (id == null) {
      await ApiService.post('/catalog/$resource', body: body);
    } else {
      await ApiService.patch('/catalog/$resource/$id', body: body);
    }
  }

  static Future<void> remove(String resource, String id) => ApiService.delete('/catalog/$resource/$id');

  static Future<void> restore(String resource, String id) =>
      ApiService.post('/catalog/$resource/$id/restore');

  // Upload gambar (maks 2 MB, JPG/PNG/WEBP). Mengembalikan URL gambar.
  static Future<String> uploadImage(XFile file, String folder) async {
    final name = file.name.toLowerCase();
    String? mime;
    if (name.endsWith('.png')) {
      mime = 'image/png';
    } else if (name.endsWith('.jpg') || name.endsWith('.jpeg')) {
      mime = 'image/jpeg';
    } else if (name.endsWith('.webp')) {
      mime = 'image/webp';
    }
    if (mime == null) {
      throw const ApiException(code: 'INVALID_FILE_TYPE', message: 'Format gambar harus JPG, PNG, atau WEBP');
    }
    final bytes = await file.readAsBytes();
    if (bytes.length > 2 * 1024 * 1024) {
      throw const ApiException(code: 'FILE_TOO_LARGE', message: 'Ukuran gambar maksimal 2 MB');
    }
    try {
      final data = await ApiService.postMultipart(
        '/uploads/image',
        fileField: 'image',
        bytes: bytes,
        filename: file.name,
        mimeType: mime,
        fields: {'folder': folder},
      );
      return (data is Map<String, dynamic> ? data['url'] : null)?.toString() ?? '';
    } on ApiException catch (e) {
      if (e.code == 'UPLOAD_NOT_CONFIGURED') {
        throw const ApiException(
          code: 'UPLOAD_NOT_CONFIGURED',
          message: 'Image upload is not active on the server (Cloudinary not configured in backend .env).',
          statusCode: 503,
        );
      }
      rethrow;
    }
  }
}