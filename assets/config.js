// ضع رابط مشروع Supabase والمفتاح العام (Publishable أو anon) هنا فقط.
window.MATARIA_SUPABASE_URL = "https://YOUR-PROJECT.supabase.co";
window.MATARIA_SUPABASE_ANON_KEY = "YOUR-PUBLISHABLE-OR-ANON-KEY";

window.db = (
  window.supabase &&
  window.MATARIA_SUPABASE_URL.startsWith("https://") &&
  !window.MATARIA_SUPABASE_URL.includes("YOUR-PROJECT") &&
  !window.MATARIA_SUPABASE_ANON_KEY.includes("YOUR-PUBLISHABLE")
) ? window.supabase.createClient(
  window.MATARIA_SUPABASE_URL,
  window.MATARIA_SUPABASE_ANON_KEY
) : null;
