import '../utils/validators.dart';

/// Rol de un usuario dentro de PetCare.
enum Rol {
  dueno('dueno', 'Dueño de mascota'),
  veterinario('veterinario', 'Veterinario');

  const Rol(this.valor, this.texto);
  final String valor;
  final String texto;

  static Rol desde(String? valor) =>
      valor == 'veterinario' ? Rol.veterinario : Rol.dueno;
}

/// Perfil del usuario (tabla `perfiles`). Los veterinarios guardan además
/// los datos y la ubicación de su clínica, que se muestran en el mapa.
class Perfil {
  final String id;
  final String nombre;
  final Rol rol;
  final String? clinica;
  final String? telefono;
  final String? direccion;
  final double? latitud;
  final double? longitud;

  const Perfil({
    required this.id,
    required this.nombre,
    required this.rol,
    this.clinica,
    this.telefono,
    this.direccion,
    this.latitud,
    this.longitud,
  });

  bool get esVeterinario => rol == Rol.veterinario;
  bool get tieneUbicacion => latitud != null && longitud != null;

  /// Falso si el nombre está vacío o parece un usuario de correo
  /// (por ejemplo "juan123"): la app pide corregirlo antes de continuar.
  bool get nombreValido => Validators.nombrePersona(nombre) == null;

  /// Nombre para mostrar: "Dra. Ana · Clínica Patitas".
  String get nombreConClinica => [
    nombre.isEmpty ? 'Sin nombre' : nombre,
    if (clinica != null && clinica!.isNotEmpty) clinica!,
  ].join(' · ');

  factory Perfil.fromMap(Map<String, dynamic> map) => Perfil(
    id: map['id'] as String,
    nombre: (map['nombre'] as String?) ?? '',
    rol: Rol.desde(map['rol'] as String?),
    clinica: map['clinica'] as String?,
    telefono: map['telefono'] as String?,
    direccion: map['direccion'] as String?,
    latitud: (map['latitud'] as num?)?.toDouble(),
    longitud: (map['longitud'] as num?)?.toDouble(),
  );

  /// Campos que el usuario puede editar (el rol es fijo).
  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'clinica': _vacioANull(clinica),
    'telefono': _vacioANull(telefono),
    'direccion': _vacioANull(direccion),
    'latitud': latitud,
    'longitud': longitud,
  };

  Perfil copyWith({
    String? nombre,
    String? clinica,
    String? telefono,
    String? direccion,
    double? latitud,
    double? longitud,
  }) => Perfil(
    id: id,
    rol: rol,
    nombre: nombre ?? this.nombre,
    clinica: clinica ?? this.clinica,
    telefono: telefono ?? this.telefono,
    direccion: direccion ?? this.direccion,
    latitud: latitud ?? this.latitud,
    longitud: longitud ?? this.longitud,
  );

  static String? _vacioANull(String? v) =>
      (v == null || v.trim().isEmpty) ? null : v.trim();
}
