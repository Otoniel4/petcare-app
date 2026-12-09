/// Datos públicos de Cloudinary para subir fotos con un preset sin firma
/// (Settings → Upload → Upload presets → Signing mode: Unsigned).
///
/// No se guarda el API secret en la app. Se pueden cambiar al ejecutar:
/// flutter run --dart-define=CLOUDINARY_CLOUD=mi_nube --dart-define=CLOUDINARY_PRESET=mi_preset
class CloudinaryConfig {
  CloudinaryConfig._();

  static const String cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD',
    defaultValue: 'de0wdtsfn',
  );

  static const String uploadPreset = String.fromEnvironment(
    'CLOUDINARY_PRESET',
    defaultValue: 'petcare_unsigned',
  );

  static bool get configurado =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;
}
