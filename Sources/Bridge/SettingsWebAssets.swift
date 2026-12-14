//  Copyright © AndreyLysikov
//  SPDX-License-Identifier: Apache-2.0

enum SettingsWebAssets {
    static let indexHTML = """
        <!doctype html>
        <html lang="ru">
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Мост Apple HomeKit</title>
        <style>
        :root { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; }
        [data-theme="light"] { color-scheme: light; --primary: #5cb300; --primary-hover: #68ca00; --text: #111; --background: #f6f8f6; --accent: #f5f5f5; --container: #fff; --border: #d7dcdf; --input: #fff; --input-text: #495057; --muted: #68747c; --button-text: #fff; --warning-text: #856404; --warning-bg: #fff3cd; --radius: 8px; }
        [data-theme="dark"] { color-scheme: dark; --primary: #5d2ae4; --primary-hover: #746ff1; --text: #e1e8ec; --background: #1c2236; --accent: #27304f; --container: #27304f; --border: #323d65; --input: #323d65; --input-text: #fff; --muted: #b4b9ca; --button-text: #fff; --warning-text: #111; --warning-bg: #eebc40; --radius: 8px; }
        [data-theme="bootstrap"] { color-scheme: light; --primary: #337ab7; --primary-hover: #5393c8; --text: #333; --background: #fff; --accent: #f5f5f5; --container: #fff; --border: #ced4da; --input: #fff; --input-text: #495057; --muted: #68747c; --button-text: #fff; --warning-text: #333; --warning-bg: #fff3cd; --radius: 4px; }
        * { box-sizing: border-box; }
        body { margin: 0; color: var(--text); background: var(--background); }
        button, input, select { font: inherit; }
        header { position: sticky; top: 0; z-index: 2; display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 16px 24px; background: var(--container); border-bottom: 1px solid var(--border); }
        h1 { margin: 0; font-size: 24px; font-weight: 600; }
        header p { margin: 4px 0 0; color: var(--muted); font-size: 13px; }
        .actions { display: flex; gap: 8px; flex-shrink: 0; }
        button { min-height: 38px; padding: 8px 16px; border: 1px solid var(--border); border-radius: var(--radius); background: var(--container); color: var(--text); cursor: pointer; }
        button:hover { background: var(--accent); }
        button.primary { border-color: var(--primary); background: var(--primary); color: var(--button-text); }
        button.primary:hover { background: var(--primary-hover); }
        button:disabled { opacity: .55; cursor: wait; }
        main { max-width: 1180px; margin: 24px auto; padding: 0 20px 40px; }
        #layout { display: grid; grid-template-columns: 230px minmax(0, 1fr); gap: 20px; align-items: start; }
        nav { display: flex; flex-direction: column; gap: 3px; padding: 8px; background: var(--container); border: 1px solid var(--border); border-radius: var(--radius); }
        nav button { overflow: hidden; border: 0; text-align: left; text-overflow: ellipsis; white-space: nowrap; }
        nav button.active { background: var(--accent); color: var(--primary); box-shadow: inset -4px 0 0 var(--primary); font-weight: 600; }
        section { padding: 24px; background: var(--container); border: 1px solid var(--border); border-radius: var(--radius); }
        section h2 { margin: 0 0 20px; font-size: 20px; font-weight: 600; }
        .summary { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 12px; margin-bottom: 22px; }
        .summary div { padding: 12px; background: var(--accent); border-radius: var(--radius); }
        .summary span { display: block; margin-bottom: 5px; color: var(--muted); font-size: 12px; }
        .summary b { font-size: 15px; }
        .pairing { display: flex; align-items: flex-start; gap: 24px; margin: 20px 0; }
        .pairing-details { min-width: 0; flex: 1; }
        .pin { margin: 0 0 12px; font-size: 25px; letter-spacing: 2px; }
        .setup-uri { display: block; overflow-wrap: anywhere; color: var(--muted); font-family: monospace; font-size: 12px; }
        #qr { flex: 0 0 220px; min-height: 220px; padding: 4px; background: #fff; }
        #qr svg { display: block; width: 212px; height: 212px; }
        .field { margin: 0 0 18px; }
        .field > label, .field-label { display: block; margin-bottom: 6px; font-weight: 500; }
        input[type="text"], input[type="password"], input[type="number"], select { width: 100%; min-height: 38px; padding: 7px 10px; border: 1px solid var(--border); border-radius: var(--radius); background: var(--input); color: var(--input-text); }
        input:focus, select:focus, button:focus-visible { outline: 2px solid var(--primary); outline-offset: 2px; }
        .checkbox { display: flex; align-items: center; gap: 9px; font-weight: 500; }
        .checkbox input { width: 17px; height: 17px; margin: 0; accent-color: var(--primary); }
        .help { margin: 6px 0 0; color: var(--muted); font-size: 13px; line-height: 1.45; }
        .warning { margin: 8px 0; padding: 10px 12px; border-left: 3px solid #d89000; border-radius: 2px; background: var(--warning-bg); color: var(--warning-text); font-size: 13px; line-height: 1.45; }
        .role-row { display: grid; grid-template-columns: minmax(0, 1fr) minmax(180px, 280px); gap: 6px 20px; align-items: center; padding: 12px 0; border-bottom: 1px solid var(--border); }
        .role-row:last-child { border-bottom: 0; }
        .role-row .warning { grid-column: 1 / -1; margin: 0; }
        .role-name { overflow-wrap: anywhere; }
        #notice { display: none; position: fixed; right: 20px; bottom: 20px; z-index: 3; max-width: min(420px, calc(100% - 40px)); padding: 13px 16px; border-radius: var(--radius); background: var(--text); color: var(--container); box-shadow: 0 4px 18px #0003; }
        #notice.error { background: #dc3545; color: #fff; }
        #loading, #error { padding: 30px; text-align: center; background: var(--container); border-radius: var(--radius); }
        [hidden] { display: none !important; }
        @media (max-width: 720px) {
          header { align-items: flex-start; padding: 14px 16px; }
          h1 { font-size: 20px; }
          header p { display: none; }
          .actions { flex-direction: column-reverse; }
          main { margin-top: 14px; padding: 0 12px 30px; }
          #layout { grid-template-columns: 1fr; }
          nav { flex-direction: row; overflow-x: auto; }
          nav button { flex: 0 0 auto; }
          section { padding: 18px; }
          .pairing { flex-direction: column; }
          #qr { flex-basis: auto; }
          .role-row { grid-template-columns: 1fr; }
          .role-row .warning { grid-column: 1; }
        }
        </style>
        </head>
        <body>
        <header>
          <div><h1 id="title">Мост Apple HomeKit</h1><p id="subtitle"></p></div>
          <div class="actions"><button id="refresh"></button><button id="save" class="primary"></button></div>
        </header>
        <main>
          <div id="loading"></div>
          <div id="error" hidden></div>
          <div id="layout" hidden><nav id="nav"></nav><div id="sections"></div></div>
        </main>
        <div id="notice"></div>
        <script>
        const preferences = new URLSearchParams(location.search);
        const requestedLanguage = preferences.get("language");
        const language = ["ru", "en"].includes(requestedLanguage) ? requestedLanguage : (navigator.language.toLowerCase().startsWith("ru") ? "ru" : "en");
        const selectedTheme = ["light", "dark", "system", "bootstrap"].includes(preferences.get("theme")) ? preferences.get("theme") : "light";
        const systemTheme = window.matchMedia("(prefers-color-scheme: dark)");
        function applyTheme() {
          const resolved = selectedTheme === "system" ? (systemTheme.matches ? "dark" : "light") : selectedTheme;
          document.documentElement.dataset.theme = resolved;
        }
        applyTheme();
        systemTheme.addEventListener("change", applyTheme);
        const strings = {
          ru: {
            title: "Мост Apple HomeKit", subtitle: "Публикация панелей Wiren Board в Apple Home", save: "Сохранить", refresh: "Обновить",
            loading: "Загрузка настроек…", pairing: "Сопряжение", advanced: "Дополнительно", status: "Статус", accessories: "Аксессуаров",
            warnings: "Предупреждений", version: "Версия приложения", pin: "Код сопряжения HomeKit", setup: "Отсканируйте QR-код камерой iPhone или в приложении «Дом» нажмите «+» → «Добавить аксессуар» и введите код.",
            setupLink: "Код для iPhone", reset: "Сбросить сопряжение", resetHelp: "Отметьте и нажмите «Сохранить»: все сопряжённые iPhone будут забыты, появятся новый код и QR-код.",
            publish: "Публиковать в Apple Home", roles: "Роли виджетов", mqtt: "MQTT-брокер", host: "Адрес", port: "Порт", username: "Пользователь", password: "Пароль",
            anonymous: "Оставьте пустым, если брокер не требует авторизации", saved: "Настройки сохранены", saving: "Сохранение…", restarting: "Настройки сохранены, ждём перезапуск службы…",
            saveError: "Не удалось сохранить настройки", loadError: "Не удалось загрузить настройки", discard: "Обновить страницу и отменить несохранённые изменения?", empty: "На панели нет виджетов, доступных для HomeKit."
          },
          en: {
            title: "Apple HomeKit bridge", subtitle: "Publish Wiren Board dashboards to Apple Home", save: "Save", refresh: "Refresh",
            loading: "Loading settings…", pairing: "Pairing", advanced: "Advanced", status: "Status", accessories: "Accessories",
            warnings: "Warnings", version: "App version", pin: "HomeKit setup code", setup: "Scan the QR code with the iPhone camera, or in the Home app tap + → Add Accessory and enter the code.",
            setupLink: "Setup link", reset: "Reset pairing", resetHelp: "Tick and press Save: every paired iPhone is forgotten, a new code and QR code appear.",
            publish: "Publish to Apple Home", roles: "Widget roles", mqtt: "MQTT broker", host: "Host", port: "Port", username: "Username", password: "Password",
            anonymous: "Leave empty when the broker does not require authentication", saved: "Settings saved", saving: "Saving…", restarting: "Settings saved, waiting for the service to restart…",
            saveError: "Could not save settings", loadError: "Could not load settings", discard: "Refresh and discard unsaved changes?", empty: "This dashboard has no widgets available for HomeKit."
          }
        };
        const t = strings[language];
        let model;
        let active = "pairing";
        let dirty = false;
        let saving = false;
        let loading = false;
        let noticeTimer;

        document.documentElement.lang = language;
        document.title = t.title;
        document.getElementById("title").textContent = t.title;
        document.getElementById("subtitle").textContent = t.subtitle;
        document.getElementById("save").textContent = t.save;
        document.getElementById("refresh").textContent = t.refresh;
        document.getElementById("loading").textContent = t.loading;

        function element(tag, className, value) {
          const result = document.createElement(tag);
          if (className) result.className = className;
          if (value !== undefined) result.textContent = value;
          return result;
        }

        function localized(value) {
          return typeof value === "string" ? value : value?.[language] || value?.en || "";
        }

        function notify(message, error = false) {
          clearTimeout(noticeTimer);
          const notice = document.getElementById("notice");
          notice.textContent = message;
          notice.className = error ? "error" : "";
          notice.style.display = "block";
          noticeTimer = setTimeout(() => { notice.style.display = "none"; }, error ? 8000 : 4000);
        }

        function checkbox(label, checked) {
          const wrapper = element("label", "checkbox");
          const input = document.createElement("input");
          input.type = "checkbox";
          input.checked = checked;
          wrapper.append(input, document.createTextNode(label));
          return { wrapper, input };
        }

        function labeledInput(label, type, value) {
          const wrapper = element("div", "field");
          const caption = element("label", "field-label", label);
          const input = document.createElement("input");
          input.type = type;
          input.value = value;
          const id = "field-" + Math.random().toString(36).slice(2);
          input.id = id;
          caption.htmlFor = id;
          wrapper.append(caption, input);
          return { wrapper, input };
        }

        function warnings(target, issues) {
          for (const issue of issues || []) target.append(element("div", "warning", "⚠ " + localized(issue.title)));
        }

        function renderNav() {
          const nav = document.getElementById("nav");
          nav.replaceChildren();
          const entries = [{ id: "pairing", name: t.pairing }, ...model.dashboards.map(item => ({ id: item.id, name: item.name })), { id: "advanced", name: t.advanced }];
          for (const entry of entries) {
            const button = element("button", entry.id === active ? "active" : "", entry.name);
            button.type = "button";
            button.addEventListener("click", () => { active = entry.id; renderNav(); showActiveSection(); });
            nav.append(button);
          }
        }

        function renderPairing() {
          const section = element("section");
          section.append(element("h2", "", t.pairing));
          const summary = element("div", "summary");
          const values = [[t.status, localized(model.info.status)], [t.accessories, model.info.accessories], [t.warnings, model.info.warnings], [t.version, model.info.version]];
          for (const [label, value] of values) {
            const item = element("div");
            item.append(element("span", "", label), element("b", "", String(value)));
            summary.append(item);
          }
          section.append(summary);
          warnings(section, model.info.issues);
          const pairing = element("div", "pairing");
          const details = element("div", "pairing-details");
          details.append(element("p", "help", t.pin), element("p", "pin", model.info.pinCode), element("p", "help", t.setup));
          details.append(element("p", "help", t.setupLink + ":"), element("code", "setup-uri", model.info.setupURI));
          const qr = element("div"); qr.id = "qr";
          if (model.info.qrSVG) qr.innerHTML = model.info.qrSVG;
          pairing.append(details, qr);
          section.append(pairing);
          const reset = checkbox(t.reset, false);
          reset.input.id = "pairing-reset";
          section.append(reset.wrapper, element("p", "help", t.resetHelp));
          return section;
        }

        function renderDashboard(dashboard) {
          const section = element("section", "dashboard-section");
          section.dataset.id = dashboard.id;
          section.append(element("h2", "", dashboard.name));
          const enabled = checkbox(t.publish, dashboard.enabled);
          enabled.input.className = "dashboard-enabled";
          section.append(enabled.wrapper);
          if (!dashboard.widgets.length) {
            section.append(element("p", "help", t.empty));
            return section;
          }
          section.append(element("h3", "", t.roles));
          for (const widget of dashboard.widgets) {
            const row = element("div", "role-row");
            row.append(element("div", "role-name", widget.name));
            const select = document.createElement("select");
            select.dataset.widget = widget.id;
            for (const role of model.roles) {
              const option = element("option", "", localized(role.title));
              option.value = String(role.code);
              option.selected = role.code === widget.role;
              select.append(option);
            }
            row.append(select);
            warnings(row, widget.issues);
            section.append(row);
          }
          return section;
        }

        function renderAdvanced() {
          const section = element("section");
          section.append(element("h2", "", t.advanced), element("h3", "", t.mqtt));
          const host = labeledInput(t.host, "text", model.mqtt.host);
          host.input.id = "mqtt-host";
          const port = labeledInput(t.port, "number", model.mqtt.port);
          port.input.id = "mqtt-port"; port.input.min = "1"; port.input.max = "65535"; port.input.required = true;
          const username = labeledInput(t.username, "text", model.mqtt.username);
          username.input.id = "mqtt-username";
          username.wrapper.append(element("p", "help", t.anonymous));
          const password = labeledInput(t.password, "password", model.mqtt.password);
          password.input.id = "mqtt-password";
          section.append(host.wrapper, port.wrapper, username.wrapper, password.wrapper);
          return section;
        }

        function renderSections() {
          const sections = document.getElementById("sections");
          sections.replaceChildren();
          sections.append(renderPairing());
          for (const dashboard of model.dashboards) sections.append(renderDashboard(dashboard));
          sections.append(renderAdvanced());
          const entries = [sections.firstElementChild, ...sections.querySelectorAll(".dashboard-section"), sections.lastElementChild];
          const ids = ["pairing", ...model.dashboards.map(item => item.id), "advanced"];
          entries.forEach((section, index) => { section.dataset.section = ids[index]; });
          showActiveSection();
        }

        function showActiveSection() {
          for (const section of document.querySelectorAll("#sections > section")) section.hidden = section.dataset.section !== active;
        }

        async function load(showLoading = true) {
          if (loading || saving) return;
          loading = true;
          if (showLoading && !model) {
            document.getElementById("loading").hidden = false;
            document.getElementById("error").hidden = true;
          }
          try {
            const response = await fetch("/api/settings", { headers: { "Accept": "application/json" }, cache: "no-store" });
            if (!response.ok) throw new Error("HTTP " + response.status);
            model = await response.json();
            if (!model.dashboards.some(item => item.id === active) && active !== "pairing" && active !== "advanced") active = "pairing";
            renderNav();
            renderSections();
            dirty = false;
            document.getElementById("loading").hidden = true;
            document.getElementById("error").hidden = true;
            document.getElementById("layout").hidden = false;
          } catch (error) {
            if (!model) {
              document.getElementById("loading").hidden = true;
              document.getElementById("error").hidden = false;
              document.getElementById("error").textContent = t.loadError + ": " + error.message;
            } else if (showLoading) notify(t.loadError + ": " + error.message, true);
          } finally {
            loading = false;
          }
        }

        async function save() {
          if (!model || saving) return;
          const port = Number(document.getElementById("mqtt-port").value);
          if (!Number.isInteger(port) || port < 1 || port > 65535) { notify(t.port + ": 1–65535", true); return; }
          const config = {
            pairing: { reset: document.getElementById("pairing-reset").checked },
            advanced: { mqtt: {
              host: document.getElementById("mqtt-host").value,
              port: port,
              username: document.getElementById("mqtt-username").value,
              password: document.getElementById("mqtt-password").value
            } }
          };
          for (const section of document.querySelectorAll(".dashboard-section")) {
            const roles = {};
            for (const select of section.querySelectorAll("select[data-widget]")) roles[select.dataset.widget] = Number(select.value);
            config["panel_" + section.dataset.id] = { enabled: section.querySelector(".dashboard-enabled").checked, roles: roles };
          }
          saving = true;
          document.getElementById("save").disabled = true;
          document.getElementById("save").textContent = t.saving;
          try {
            const response = await fetch("/api/settings", { method: "PUT", headers: { "Content-Type": "application/json", "Accept": "application/json" }, body: JSON.stringify(config) });
            if (!response.ok) throw new Error("HTTP " + response.status);
            dirty = false;
            notify(t.saved);
            await new Promise(resolve => setTimeout(resolve, 1500));
            for (let attempt = 0; attempt < 15; attempt++) {
              await load(false);
              if (model && !document.getElementById("error").hidden) break;
              try {
                const check = await fetch("/api/settings", { cache: "no-store" });
                if (check.ok) { model = await check.json(); renderNav(); renderSections(); break; }
              } catch (_) {}
              await new Promise(resolve => setTimeout(resolve, 1000));
            }
          } catch (error) {
            notify(t.saveError + ": " + error.message, true);
          } finally {
            saving = false;
            document.getElementById("save").disabled = false;
            document.getElementById("save").textContent = t.save;
          }
        }

        document.getElementById("layout").addEventListener("input", () => { dirty = true; });
        document.getElementById("save").addEventListener("click", save);
        document.getElementById("refresh").addEventListener("click", () => {
          if (!dirty || confirm(t.discard)) load();
        });
        window.addEventListener("beforeunload", event => { if (dirty) event.preventDefault(); });
        setInterval(() => { if (!dirty && !saving) load(false); }, 5000);
        load();
        </script>
        </body>
        </html>
        """
}
