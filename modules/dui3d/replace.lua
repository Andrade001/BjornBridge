-- Shows a DUI page on a prop by replacing one of its textures (TV, monitor, laptop...).

local Dui = Bridge.Dui3D

---@param opts table { url, resolution, txd = original txd, texture = original texture name, name? }
function Dui.ReplaceTexture(opts)
    assert(opts.txd and opts.texture, "Bridge.Dui3D.ReplaceTexture: txd and texture are required")
    local panel = Dui.Create({ url = opts.url, resolution = opts.resolution, name = opts.name or "replace" })
    AddReplaceTexture(opts.txd, opts.texture, panel.txd, panel.tex)
    panel.replaced = { opts.txd, opts.texture }
    return panel -- send()/setUrl()/destroy() work as usual; destroy() also removes the replacement
end
