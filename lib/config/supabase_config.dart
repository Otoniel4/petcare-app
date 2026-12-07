/// Datos del proyecto de Supabase (Project Settings → API Keys).
///
/// La clave publicable (o la "anon" antigua) es pública por diseño: la
/// seguridad de los datos la dan las políticas RLS (ver supabase/schema.sql).
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hqtiwhofvdooyplyyryi.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhxdGl3aG9mdmRvb3lwbHl5cnlpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY1Mzc4NjIsImV4cCI6MjExMjExMzg2Mn0.7fxnWEfRIwX4FdNkJS_OKDx1ga_fuX4HyEU_nOBe-Ks',
  );
}
