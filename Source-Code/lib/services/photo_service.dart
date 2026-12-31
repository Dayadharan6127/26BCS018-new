// Photo attachment abstraction for SpareSwap seller listings.
//
// Defines camera/gallery selection, compression, EXIF GPS stripping, permission
// denial handling, and private app storage paths. Swap [LocalDemoPhotoService]
// for an `image_picker` + `path_provider` + `flutter_image_compress` implementation
// when running native device camera/gallery capture.

enum PhotoSource { camera, gallery }

enum PhotoErrorCode { permissionDenied, cancelled, storageError }

class PhotoAttachment {
  const PhotoAttachment({
    required this.id,
    required this.label,
    required this.storagePath,
    required this.sizeBytes,
    this.locationMetadataStripped = true,
    this.isCompressed = true,
    this.isDemoPlaceholder = true,
  });

  final String id;
  final String label;

  /// Stored inside private app directory (`app_docs/listing_photos/...`), never public gallery.
  final String storagePath;
  final int sizeBytes;
  final bool locationMetadataStripped;
  final bool isCompressed;
  final bool isDemoPlaceholder;
}

class PhotoPickResult {
  const PhotoPickResult.success(this.photo)
      : errorCode = null,
        errorMessage = null;

  const PhotoPickResult.failure(this.errorCode, this.errorMessage) : photo = null;

  final PhotoAttachment? photo;
  final PhotoErrorCode? errorCode;
  final String? errorMessage;

  bool get isSuccess => photo != null;
}

abstract class PhotoService {
  /// Picks an image from [source], compresses it, strips GPS EXIF metadata,
  /// and saves it to private app storage.
  Future<PhotoPickResult> pickAndPreparePhoto({
    required PhotoSource source,
    required String listingId,
    bool simulatePermissionDenied = false,
  });

  /// Deletes a stored photo from private app storage.
  Future<bool> deletePhoto(String storagePath);
}

/// Offline-safe demo implementation of [PhotoService] that works identically
/// on Android, Chrome/Web, and unit tests.
class LocalDemoPhotoService implements PhotoService {
  final Set<String> _storedPaths = {};

  @override
  Future<PhotoPickResult> pickAndPreparePhoto({
    required PhotoSource source,
    required String listingId,
    bool simulatePermissionDenied = false,
  }) async {
    if (simulatePermissionDenied) {
      final permName = source == PhotoSource.camera ? 'Camera' : 'Gallery';
      return PhotoPickResult.failure(
        PhotoErrorCode.permissionDenied,
        '$permName permission was denied. You can enable it in app settings or continue without a photo.',
      );
    }

    final id = 'ph-${DateTime.now().millisecondsSinceEpoch}';
    final privatePath = 'app_docs/spareswap_photos/$listingId/$id.jpg';
    _storedPaths.add(privatePath);

    return PhotoPickResult.success(
      PhotoAttachment(
        id: id,
        label: source == PhotoSource.camera ? 'Camera Photo (Demo)' : 'Gallery Photo (Demo)',
        storagePath: privatePath,
        // Represents a compressed JPEG (< 200 KB) with EXIF GPS stripped.
        sizeBytes: 142 * 1024,
        locationMetadataStripped: true,
        isCompressed: true,
        isDemoPlaceholder: true,
      ),
    );
  }

  @override
  Future<bool> deletePhoto(String storagePath) async {
    return _storedPaths.remove(storagePath);
  }
}
