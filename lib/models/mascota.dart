/// Mascota registrada por un dueño (tabla `mascotas`).
class Mascota {
  final String? id;
  final String nombre;
  final String especie;
  final String? raza;
  final DateTime? fechaNacimiento;
  final double? peso;
  final String? fotoUrl;
  final String? userId;

  const Mascota({
    this.id,
    required this.nombre,
    required this.especie,
    this.raza,
    this.fechaNacimiento,
    this.peso,
    this.fotoUrl,
    this.userId,
  });

  factory Mascota.fromMap(Map<String, dynamic> map) => Mascota(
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
  );

  /// Datos para insertar o actualizar (user_id lo pone la base de datos).
  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'especie': especie,
    'raza': (raza == null || raza!.isEmpty) ? null : raza,
    'fecha_nacimiento': fechaNacimiento?.toIso8601String().substring(0, 10),
    'peso': peso,
    'foto_url': fotoUrl,
  };

  /// Formato para la caché local (SQLite): incluye id y dueño.
  Map<String, dynamic> toCache() => {...toMap(), 'id': id, 'user_id': userId};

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
