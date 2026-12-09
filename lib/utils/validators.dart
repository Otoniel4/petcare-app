/// Validaciones de formularios compartidas.
class Validators {
  Validators._();

  static String? correo(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Ingresa tu correo';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texto)) {
      return 'Correo no válido';
    }
    return null;
  }

  static String? contrasena(String? valor) {
    if (valor == null || valor.isEmpty) return 'Ingresa tu contraseña';
    if (valor.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  static String? requerido(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) return 'Ingresa $campo';
    return null;
  }

  /// Peso opcional: si se escribe, debe ser un número entre 0 y 200 kg.
  static String? peso(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null;
    final numero = double.tryParse(valor.trim().replaceAll(',', '.'));
    if (numero == null) return 'Número no válido';
    if (numero <= 0 || numero > 200) return 'Debe estar entre 0 y 200 kg';
    return null;
  }

  /// Teléfono opcional: solo dígitos, espacios, guiones, paréntesis y +.
  static String? telefono(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null;
    final limpio = valor.replaceAll(RegExp(r'[\s\-()]'), '');
    if (!RegExp(r'^\+?\d{7,15}$').hasMatch(limpio)) {
      return 'Teléfono no válido';
    }
    return null;
  }
}
