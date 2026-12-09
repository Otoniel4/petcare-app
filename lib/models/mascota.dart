/// Mascota (paciente) que registra el veterinario y asigna a su dueño
/// (tabla `mascotas`).
class Mascota {
  final String? id;
  final String nombre;
  final String especie;
  final String? raza;
  final DateTime? fechaNacimiento;
  final double? peso;
  final String? fotoUrl;

  /// Dueño de la mascota (columna `user_id`).
  final String? userId;

  /// Veterinario que la registró y está a cargo.
  final String? veterinarioId;

  /// Nombre del dueño (llega con la consulta, para mostrarlo al veterinario).
  final String? duenoNombre;

  const Mascota({
    this.id,
    required this.nombre,
    required this.especie,
    this.raza,
    this.fechaNacimiento,
    this.peso,
    this.fotoUrl,
    this.userId,
    this.veterinarioId,
    this.duenoNombre,
  });

  factory Mascota.fromMap(Map<String, dynamic> map) {
    final dueno = map['dueno'] as Map<String, dynamic>?;
    return Mascota(
      id: map['id'] as String,
      nombre: map['nombre'] as String,
      especie: map['especie'] as String,
      raza: map['raza'] as String?,
      fechaNacimiento: map['fecha_nacimiento'] == null
          ? null
          : DateTime.parse(map['fecha_nacimiento'] as String),
      peso: (map['peso'] as num?)?.toDouble(),
      fotoUrl: map['foto_url'] as String?,
      userId: map['user_id'] as String?,
      veterinarioId: map['veterinario_id'] as String?,
      duenoNombre:
          (dueno?['nombre'] as String?) ?? map['dueno_nombre'] as String?,
    );
  }

  /// Datos editables para insertar o actualizar. El dueño y el veterinario
  /// se asignan al crear (ver `MascotaRepository.crearMascota`).
  Map<String, dynamic> toMap() => {
    'nombre': nombre.trim(),
    'especie': especie,
    'raza': (raza == null || raza!.trim().isEmpty) ? null : raza!.trim(),
    'fecha_nacimiento': fechaNacimiento?.toIso8601String().substring(0, 10),
    'peso': peso,
    'foto_url': fotoUrl,
  };

  /// Formato para la caché local (SQLite, guardado como JSON).
  Map<String, dynamic> toCache() => {
    ...toMap(),
    'id': id,
    'user_id': userId,
    'veterinario_id': veterinarioId,
    'dueno_nombre': duenoNombre,
  };

  Mascota copyWith({String? fotoUrl}) => Mascota(
    id: id,
    nombre: nombre,
    especie: especie,
    raza: raza,
    fechaNacimiento: fechaNacimiento,
    peso: peso,
    fotoUrl: fotoUrl ?? this.fotoUrl,
    userId: userId,
    veterinarioId: veterinarioId,
    duenoNombre: duenoNombre,
  );

  /// Edad en texto, por ejemplo "2 años" o "5 meses".
  String? get edad {
    final nacimiento = fechaNacimiento;
    if (nacimiento == null) return null;
    final hoy = DateTime.now();
    var meses =
        (hoy.year - nacimiento.year) * 12 + hoy.month - nacimiento.month;
    if (hoy.day < nacimiento.day) meses--;
    if (meses < 1) return 'menos de 1 mes';
    if (meses < 12) return meses == 1 ? '1 mes' : '$meses meses';
    final anios = meses ~/ 12;
    return anios == 1 ? '1 año' : '$anios años';
  }
}
