import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/cloudinary_config.dart';

/// Sube imágenes a Cloudinary con un "upload preset" sin firma.
/// La app solo conoce el nombre de la nube y el preset: el API secret
/// nunca sale de la consola de Cloudinary.
class ImagenRepository {
  ImagenRepository({http.Client? cliente}) : _http = cliente ?? http.Client();

  final http.Client _http;

  /// Sube la foto y devuelve su URL pública (https).
  Future<String> subirFotoMascota(Uint8List bytes, String nombreArchivo) async {
    if (!CloudinaryConfig.configurado) {
      throw StateError('Cloudinary no está configurado');
    }
    final solicitud =
        http.MultipartRequest(
            'POST',
            Uri.parse(
              'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload',
            ),
          )
          ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
          ..fields['folder'] = 'petcare/mascotas'
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: nombreArchivo,
            ),
          );

    final respuesta = await http.Response.fromStream(
      await _http.send(solicitud),
    );
    final cuerpo = jsonDecode(respuesta.body) as Map<String, dynamic>;
    if (respuesta.statusCode != 200) {
      final error = (cuerpo['error'] as Map?)?['message'] ?? respuesta.body;
      throw Exception('Cloudinary: $error');
    }
    return cuerpo['secure_url'] as String;
  }

  /// URL reducida para miniaturas (transformación de Cloudinary).
  static String miniatura(String url, {int tamano = 200}) => url.replaceFirst(
    '/image/upload/',
    '/image/upload/c_fill,w_$tamano,h_$tamano,q_auto,f_auto/',
  );
}
