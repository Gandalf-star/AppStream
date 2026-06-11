import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReceiptUploadService {
  ReceiptUploadService({SupabaseClient? cliente, ImagePicker? imagePicker})
    : _cliente = cliente ?? Supabase.instance.client,
      _imagePicker = imagePicker ?? ImagePicker();

  static const String bucket = 'comprobantes-pago';

  final SupabaseClient _cliente;
  final ImagePicker _imagePicker;

  Future<XFile?> seleccionarComprobante() {
    return _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
  }

  Future<String> subirComprobante({
    required XFile archivo,
    required String usuarioId,
    required int partidoId,
  }) async {
    if (archivo.path.isEmpty) {
      throw StateError('La imagen seleccionada no tiene una ruta válida.');
    }

    final File archivoLocal = File(archivo.path);
    final extension = _extensionDesdeNombre(archivo.name);
    final rutaArchivo =
        'usuarios/$usuarioId/partidos/$partidoId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    final contentType = extension == 'png' ? 'image/png' : 'image/jpeg';

    await _cliente.storage
        .from(bucket)
        .upload(
          rutaArchivo,
          archivoLocal,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );

    return await _cliente.storage
        .from(bucket)
        .createSignedUrl(rutaArchivo, 60 * 60 * 24 * 7);
  }

  String _extensionDesdeNombre(String nombreArchivo) {
    final extension = File(nombreArchivo).uri.pathSegments.last.split('.').last;

    if (extension.isEmpty) {
      return 'jpg';
    }

    return extension.toLowerCase();
  }
}
