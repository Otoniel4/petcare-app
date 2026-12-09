/// Estados por los que pasa una cita veterinaria.
enum EstadoCita {
  pendiente('pendiente', 'Pendiente'),
  confirmada('confirmada', 'Programada'),
  completada('completada', 'Completada'),
  cancelada('cancelada', 'Cancelada');

  const EstadoCita(this.valor, this.texto);
  final String valor;
  final String texto;

  static EstadoCita desde(String valor) =>
      EstadoCita.values.firstWhere((e) => e.valor == valor);

  bool get activa => this == pendiente || this == confirmada;
}

/// Cita entre un dueño (con su mascota) y un veterinario (tabla `citas`).
class Cita {
  final String? id;
  final String mascotaId;
  final String veterinarioId;
  final String? duenoId;
  final DateTime fecha;
  final String motivo;
  final EstadoCita estado;
  final String? notas;

  // Datos relacionados que llegan en la misma consulta (joins).
  final String? mascotaNombre;
  final String? mascotaEspecie;
  final String? veterinarioNombre;
  final String? duenoNombre;

  const Cita({
    this.id,
    required this.mascotaId,
    required this.veterinarioId,
    this.duenoId,
    required this.fecha,
    required this.motivo,
    this.estado = EstadoCita.confirmada,
    this.notas,
    this.mascotaNombre,
    this.mascotaEspecie,
    this.veterinarioNombre,
    this.duenoNombre,
  });

  factory Cita.fromMap(Map<String, dynamic> map) {
    final mascota = map['mascotas'] as Map<String, dynamic>?;
    final vet = map['veterinario'] as Map<String, dynamic>?;
    final dueno = map['dueno'] as Map<String, dynamic>?;
    final clinica = vet?['clinica'] as String?;
    return Cita(
      id: map['id'] as String,
      mascotaId: map['mascota_id'] as String,
      veterinarioId: map['veterinario_id'] as String,
      duenoId: map['dueno_id'] as String?,
      fecha: DateTime.parse(map['fecha'] as String).toLocal(),
      motivo: map['motivo'] as String,
      estado: EstadoCita.desde(map['estado'] as String),
      notas: map['notas'] as String?,
      mascotaNombre: mascota?['nombre'] as String?,
      mascotaEspecie: mascota?['especie'] as String?,
      veterinarioNombre: vet == null
          ? null
          : [
              vet['nombre'] as String? ?? '',
              if (clinica != null && clinica.isNotEmpty) clinica,
            ].where((s) => s.isNotEmpty).join(' · '),
      duenoNombre: dueno?['nombre'] as String?,
    );
  }

  /// Datos para agendar (dueno_id lo toma la base de datos de la mascota).
  Map<String, dynamic> toMap() => {
    'mascota_id': mascotaId,
    'veterinario_id': veterinarioId,
    'fecha': fecha.toUtc().toIso8601String(),
    'motivo': motivo,
    'estado': estado.valor,
    'notas': notas,
  };

  bool get pasada => fecha.isBefore(DateTime.now());
}
