// Isi dengan data dari Supabase: Project Settings → API (atau "Connect").
// Kunci "anon / publishable" memang aman ditaruh di website publik;
// keamanan data dijaga oleh aturan di supabase/setup.sql.
// JANGAN pernah menaruh kunci "service_role / secret" di sini.
window.KATALOG_CONFIG = {
  supabaseUrl: 'https://GANTI-DENGAN-PROJECT-ID.supabase.co',
  supabaseAnonKey: 'GANTI-DENGAN-ANON-KEY'
};
