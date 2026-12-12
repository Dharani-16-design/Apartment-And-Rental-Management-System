/* Tenant dashboard: map and owner contact window.
   The map is only loaded when the window opens, so the dashboard itself stays fast. */
(function () {
    "use strict";

    var modal = document.getElementById("mapModal");
    if (!modal) return;

    var frameBox = modal.querySelector(".map-frame");
    var frame = document.getElementById("mapFrame");
    var lastTrigger = null;

    function $(id) { return document.getElementById(id); }

    // +91 98765 43210 -> +919876543210. Older accounts saved without a country code are treated as India.
    function dialNumber(phone) {
        var digits = (phone || "").replace(/[^0-9+]/g, "");
        if (!digits) return "";
        return digits.charAt(0) === "+" ? digits : "+91" + digits;
    }

    function setLink(el, href) {
        if (href) { el.href = href; el.classList.remove("disabled"); el.removeAttribute("aria-disabled"); }
        else { el.removeAttribute("href"); el.classList.add("disabled"); el.setAttribute("aria-disabled", "true"); }
    }

    function open(btn) {
        lastTrigger = btn;
        var area = btn.dataset.area || "";
        var owner = btn.dataset.owner || "";
        var phone = btn.dataset.phone || "";
        var apt = btn.dataset.apt || "";
        var dial = dialNumber(phone);
        var q = encodeURIComponent(area);

        $("mapTitle").textContent = "Visit location";
        $("mapSub").textContent = (apt ? apt + " in " : "") + area;
        $("mOwner").textContent = owner || "Owner";
        $("mPhoneText").textContent = phone || "Not available";
        setLink($("mPhoneLink"), dial ? "tel:" + dial : "");
        setLink($("mCall"), dial ? "tel:" + dial : "");
        setLink($("mWa"), dial ? "https://wa.me/" + dial.replace("+", "") : "");
        $("mDir").href = "https://www.google.com/maps/dir/?api=1&destination=" + q;
        $("mOpen").href = "https://www.google.com/maps/search/?api=1&query=" + q;
        $("mFallbackArea").textContent = area;

        frameBox.classList.toggle("offline", !navigator.onLine);
        frame.src = "https://www.google.com/maps?q=" + q + "&z=15&output=embed";

        modal.hidden = false;
        document.body.style.overflow = "hidden";
        modal.querySelector(".modal-close").focus();
    }

    function close() {
        modal.hidden = true;
        frame.src = "about:blank";
        document.body.style.overflow = "";
        if (lastTrigger) lastTrigger.focus();
    }

    document.addEventListener("click", function (e) {
        var btn = e.target.closest(".btn-map");
        if (btn) { open(btn); return; }
        if (e.target.closest("[data-close]")) close();
    });
    document.addEventListener("keydown", function (e) {
        if (e.key === "Escape" && !modal.hidden) close();
    });
    window.addEventListener("offline", function () { frameBox.classList.add("offline"); });
    window.addEventListener("online", function () { if (!modal.hidden) frameBox.classList.remove("offline"); });
})();
