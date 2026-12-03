
// إعدادات الاتصال بمشروع سوق ماتاريا

window.MATARIA_SUPABASE_URL = "https://stzfcqwmgtrstmrqpqhe.supabase.co";

window.MATARIA_SUPABASE_ANON_KEY = "sb_publishable_yw2baNUOBpqws284lwSiBw_8EZv1LuV";

window.db = (
  window.supabase &&
  window.MATARIA_SUPABASE_URL.startsWith("https://") &&
  window.MATARIA_SUPABASE_ANON_KEY.startsWith("sb_publishable_")
)
  ? window.supabase.createClient(
      window.MATARIA_SUPABASE_URL,
      window.MATARIA_SUPABASE_ANON_KEY
    )
  : null;
