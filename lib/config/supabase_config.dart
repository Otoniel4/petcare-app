/// Datos del proyecto de Supabase (Project Settings → API Keys).
///
/// La clave publicable (o la "anon" antigua) es pública por diseño: la
/// seguridad de los datos la dan las políticas RLS (ver supabase/schema.sql).
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'PEGAR_AQUI_LA_URL',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'PEGAR_AQUI_LA_CLAVE_PUBLICABLE',
  );
}
