
/* أدوات مشتركة لسوق المطرية */
(() => {
  "use strict";

  const M = {};

  M.esc = (value) =>
    String(value ?? "").replace(/[&<>"']/g, (char) => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#39;"
    })[char]);

  M.money = (value) =>
    new Intl.NumberFormat("ar-EG", {
      style: "currency",
      currency: "EGP",
      maximumFractionDigits: 2
    }).format(Number(value || 0));

  M.msg = (message, type = "info") => {
    const box = document.getElementById("notice");
    if (!box) {
      console.log(message);
      return;
    }

    box.hidden = false;
    box.textContent = String(message || "حدث خطأ غير متوقع.");
    box.style.padding = "12px";
    box.style.margin = "12px 0";
    box.style.borderRadius = "10px";
    box.style.background =
      type === "error" ? "#fde8e8" :
      type === "success" ? "#e5f6eb" : "#eaf4fb";
    box.style.color =
      type === "error" ? "#9b1c1c" :
      type === "success" ? "#176b35" : "#17466b";
  };

  M.user = async () => {
    if (!window.db) {
      throw new Error("تعذر الاتصال بقاعدة البيانات. راجع إعدادات Supabase.");
    }

    const { data, error } = await window.db.auth.getUser();
    if (error) throw error;

    if (!data?.user) {
      throw new Error("انتهت جلسة الدخول. سجّل الدخول مرة أخرى.");
    }

    return data.user;
  };

  M.profile = async () => {
    const user = await M.user();

    const { data, error } = await window.db
      .from("profiles")
      .select("id,email,full_name,role")
      .eq("id", user.id)
      .maybeSingle();

    if (error) throw error;

    if (!data) {
      throw new Error(
        "لم يتم العثور على بيانات حسابك في profiles. راجع بيانات الحساب."
      );
    }

    return data;
  };

  document.addEventListener("click", async (event) => {
    const button = event.target.closest("[data-signout]");
    if (!button) return;

    button.disabled = true;

    try {
      const { error } = await window.db.auth.signOut();
      if (error) throw error;
      window.location.href = "auth.html";
    } catch (error) {
      M.msg(error.message || "تعذر تسجيل الخروج.", "error");
      button.disabled = false;
    }
  });

  window.M = M;
})();
