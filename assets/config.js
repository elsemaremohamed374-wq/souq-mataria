window.MATARIA_SUPABASE_URL =
  "https://stzfcqwmgtrstmrqpqhe.supabase.co";

window.MATARIA_SUPABASE_ANON_KEY =
  "sb_publishable_yw2baNUOBpqws284lwSiBw_8EZv1LuV";

window.db = null;
window.MATARIA_SUPABASE_ERROR = null;

try {
  if (!window.supabase) {
    throw new Error("مكتبة Supabase لم يتم تحميلها.");
  }

  if (typeof window.supabase.createClient !== "function") {
    throw new Error("مكتبة Supabase غير مكتملة.");
  }

  window.db = window.supabase.createClient(
    window.MATARIA_SUPABASE_URL,
    window.MATARIA_SUPABASE_ANON_KEY
  );

} catch (error) {
  window.MATARIA_SUPABASE_ERROR = error.message;
  console.error("Supabase Error:", error);
}
