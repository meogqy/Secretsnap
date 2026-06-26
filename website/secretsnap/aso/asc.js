(function () {
  const params = new URLSearchParams(location.search);
  const locale = params.get("locale") || "en";
  const slide = parseInt(params.get("slide") || "1", 10);

  const SCREENS = {
    1: "onboarding_1",
    2: "gallery",
    3: "intrusion",
    4: "decoy",
    5: "paywall",
  };

  function applyUi(ui) {
    document.querySelectorAll("[data-k]").forEach(function (el) {
      const key = el.getAttribute("data-k");
      if (ui[key]) el.textContent = ui[key];
    });
  }

  function showScreen(name) {
    document.querySelectorAll(".screen").forEach(function (el) {
      el.classList.toggle("hidden", el.getAttribute("data-screen") !== name);
    });
  }

  fetch("data/frames.json")
    .then(function (r) {
      if (!r.ok) throw new Error("frames.json missing — run export_aso_frame_data.py");
      return r.json();
    })
    .then(function (data) {
      const loc = data.locales[locale] || data.locales.en;
      const cap = loc.captions[slide - 1] || loc.captions[0];
      document.getElementById("headline").textContent = cap.headline;
      document.getElementById("subline").textContent = cap.subline;
      applyUi(loc.ui);
      showScreen(SCREENS[slide] || SCREENS[1]);
      document.body.setAttribute("data-ready", "1");
    })
    .catch(function (err) {
      console.error(err);
      document.body.setAttribute("data-error", String(err));
    });
})();
