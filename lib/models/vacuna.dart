/// Vacuna o desparasitación aplicada a una mascota (tabla `vacunas`).
class Vacuna {
  final String? id;
  final String mascotaId;
  final String nombre;
  final String tipo; // 'vacuna' o 'desparasitacion'
  final DateTime fechaAplicada;
  final DateTime? proximaDosis;
  final String? registradaPor; // user_id de quien la registró

  const Vacuna({
    this.id,
    required this.mascotaId,
    required this.nombre,
    required this.tipo,
    required this.fechaAplicada,
    this.proximaDosis,
    this.registradaPor,
  });

  factory Vacuna.fromMap(Map<String, dynamic> map) => Vacuna(
    id: map['id'] as String,
    mascotaId: map['mascota_id'] as String,
    nombre: map['nombre'] as String,
    tipo: map['tipo'] as String,
    fechaAplicada: DateTime.parse(map['fecha_aplicada'] as String),
    proximaDosis: map['proxima_dosis'] == null
        ? null
        : DateTime.parse(map['proxima_dosis'] as String),
    registradaPor: map['user_id'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'mascota_id': mascotaId,
    'nombre': nombre,
    'tipo': tipo,
    'fecha_aplicada': fechaAplicada.toIso8601String().substring(0, 10),
    'proxima_dosis': proximaDosis?.toIso8601String().substring(0, 10),
  };

  String get tipoTexto =>
      tipo == 'desparasitacion' ? 'Desparasitación' : 'Vacuna';

  /// True si la próxima dosis ya pasó.
  bool get vencida {
    final proxima = proximaDosis;
    if (proxima == null) return false;
    final hoy = DateTime.now();
    return proxima.isBefore(DateTime(hoy.year, hoy.month, hoy.day));
  }
}
