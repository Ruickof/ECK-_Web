// EcKi Fotoğraf: Supabase bağlantı ayarları
// İki değer de Supabase panelinde: Project Settings > API (Data API) sayfasında.
// Boş bırakılırsa site sunucusuz deneme modunda çalışır; veriler yalnızca o tarayıcıda kalır.
// "anon public" anahtarı herkese açık olacak şekilde tasarlanmıştır, buraya yazmak güvenlidir.
// "service_role" anahtarını ASLA buraya yazmayın.
window.ECKI_CONFIG = {
  supabaseUrl: 'https://ditacjrtmndpzbvqyojr.supabase.co',
  supabaseAnonKey: 'sb_publishable_MzXvgerlQ6IwXsdfZ-1JzQ_Djs9PkGf'   // publishable (herkese açık) anahtar
};
