window.db = window.db || null;

window.M = {
  esc(value) {
    return String(value ?? "").replace(/[&<>"']/g, c => ({
      "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
    }[c]));
  },
  money(value) {
    return new Intl.NumberFormat("ar-EG", {
      style: "currency", currency: "EGP", maximumFractionDigits: 2
    }).format(Number(value) || 0);
  },
  image(value) {
    return value || "assets/placeholder.svg";
  },
  msg(message, type = "info") {
    const el = document.querySelector("#notice");
    if (el) {
      el.hidden = false;
      el.className = "notice " + type;
      el.textContent = message;
    } else {
      alert(message);
    }
  },
  async user() {
    if (!db) throw Error("إعداد Supabase غير مكتمل. راجع assets/config.js.");
    const { data, error } = await db.auth.getUser();
    if (error) throw error;
    if (!data.user) {
      location.href = "auth.html";
      throw Error("سجّل الدخول أولاً.");
    }
    return data.user;
  },
  async profile() {
    const u = await this.user();
    const { data, error } = await db.from("profiles").select("*").eq("id", u.id).single();
    if (error) throw error;
    return data;
  }
};

document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll("[data-year]").forEach(el => {
    el.textContent = new Date().getFullYear();
  });
  document.querySelectorAll("[data-signout]").forEach(el => {
    el.addEventListener("click", async () => {
      if (!db) return;
      const { error } = await db.auth.signOut();
      if (error) M.msg(error.message, "error");
      else location.href = "index.html";
    });
  });
});
