/// Validaciones de formularios compartidas.
class Validators {
  Validators._();

  // Letras del español (con tildes, ü y ñ).
  static const _letras = r"A-Za-zÁÉÍÓÚÜÑáéíóúüñ";
  static final _nombre = RegExp("^[$_letras][$_letras .'-]*\$");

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

  /// Nombre de una persona: solo letras, espacios, puntos, apóstrofos y
  /// guiones (por ejemplo "Dra. Ana López"). Sin números ni correos.
  static String? nombrePersona(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Ingresa tu nombre';
    if (!_nombre.hasMatch(texto)) {
      return 'Usa solo letras (sin números ni símbolos)';
    }
    if (texto.replaceAll(RegExp("[^$_letras]"), '').length < 3) {
      return 'Escribe tu nombre completo';
    }
    if (texto.length > 60) return 'Máximo 60 caracteres';
    return null;
  }

  /// Nombre de una mascota: solo letras y espacios, de 2 a 30 caracteres.
  static String? nombreMascota(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Ingresa el nombre';
    if (!_nombre.hasMatch(texto)) return 'Usa solo letras';
    if (texto.length < 2) return 'Mínimo 2 letras';
    if (texto.length > 30) return 'Máximo 30 caracteres';
    return null;
  }

  /// Raza opcional: solo letras.
  static String? raza(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return null;
    if (!_nombre.hasMatch(texto)) return 'Usa solo letras';
    if (texto.length > 40) return 'Máximo 40 caracteres';
    return null;
  }

  /// Nombre de la clínica: obligatorio, puede llevar números ("Vet 24 h").
  static String? clinica(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Ingresa el nombre de la clínica';
    if (texto.length < 3) return 'Mínimo 3 caracteres';
    if (!RegExp("[$_letras]").hasMatch(texto)) return 'Nombre no válido';
    if (texto.length > 60) return 'Máximo 60 caracteres';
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

  /// Teléfono opcional de Bolivia: 8 dígitos (celular 6/7…, fijo 2/3/4…),
  /// con o sin el código de país +591.
  static String? telefono(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null;
    var limpio = valor.replaceAll(RegExp(r'[\s\-()]'), '');
    if (limpio.startsWith('+591')) limpio = limpio.substring(4);
    if (!RegExp(r'^[2-7]\d{7}$').hasMatch(limpio)) {
      return 'Teléfono no válido (8 dígitos, ej. 71234567)';
    }
    return null;
  }
}
