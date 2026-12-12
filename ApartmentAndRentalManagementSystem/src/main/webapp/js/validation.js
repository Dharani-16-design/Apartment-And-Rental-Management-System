/* Login and registration pages.
   Every message (errors and success) is shown inside the page. There are no alert() pop-ups. */
(function () {
    "use strict";

    var PASSWORD_RULE = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$/;
    var EMAIL_RULE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    var PHONE_RULE = /^[0-9]{10}$/;

    // ---------- small helpers ----------
    function groupOf(input) { return input.closest(".form-group"); }

    function setError(input, message) {
        var group = groupOf(input);
        var out = group.querySelector(".field-error");
        if (!out) {
            out = document.createElement("p");
            out.className = "field-error";
            out.setAttribute("role", "alert");
            group.appendChild(out);
        }
        out.textContent = message || "";
        input.setAttribute("aria-invalid", message ? "true" : "false");
        group.classList.remove("has-error");
        if (message) {
            void group.offsetWidth; // restart the little shake animation
            group.classList.add("has-error");
        }
    }

    function showMessage(type, text, linkHref, linkText) {
        var box = document.getElementById("formMessage");
        if (!box) return;
        box.className = "msg " + type;
        box.textContent = text;
        if (linkHref) {
            box.appendChild(document.createTextNode(" "));
            var a = document.createElement("a");
            a.href = linkHref;
            a.textContent = linkText;
            box.appendChild(a);
        }
        box.hidden = false;
    }

    function hideMessage() {
        var box = document.getElementById("formMessage");
        if (box) box.hidden = true;
    }

    // ---------- rules for each field (same rules as before, shown inline) ----------
    var RULES = {
        username: function (v) { return v.trim() === "" ? "Enter your username." : ""; },
        loginPassword: function (v) { return v === "" ? "Enter your password." : ""; },
        regUsername: function (v) { return v.trim() === "" ? "Choose a username." : ""; },
        regPassword: function (v) {
            if (v === "") return "Choose a password.";
            return PASSWORD_RULE.test(v) ? "" :
                "Use at least 8 characters with an uppercase letter, a lowercase letter, a number and a special character (@$!%*?&).";
        },
        email: function (v) {
            if (v.trim() === "") return "Enter your email address.";
            return EMAIL_RULE.test(v.trim()) ? "" : "Enter a valid email like name@example.com.";
        },
        phone: function (v) {
            if (v.trim() === "") return "Enter your phone number.";
            return PHONE_RULE.test(v.trim()) ? "" : "Phone number must be exactly 10 digits.";
        }
    };

    function check(form, name, rule) {
        var input = form.elements[name];
        var message = RULES[rule](input.value);
        setError(input, message);
        return message ? input : null;
    }

    function firstBad(list) {
        for (var i = 0; i < list.length; i++) if (list[i]) return list[i];
        return null;
    }

    function startLoading(form, label) {
        var btn = form.querySelector("button[type=submit]");
        if (!btn) return;
        btn.dataset.label = btn.textContent;
        btn.textContent = label;
        btn.classList.add("loading");
        btn.disabled = true;
    }

    // ---------- called by the forms ----------
    window.validateLogin = function () {
        var form = document.forms["loginForm"];
        hideMessage();
        var bad = firstBad([check(form, "username", "username"), check(form, "password", "loginPassword")]);
        if (bad) { bad.focus(); return false; }
        startLoading(form, "Signing in...");
        return true;
    };

    window.validateRegistration = function () {
        var form = document.forms["regForm"];
        hideMessage();
        var bad = firstBad([
            check(form, "username", "regUsername"),
            check(form, "password", "regPassword"),
            check(form, "email", "email"),
            check(form, "phone", "phone")
        ]);
        if (bad) { bad.focus(); return false; }
        startLoading(form, "Creating account...");
        return true;
    };

    // ---------- page setup ----------
    function param(params, name) { return params.get(name) || ""; }

    function init() {
        var params = new URLSearchParams(window.location.search);

        // phone box: digits only, at most 10
        var phone = document.querySelector("input[name=phone]");
        if (phone) {
            phone.addEventListener("input", function () {
                var cleaned = phone.value.replace(/[^0-9]/g, "").slice(0, 10);
                if (cleaned !== phone.value) phone.value = cleaned;
            });
        }

        // clear an error as soon as the person fixes the field
        document.querySelectorAll(".auth-card input, .auth-card select").forEach(function (el) {
            el.addEventListener("input", function () {
                var g = groupOf(el);
                if (g && g.classList.contains("has-error")) setError(el, "");
            });
        });

        // show / hide password
        document.querySelectorAll("[data-toggle-password]").forEach(function (btn) {
            btn.addEventListener("click", function () {
                var input = document.querySelector("input[name=" + btn.dataset.togglePassword + "]");
                var show = input.type === "password";
                input.type = show ? "text" : "password";
                btn.textContent = show ? "Hide" : "Show";
            });
        });

        // fill the form back in and show the server's answer
        var loginForm = document.forms["loginForm"];
        var regForm = document.forms["regForm"];
        var error = param(params, "error");

        if (loginForm && error === "invalid") {
            if (param(params, "role")) loginForm.elements["role"].value = param(params, "role");
            loginForm.elements["username"].value = param(params, "username");
            showMessage("error", "Invalid username, password or role. Please check and try again.");
            loginForm.elements["password"].focus();
        }

        if (regForm) {
            if (params.get("success")) {
                showMessage("success", "Registration successful! You can now log in.", "login.html", "Go to login");
            } else if (error) {
                if (param(params, "role")) regForm.elements["role"].value = param(params, "role");
                regForm.elements["username"].value = param(params, "username");
                regForm.elements["email"].value = param(params, "email");
                if (param(params, "cc")) regForm.elements["countryCode"].value = param(params, "cc");
                regForm.elements["phone"].value = param(params, "phone");

                if (error === "exists") {
                    setError(regForm.elements["username"], "That username is already taken. Try a different one.");
                    regForm.elements["username"].focus();
                } else if (error === "phone") {
                    setError(regForm.elements["phone"], "Phone number must be exactly 10 digits.");
                    regForm.elements["phone"].focus();
                } else if (error === "cc") {
                    setError(regForm.elements["phone"], "Choose a country code from the list.");
                } else {
                    showMessage("error", "Something went wrong. Please check the form and try again.");
                }
            }
        }

        // remove the codes from the address bar so a refresh does not show the message again
        if (window.location.search && window.history && history.replaceState) {
            history.replaceState(null, "", window.location.pathname);
        }
    }

    // if the person comes back with the Back button, make the submit button usable again
    window.addEventListener("pageshow", function () {
        document.querySelectorAll("button.loading").forEach(function (btn) {
            btn.disabled = false;
            btn.classList.remove("loading");
            if (btn.dataset.label) btn.textContent = btn.dataset.label;
        });
    });

    if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
    else init();
})();
