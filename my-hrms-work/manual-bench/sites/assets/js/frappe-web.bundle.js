(function () {
  if (!window.$) {
    window.$ = function (sel) {
      var els = [];
      if (typeof sel === "string") {
        els = Array.from(document.querySelectorAll(sel));
      } else if (Array.isArray(sel)) {
        els = sel;
      } else if (sel && (sel.nodeType || sel === window || sel === document)) {
        els = [sel];
      }
      var api = {
        els: els,
        on: function (ev, fn) {
          els.forEach(function (el) {
            if (el && el.addEventListener) el.addEventListener(ev, fn);
          });
          return api;
        },
        click: function (fn) {
          if (fn) return api.on("click", fn);
          els.forEach(function (el) { if (el && el.click) el.click(); });
          return api;
        },
        val: function (v) {
          if (v === undefined) return els[0] ? els[0].value : "";
          els.forEach(function (el) { if (el) el.value = v; });
          return api;
        },
        text: function (t) {
          if (t === undefined) return els[0] ? els[0].textContent : "";
          els.forEach(function (el) { if (el) el.textContent = t; });
          return api;
        },
        html: function (h) {
          if (h === undefined) return els[0] ? els[0].innerHTML : "";
          els.forEach(function (el) { if (el) el.innerHTML = h; });
          return api;
        },
        addClass: function (c) {
          els.forEach(function (el) { if (el && el.classList) el.classList.add(c); });
          return api;
        },
        removeClass: function (c) {
          els.forEach(function (el) { if (el && el.classList) el.classList.remove(c); });
          return api;
        },
        toggleClass: function (c) {
          els.forEach(function (el) { if (el && el.classList) el.classList.toggle(c); });
          return api;
        },
        show: function () {
          els.forEach(function (el) { if (el && el.style) el.style.display = ""; });
          return api;
        },
        hide: function () {
          els.forEach(function (el) { if (el && el.style) el.style.display = "none"; });
          return api;
        },
        find: function (sub) {
          var found = [];
          els.forEach(function (el) {
            if (el && el.querySelectorAll) {
              found = found.concat(Array.from(el.querySelectorAll(sub)));
            }
          });
          return window.$(found);
        },
        closest: function (sub) {
          var found = [];
          els.forEach(function (el) {
            if (el && el.closest) {
              var c = el.closest(sub);
              if (c) found.push(c);
            }
          });
          return window.$(found);
        },
        attr: function (k, v) {
          if (v === undefined) return els[0] ? els[0].getAttribute(k) : null;
          els.forEach(function (el) { if (el && el.setAttribute) el.setAttribute(k, v); });
          return api;
        },
        prop: function (k, v) {
          if (v === undefined) return els[0] ? els[0][k] : undefined;
          els.forEach(function (el) { if (el) el[k] = v; });
          return api;
        },
        ready: function (fn) {
          if (document.readyState === "loading") {
            document.addEventListener("DOMContentLoaded", fn);
          } else {
            fn();
          }
          return api;
        }
      };
      return api;
    };
    window.$.ajax = function (opts) {
      opts = opts || {};
      var method = (opts.type || opts.method || "GET").toUpperCase();
      var url = opts.url || "/";
      var body = undefined;
      var headers = { "Accept": "application/json" };
      if (method !== "GET" && method !== "HEAD") {
        if (typeof opts.data === "string") {
          body = opts.data;
          headers["Content-Type"] = "application/x-www-form-urlencoded; charset=UTF-8";
        } else if (opts.data && typeof opts.data === "object") {
          var params = new URLSearchParams();
          Object.keys(opts.data).forEach(function (k) { params.append(k, opts.data[k]); });
          body = params.toString();
          headers["Content-Type"] = "application/x-www-form-urlencoded; charset=UTF-8";
        }
      }
      if (window.frappe && window.frappe.csrf_token) {
        headers["X-Frappe-CSRF-Token"] = window.frappe.csrf_token;
      }
      fetch(url, { method: method, headers: headers, body: body, credentials: "include" })
        .then(async function (res) {
          var text = await res.text();
          var json = null;
          try { json = JSON.parse(text); } catch (e) {}
          if (!res.ok) {
            if (opts.error) opts.error(res, text, json);
            return;
          }
          if (opts.success) opts.success(json || text, "success", res);
        })
        .catch(function (err) {
          if (opts.error) opts.error(null, String(err), null);
        });
    };
  }

  window.jQuery = window.$;
  window.frappe = window.frappe || {};
  window.frappe.provide = window.frappe.provide || function (ns) {
    var parts = ns.split(".");
    var cur = window;
    for (var i = 0; i < parts.length; i++) {
      cur[parts[i]] = cur[parts[i]] || {};
      cur = cur[parts[i]];
    }
    return cur;
  };
  window.frappe.csrf_token = window.frappe.csrf_token || (window.csrf_token || "");
  window.frappe.call = window.frappe.call || function (opts) {
    opts = opts || {};
    var method = opts.method;
    var url = (method && method.startsWith("/")) ? method : ("/api/method/" + method);
    window.$.ajax({
      url: url,
      type: opts.type || "POST",
      data: opts.args || opts.data || {},
      success: function (data, status, xhr) {
        if (opts.callback) opts.callback({ message: data && data.message !== undefined ? data.message : data, _raw: data });
      },
      error: function (xhr, err, json) {
        if (opts.error) opts.error(json || { exc: err });
      }
    });
  };
  window.frappe.msgprint = window.frappe.msgprint || function (msg) {
    alert(typeof msg === "string" ? msg.replace(/<[^>]+>/g, " ") : JSON.stringify(msg));
  };
  window.frappe.throw = window.frappe.throw || function (msg) {
    window.frappe.msgprint(msg);
  };
  window.erpnext = window.erpnext || {};
  window.login = window.login || {
    reset_sections: function () {},
    login: function () { return false; },
    route: function () {}
  };

  function bindLoginForm() {
    var form = document.querySelector("form.form-login") || document.querySelector("form");
    if (!form || form.dataset.codexLoginBound) return;
    form.dataset.codexLoginBound = "1";

    form.addEventListener("submit", function (e) {
      e.preventDefault();
      var userInput = form.querySelector('input[type="text"], input[name="usr"], input[id*="email"], input[id*="login_email"]');
      var passInput = form.querySelector('input[type="password"], input[name="pwd"], input[id*="password"]');
      var usr = userInput ? userInput.value.trim() : "Administrator";
      var pwd = passInput ? passInput.value : "";

      var body = new URLSearchParams();
      body.append("cmd", "login");
      body.append("usr", usr);
      body.append("pwd", pwd);
      body.append("device", "desktop");

      var headers = {
        "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        "Accept": "application/json"
      };
      var csrf = (window.frappe && window.frappe.csrf_token) || window.csrf_token || "";
      if (csrf) headers["X-Frappe-CSRF-Token"] = csrf;

      fetch("/api/method/login", {
        method: "POST",
        headers: headers,
        body: body.toString(),
        credentials: "include"
      })
        .then(async function (res) {
          var text = await res.text();
          var data = {};
          try { data = JSON.parse(text); } catch (err) {}
          if (res.ok && (data.message === "Logged In" || data.home_page || !data.exc)) {
            var dest = data.home_page || "/app";
            if (!dest.startsWith("/")) dest = "/" + dest;
            window.location.href = dest;
          } else {
            var errMsg = (data && (data.message || data._server_messages)) || text || "Invalid login";
            alert("Login failed: " + errMsg);
          }
        })
        .catch(function (err) {
          alert("Network error during login: " + err);
        });
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", bindLoginForm);
  } else {
    bindLoginForm();
  }
})();
