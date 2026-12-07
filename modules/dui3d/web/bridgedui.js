// Helper for DUI pages shown by Bridge.Dui3D.
// <script src="nui://BjornBridge/modules/dui3d/web/bridgedui.js"></script>
// Pass the owner resource in the URL: nui://my_resource/web/page.html?res=my_resource
(() => {
    const params = new URLSearchParams(location.search);
    const resource = params.get("res") || (typeof GetParentResourceName === "function" ? GetParentResourceName() : "");
    const handlers = {};

    const BridgeDui = {
        resource,
        keys: new Set(),

        // Lua: panel:Send({ action = "name", ... })
        on(action, fn) {
            (handlers[action] ||= []).push(fn);
            return BridgeDui;
        },

        // Lua: RegisterNUICallback(name, function(data, cb) ... end) in the owner resource.
        post(name, data = {}) {
            return fetch(`https://${resource}/${name}`, {
                method: "POST",
                headers: { "Content-Type": "application/json; charset=UTF-8" },
                body: JSON.stringify(data),
            }).then((r) => r.json()).catch(() => null);
        },
    };

    window.addEventListener("message", (event) => {
        let data = event.data;
        if (typeof data === "string") { try { data = JSON.parse(data); } catch { return; } }
        if (!data || typeof data !== "object") return;

        if (data.action === "dui3d:key") {
            data.down ? BridgeDui.keys.add(data.key) : BridgeDui.keys.delete(data.key);
            const target = document.activeElement || document.body;
            target.dispatchEvent(new KeyboardEvent(data.down ? "keydown" : "keyup", { key: data.key, bubbles: true }));
        } else if (data.action === "dui3d:leave") {
            document.dispatchEvent(new CustomEvent("dui3d:leave"));
        }

        (handlers[data.action] || []).forEach((fn) => fn(data));
    });

    window.BridgeDui = BridgeDui;
})();
