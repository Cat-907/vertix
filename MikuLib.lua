local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Lib = {}

local C = Color3.fromRGB
Lib.Themes = {
    Miku = { Fondo = C(7, 20, 31), Panel = C(11, 30, 45), Tarjeta = C(15, 40, 60), Borde = C(34, 88, 122), Texto = C(232, 247, 255), Sub = C(130, 178, 204), Acento = C(86, 204, 255), Acento2 = C(70, 150, 255), Oscuro = C(4, 14, 22) },
    Hielo = { Fondo = C(10, 26, 38), Panel = C(16, 38, 54), Tarjeta = C(22, 50, 70), Borde = C(60, 120, 150), Texto = C(240, 252, 255), Sub = C(150, 196, 216), Acento = C(170, 236, 255), Acento2 = C(100, 200, 255), Oscuro = C(6, 18, 28) },
    Noche = { Fondo = C(8, 10, 26), Panel = C(13, 17, 40), Tarjeta = C(20, 26, 58), Borde = C(48, 60, 118), Texto = C(236, 240, 255), Sub = C(140, 150, 200), Acento = C(110, 160, 255), Acento2 = C(80, 200, 255), Oscuro = C(5, 7, 18) },
}
local actual = "Miku"
local function th() return Lib.Themes[actual] end

local enlaces, gradientes, refrescadores = {}, {}, {}
local function N(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function T(obj, prop, key)
    obj[prop] = th()[key]
    enlaces[#enlaces + 1] = { obj, prop, key }
    return obj
end
local function G(g)
    g.Color = ColorSequence.new(th().Acento, th().Acento2)
    gradientes[#gradientes + 1] = g
    return g
end
local function tw(obj, t, goal, style, dir)
    local tr = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
    tr:Play()
    return tr
end
local function fnt(n, fb)
    local ok, f = pcall(function() return Enum.Font[n] end)
    return (ok and f) or fb
end
local F_TIT = fnt("GothamBlack", Enum.Font.GothamBold)
local F_DISP = fnt("Michroma", Enum.Font.GothamBlack)
local F_BOLD = Enum.Font.GothamBold
local F_MED = Enum.Font.GothamMedium
local F_REG = Enum.Font.Gotham
local BLANCO = Color3.new(1, 1, 1)

local function aplicarTema(nombre)
    if not Lib.Themes[nombre] then return end
    actual = nombre
    local t = th()
    local vivos = {}
    for _, e in ipairs(enlaces) do
        if e[1].Parent then
            vivos[#vivos + 1] = e
            tw(e[1], 0.3, { [e[2]] = t[e[3]] })
        end
    end
    enlaces = vivos
    local gv = {}
    for _, g in ipairs(gradientes) do
        if g.Parent then
            gv[#gv + 1] = g
            g.Color = ColorSequence.new(t.Acento, t.Acento2)
        end
    end
    gradientes = gv
    local rv = {}
    for _, r in ipairs(refrescadores) do
        if r.vivo() then
            rv[#rv + 1] = r
            pcall(r.f)
        end
    end
    refrescadores = rv
end
function Lib:SetTheme(nombre) aplicarTema(nombre) end
function Lib:GetThemes() return Lib.Themes end

local IconsLib, iconosCola, iconosCargando = nil, {}, false
local function aplicarIcono(img, name)
    if not IconsLib then return false end
    local function busca(...)
        local a = table.pack(...)
        local ok, d = pcall(function() return IconsLib.Icon(table.unpack(a, 1, a.n)) end)
        if ok and type(d) == "table" and d[1] then return d end
    end
    local d = busca(name)
    if not d then
        local kind, nm = tostring(name):match("^([%w%-_]+):(.+)$")
        if kind then d = busca(nm, kind) or busca((nm:gsub("%-bold$", "")), "lucide") end
    end
    if not d then return false end
    img.Image = d[1]
    local r = d[2]
    if type(r) == "table" and r.ImageRectPosition then
        img.ImageRectOffset = r.ImageRectPosition
        img.ImageRectSize = r.ImageRectSize
    end
    return true
end
local function cargarIconos()
    if IconsLib or iconosCargando then return end
    iconosCargando = true
    task.spawn(function()
        local lib
        for _, u in ipairs({ "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua", "https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua" }) do
            local ok, code = pcall(function() return game:HttpGet(u) end)
            if ok and code then
                local ok2, res = pcall(function() return loadstring(code)() end)
                if ok2 and type(res) == "table" and type(res.Icon) == "function" then lib = res break end
            end
        end
        if lib then
            pcall(function() if lib.SetIconsType then lib.SetIconsType("lucide") end end)
            IconsLib = lib
            for _, it in ipairs(iconosCola) do
                if it.Parent and aplicarIcono(it.img, it.name) then it.img.Visible = true end
            end
        end
        iconosCola = {}
    end)
end
local function ponIcono(img, name)
    if not name or name == "" then return end
    if aplicarIcono(img, name) then img.Visible = true return end
    iconosCola[#iconosCola + 1] = { img = img, name = name, Parent = true }
    cargarIconos()
end

local function chevron(parent, color)
    local c = N("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(12, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, parent)
    for i, s in ipairs({ { 3.7, 45 }, { 8.3, -45 } }) do
        local b = N("Frame", { Size = UDim2.fromOffset(7, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(s[1], 4), Rotation = s[2], BorderSizePixel = 0 }, c)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
        if color then b.BackgroundColor3 = color else T(b, "BackgroundColor3", "Sub") end
    end
    return c
end

local function esPuntero(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function esMovimiento(i, dueno)
    if i.UserInputType == Enum.UserInputType.Touch then return i == dueno end
    return i.UserInputType == Enum.UserInputType.MouseMovement
end

local function arrastrable(handle, objetivo, escalaFn)
    local dueno, inicio, posInicio = nil, nil, nil
    handle.InputBegan:Connect(function(i)
        if esPuntero(i) and not dueno then
            dueno = i
            inicio = i.Position
            posInicio = objetivo.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dueno and esMovimiento(i, dueno) then
            local d = (i.Position - inicio) / escalaFn()
            objetivo.Position = UDim2.new(posInicio.X.Scale, posInicio.X.Offset + d.X, posInicio.Y.Scale, posInicio.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if dueno and (i == dueno or (i.UserInputType == Enum.UserInputType.MouseButton1 and dueno.UserInputType == Enum.UserInputType.MouseButton1)) then dueno = nil end
    end)
end

local function padreGui()
    local ok, gui = pcall(function() return gethui and gethui() end)
    if ok and gui then return gui end
    local lp = Players.LocalPlayer
    return lp and lp:WaitForChild("PlayerGui") or game:GetService("CoreGui")
end

local function construirElementos(pagina)
    local M = {}

    local function tarjeta(o, ctrlAncho)
        local card = T(N("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, BackgroundTransparency = 0.38 }, pagina), "BackgroundColor3", "Tarjeta")
        N("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
        T(N("UIStroke", { Thickness = 1, Transparency = 0.72 }, card), "Color", "Acento")
        N("UIGradient", { Rotation = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.45) }) }, card)
        N("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, card)
        N("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)
        local fila = N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1 }, card)
        local texto = N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -(ctrlAncho or 0), 1, 0) }, fila)
        N("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, texto)
        local titulo = T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = F_MED, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, RichText = true, Text = tostring(o.Title or ""), LayoutOrder = 1 }, texto), "TextColor3", "Texto")
        local desc = T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = F_REG, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, RichText = true, Text = tostring(o.Desc or ""), Visible = (o.Desc ~= nil and o.Desc ~= ""), LayoutOrder = 2 }, texto), "TextColor3", "Sub")
        local function ajustar()
            local th = math.max(14, titulo.TextBounds.Y)
            titulo.Size = UDim2.new(1, 0, 0, th)
            local dh = 0
            if desc.Visible then
                local d = math.max(12, desc.TextBounds.Y)
                desc.Size = UDim2.new(1, 0, 0, d)
                dh = d + 2
            end
            fila.Size = UDim2.new(1, 0, 0, math.max(20, th + dh))
        end
        titulo:GetPropertyChangedSignal("TextBounds"):Connect(ajustar)
        desc:GetPropertyChangedSignal("TextBounds"):Connect(ajustar)
        desc:GetPropertyChangedSignal("Visible"):Connect(ajustar)
        titulo:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
        task.defer(ajustar)
        return card, fila, titulo, desc
    end

    local function objeto(card, titulo, desc)
        local ob = {}
        function ob:Destroy() card:Destroy() end
        function ob:SetTitle(t) titulo.Text = tostring(t) end
        function ob:SetDesc(t) desc.Text = tostring(t) desc.Visible = (t ~= nil and t ~= "") end
        function ob:Refresh() end
        function ob:SetVisible(v) card.Visible = v and true or false end
        return ob
    end

    function M:Section(o)
        o = o or {}
        local f = N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) }, pagina)
        local barra = N("Frame", { Size = UDim2.fromOffset(4, 18), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = BLANCO, BorderSizePixel = 0 }, f)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, barra)
        G(N("UIGradient", { Rotation = 90 }, barra))
        local x = 14
        if o.Icon then
            local img = T(N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Visible = false }, f), "ImageColor3", "Acento")
            ponIcono(img, o.Icon)
            x = 36
        end
        local t = N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -x, 1, 0), Position = UDim2.fromOffset(x, 0), Font = F_DISP, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(tostring(o.Title or "")), TextColor3 = BLANCO }, f)
        G(N("UIGradient", {}, t))
        T(N("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BorderSizePixel = 0, BackgroundTransparency = 0.55 }, f), "BackgroundColor3", "Borde")
        local ob = {}
        function ob:Destroy() f:Destroy() end
        function ob:SetTitle(s) t.Text = string.upper(tostring(s)) end
        return ob
    end

    function M:Space() N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 6) }, pagina) end
    function M:Divider()
        local f = N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 10) }, pagina)
        T(N("Frame", { Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BorderSizePixel = 0, BackgroundTransparency = 0.5 }, f), "BackgroundColor3", "Borde")
    end

    local function bajarImagen(url, archivo)
        if not (getcustomasset and writefile and isfile) then return nil end
        local ok = pcall(function()
            if not isfile(archivo) then
                local datos = game:HttpGet(url)
                if type(datos) ~= "string" or #datos < 200 or datos:sub(1, 1) == "<" then error("img") end
                writefile(archivo, datos)
            end
        end)
        if not ok then return nil end
        local ok2, id = pcall(getcustomasset, archivo)
        return ok2 and id or nil
    end

    function M:Image(o)
        o = o or {}
        local alto = math.clamp(tonumber(o.Height) or 120, 40, 240)
        local card = T(N("Frame", { Size = UDim2.new(1, 0, 0, alto), BorderSizePixel = 0, BackgroundTransparency = 0.38, ClipsDescendants = true }, pagina), "BackgroundColor3", "Tarjeta")
        N("UICorner", { CornerRadius = UDim.new(0, 10) }, card)
        T(N("UIStroke", { Thickness = 1, Transparency = 0.5 }, card), "Color", "Acento")
        local img = N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1 }, card)
        N("UICorner", { CornerRadius = UDim.new(0, 10) }, img)
        local function poner(id)
            if id and img.Parent then
                img.Image = id
                tw(img, 0.4, { ImageTransparency = 0 })
            end
        end
        if o.AssetId then
            poner((tostring(o.AssetId):find("rbxasset") and tostring(o.AssetId)) or ("rbxassetid://" .. tostring(o.AssetId)))
        elseif o.Url then
            task.spawn(function() poner(bajarImagen(o.Url, o.Cache or "MikuHub_imagen.png")) end)
        end
        local ob = {}
        function ob:Destroy() card:Destroy() end
        function ob:SetVisible(v) card.Visible = v and true or false end
        return ob
    end

    function M:Paragraph(o)
        local card, fila, titulo, desc = tarjeta(o, 0)
        if o.Image then
            local tam = math.clamp(tonumber(o.ImageSize) or 44, 24, 64)
            local img = N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(tam, tam), Image = tostring(o.Image), ScaleType = Enum.ScaleType.Crop }, fila)
            N("UICorner", { CornerRadius = UDim.new(1, 0) }, img)
            N("UISizeConstraint", { MinSize = Vector2.new(0, tam) }, fila)
            N("UIPadding", { PaddingLeft = UDim.new(0, tam + 10) }, titulo.Parent)
        end
        return objeto(card, titulo, desc)
    end

    function M:Toggle(o)
        local card, fila, titulo, desc = tarjeta(o, 48)
        local sw = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(38, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BorderSizePixel = 0, BackgroundColor3 = th().Borde }, fila)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, sw)
        local g = G(N("UIGradient", { Enabled = false }, sw))
        local aro = N("UIStroke", { Thickness = 1.5, Transparency = 0.2, Color = th().Borde }, sw)
        local knob = N("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = BLANCO, BorderSizePixel = 0 }, sw)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
        local estado = false
        local ob = objeto(card, titulo, desc)
        local function pintar(v, anim)
            estado = v
            local meta = v and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            if anim then tw(knob, 0.2, { Position = meta }, Enum.EasingStyle.Back) else knob.Position = meta end
            g.Enabled = v
            sw.BackgroundColor3 = v and BLANCO or th().Borde
            aro.Color = v and th().Acento2 or th().Borde
        end
        pintar((o.Value == true) or (o.Value == nil and o.Default == true), false)
        local function cambiar(v, fuego)
            if estado == v then return end
            pintar(v, true)
            if fuego and o.Callback then task.spawn(o.Callback, v) end
        end
        sw.Activated:Connect(function() cambiar(not estado, true) end)
        refrescadores[#refrescadores + 1] = { vivo = function() return sw.Parent ~= nil end, f = function() pintar(estado, false) end }
        function ob:Set(v) cambiar(v and true or false, true) end
        function ob:Get() return estado end
        return ob
    end

    function M:Button(o)
        local card, fila, titulo, desc = tarjeta(o, 44)
        local pill = N("Frame", { Size = UDim2.fromOffset(32, 32), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = BLANCO, BorderSizePixel = 0 }, fila)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
        G(N("UIGradient", { Rotation = 45 }, pill))
        local ch = chevron(pill, th().Oscuro)
        ch.Rotation = -90
        local hit = N("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 5 }, fila)
        hit.Activated:Connect(function()
            tw(card, 0.08, { BackgroundColor3 = th().Borde })
            task.delay(0.1, function() if card.Parent then tw(card, 0.25, { BackgroundColor3 = th().Tarjeta }) end end)
            if o.Callback then task.spawn(o.Callback) end
        end)
        local ob = objeto(card, titulo, desc)
        function ob:Set() if o.Callback then task.spawn(o.Callback) end end
        return ob
    end

    function M:Slider(o)
        local v = o.Value or {}
        local min, max = v.Min or 0, v.Max or 100
        local def = v.Default or min
        local enteros = (min % 1 == 0) and (max % 1 == 0) and (def % 1 == 0)
        local paso = v.Step or (enteros and 1 or 0.01)
        local card, fila, titulo, desc = tarjeta(o, 70)
        local etiqueta = T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(66, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Font = F_BOLD, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right }, fila), "TextColor3", "Acento")
        local holder = N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 2 }, card)
        local pista = T(N("Frame", { Size = UDim2.new(1, -8, 0, 4), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BorderSizePixel = 0 }, holder), "BackgroundColor3", "Panel")
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, pista)
        local relleno = N("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = BLANCO, BorderSizePixel = 0 }, pista)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, relleno)
        G(N("UIGradient", {}, relleno))
        local knob = N("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = BLANCO, BorderSizePixel = 0, ZIndex = 3 }, pista)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
        T(N("UIStroke", { Thickness = 2 }, knob), "Color", "Acento")
        local valor = def
        local function formato(x)
            if paso >= 1 then return string.format("%d", math.floor(x + 0.5)) end
            return tostring(math.floor(x * 100 + 0.5) / 100)
        end
        local function poner(x, fuego)
            x = math.clamp(x, min, max)
            x = math.floor(x / paso + 0.5) * paso
            x = math.clamp(x, min, max)
            local cambio = (x ~= valor)
            valor = x
            local a = (max > min) and ((valor - min) / (max - min)) or 0
            relleno.Size = UDim2.fromScale(a, 1)
            knob.Position = UDim2.new(a, 0, 0.5, 0)
            etiqueta.Text = formato(valor)
            if fuego and cambio and o.Callback then task.spawn(o.Callback, valor) end
        end
        poner(def, false)
        local dueno = nil
        local function desdeX(x)
            local a = math.clamp((x - pista.AbsolutePosition.X) / math.max(1, pista.AbsoluteSize.X), 0, 1)
            poner(min + a * (max - min), true)
        end
        local hit = N("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 5 }, holder)
        hit.InputBegan:Connect(function(i)
            if esPuntero(i) and not dueno then
                dueno = i
                pagina.ScrollingEnabled = false
                tw(knob, 0.1, { Size = UDim2.fromOffset(18, 18) })
                desdeX(i.Position.X)
            end
        end)
        local c1 = UserInputService.InputChanged:Connect(function(i)
            if dueno and esMovimiento(i, dueno) then desdeX(i.Position.X) end
        end)
        local c2 = UserInputService.InputEnded:Connect(function(i)
            if dueno and (i == dueno or (i.UserInputType == Enum.UserInputType.MouseButton1 and dueno.UserInputType == Enum.UserInputType.MouseButton1)) then
                dueno = nil
                pagina.ScrollingEnabled = true
                tw(knob, 0.15, { Size = UDim2.fromOffset(14, 14) })
            end
        end)
        local ob = objeto(card, titulo, desc)
        local destruir = ob.Destroy
        function ob:Destroy() c1:Disconnect() c2:Disconnect() destruir(ob) end
        function ob:Set(x) poner(tonumber(x) or min, true) end
        function ob:Get() return valor end
        return ob
    end

    function M:Dropdown(o)
        local valores = o.Values or {}
        local multi = o.Multi == true
        local card, fila, titulo, desc = tarjeta(o, 150)
        local sel = multi and {} or nil
        if multi and type(o.Value) == "table" then for _, x in ipairs(o.Value) do sel[x] = true end end
        local unico = (not multi) and o.Value or nil
        local etiqueta = T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(122, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, 0), Font = F_MED, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, fila), "TextColor3", "Acento")
        local flecha = N("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0) }, fila)
        chevron(flecha)
        local lista = T(N("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Visible = false, LayoutOrder = 2 }, card), "BackgroundColor3", "Panel")
        N("UICorner", { CornerRadius = UDim.new(0, 10) }, lista)
        N("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, lista)
        N("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, lista)
        local botones = {}
        local abierto = false
        local function texto()
            if multi then
                local t = {}
                for _, x in ipairs(valores) do if sel[x] then t[#t + 1] = tostring(x) end end
                return #t > 0 and table.concat(t, ", ") or "ninguno"
            end
            return unico ~= nil and tostring(unico) or "elegir"
        end
        local function pintarLista()
            etiqueta.Text = texto()
            for _, b in ipairs(botones) do
                local on = multi and sel[b.valor] or ((not multi) and unico == b.valor)
                b.btn.BackgroundColor3 = on and th().Acento or th().Panel
                b.btn.BackgroundTransparency = on and 0.7 or 1
                b.lbl.TextColor3 = on and th().Texto or th().Sub
            end
        end
        local function salida()
            if multi then
                local t = {}
                for _, x in ipairs(valores) do if sel[x] then t[#t + 1] = x end end
                return t
            end
            return unico
        end
        local function reconstruir()
            for _, b in ipairs(botones) do b.btn:Destroy() end
            botones = {}
            for i, val in ipairs(valores) do
                local btn = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = th().Acento, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = i }, lista)
                N("UICorner", { CornerRadius = UDim.new(0, 8) }, btn)
                local lbl = N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(10, 0), Font = F_MED, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(val), TextColor3 = th().Sub }, btn)
                botones[#botones + 1] = { btn = btn, lbl = lbl, valor = val }
                btn.Activated:Connect(function()
                    if multi then
                        sel[val] = (not sel[val]) or nil
                    else
                        unico = val
                        abierto = false
                        lista.Visible = false
                        tw(flecha, 0.2, { Rotation = 0 })
                    end
                    pintarLista()
                    if o.Callback then task.spawn(o.Callback, salida()) end
                end)
            end
            pintarLista()
        end
        reconstruir()
        local hit = N("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 5 }, fila)
        hit.Activated:Connect(function()
            abierto = not abierto
            lista.Visible = abierto
            tw(flecha, 0.2, { Rotation = abierto and 180 or 0 })
        end)
        refrescadores[#refrescadores + 1] = { vivo = function() return card.Parent ~= nil end, f = pintarLista }
        local ob = objeto(card, titulo, desc)
        function ob:Refresh(nuevos)
            valores = nuevos or valores
            if not multi and unico ~= nil and not table.find(valores, unico) then unico = nil end
            reconstruir()
        end
        function ob:Set(v)
            if multi then
                sel = {}
                if type(v) == "table" then for _, x in ipairs(v) do sel[x] = true end end
            else
                unico = v
            end
            pintarLista()
            if o.Callback then task.spawn(o.Callback, salida()) end
        end
        function ob:Get() return salida() end
        return ob
    end

    function M:Input(o)
        local card, fila, titulo, desc = tarjeta(o, 0)
        local caja = T(N("TextBox", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 2, BorderSizePixel = 0, Font = F_REG, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Text = tostring(o.Value or ""), PlaceholderText = tostring(o.Placeholder or ""), TextWrapped = false }, card), "BackgroundColor3", "Panel")
        T(caja, "TextColor3", "Texto")
        T(caja, "PlaceholderColor3", "Sub")
        N("UICorner", { CornerRadius = UDim.new(0, 9) }, caja)
        N("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, caja)
        local borde = N("UIStroke", { Thickness = 1, Transparency = 0.5, Color = th().Borde }, caja)
        caja.Focused:Connect(function() borde.Color = th().Acento borde.Transparency = 0 end)
        caja.FocusLost:Connect(function()
            borde.Color = th().Borde
            borde.Transparency = 0.5
            if o.Callback then task.spawn(o.Callback, caja.Text) end
        end)
        local ob = objeto(card, titulo, desc)
        function ob:Set(t) caja.Text = tostring(t) if o.Callback then task.spawn(o.Callback, caja.Text) end end
        function ob:Get() return caja.Text end
        return ob
    end

    function M:Colorpicker(o)
        local card, fila, titulo, desc = tarjeta(o, 50)
        local color = o.Default or o.Value or Color3.fromRGB(255, 0, 0)
        local h, s, v = Color3.toHSV(color)
        local muestra = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(40, 22), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, fila)
        N("UICorner", { CornerRadius = UDim.new(0, 7) }, muestra)
        T(N("UIStroke", { Thickness = 1.5 }, muestra), "Color", "Borde")
        local panel = T(N("Frame", { Size = UDim2.new(1, 0, 0, 124), BorderSizePixel = 0, Visible = false, LayoutOrder = 2 }, card), "BackgroundColor3", "Panel")
        N("UICorner", { CornerRadius = UDim.new(0, 10) }, panel)
        local sv = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.new(1, -52, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = Color3.fromHSV(h, 1, 1), BorderSizePixel = 0, ClipsDescendants = true }, panel)
        N("UICorner", { CornerRadius = UDim.new(0, 8) }, sv)
        local blanco = N("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLANCO, BorderSizePixel = 0 }, sv)
        N("UIGradient", { Transparency = NumberSequence.new(0, 1) }, blanco)
        local negro = N("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, sv)
        N("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, negro)
        local mira = N("Frame", { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 4 }, sv)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, mira)
        N("UIStroke", { Thickness = 2, Color = BLANCO }, mira)
        local tono = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.new(0, 26, 1, -16), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), BackgroundColor3 = BLANCO, BorderSizePixel = 0 }, panel)
        N("UICorner", { CornerRadius = UDim.new(0, 8) }, tono)
        N("UIGradient", { Rotation = 90, Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
            ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)), ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
            ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)), ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)) }) }, tono)
        local marca = N("Frame", { Size = UDim2.new(1, 6, 0, 4), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, h), BackgroundColor3 = BLANCO, BorderSizePixel = 0, ZIndex = 4 }, tono)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, marca)
        N("UIStroke", { Thickness = 1, Color = Color3.new(0, 0, 0), Transparency = 0.5 }, marca)
        local function aplicar(fuego)
            color = Color3.fromHSV(h, s, v)
            muestra.BackgroundColor3 = color
            sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            mira.Position = UDim2.fromScale(s, 1 - v)
            marca.Position = UDim2.fromScale(0.5, h)
            if fuego and o.Callback then task.spawn(o.Callback, color) end
        end
        aplicar(false)
        local modo = nil
        local function mover(x, y)
            if modo == "sv" then
                s = math.clamp((x - sv.AbsolutePosition.X) / math.max(1, sv.AbsoluteSize.X), 0, 1)
                v = 1 - math.clamp((y - sv.AbsolutePosition.Y) / math.max(1, sv.AbsoluteSize.Y), 0, 1)
                aplicar(true)
            elseif modo == "h" then
                h = math.clamp((y - tono.AbsolutePosition.Y) / math.max(1, tono.AbsoluteSize.Y), 0, 1)
                aplicar(true)
            end
        end
        local function inicioArrastre(nombre)
            return function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    modo = nombre
                    pagina.ScrollingEnabled = false
                    mover(i.Position.X, i.Position.Y)
                end
            end
        end
        sv.InputBegan:Connect(inicioArrastre("sv"))
        tono.InputBegan:Connect(inicioArrastre("h"))
        local c1 = UserInputService.InputChanged:Connect(function(i)
            if modo and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then mover(i.Position.X, i.Position.Y) end
        end)
        local c2 = UserInputService.InputEnded:Connect(function(i)
            if modo and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                modo = nil
                pagina.ScrollingEnabled = true
            end
        end)
        muestra.Activated:Connect(function() panel.Visible = not panel.Visible end)
        local ob = objeto(card, titulo, desc)
        local destruir = ob.Destroy
        function ob:Destroy() c1:Disconnect() c2:Disconnect() destruir(ob) end
        function ob:Set(c) if typeof(c) == "Color3" then h, s, v = Color3.toHSV(c) aplicar(true) end end
        function ob:Get() return color end
        return ob
    end

    return M
end

function Lib:CreateWindow(cfg)
    cfg = cfg or {}
    local titulo = tostring(cfg.Title or "MIKU HUB")
    local autor = tostring(cfg.Author or "")
    local W, H = 520, 330
    local ventana = {}
    local pestanas = {}
    local pestanaActiva = nil
    local abierta = false
    local primera = true
    local conexiones = {}

    local gui = N("ScreenGui", { Name = game:GetService("HttpService"):GenerateGUID(false), ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
    gui.Parent = padreGui()

    local function escalaValor()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
        return math.clamp(math.min(vp.X / (W + 60), vp.Y / (H + 110)), 0.5, 1)
    end

    local main = T(N("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BorderSizePixel = 0, ClipsDescendants = true, Visible = false }, gui), "BackgroundColor3", "Fondo")
    N("UICorner", { CornerRadius = UDim.new(0, 18) }, main)
    local escala = N("UIScale", { Scale = escalaValor() }, main)
    local borde = N("UIStroke", { Thickness = 2, Color = BLANCO }, main)
    local rgbBorde = N("UIGradient", { Rotation = 0 }, borde)
    local rgbAnillo
    local rgbTitulo
    local rgbSub
    local rgbOrbTitulo
    local function colorRGB(t, k)
        local h = 0.55 + 0.07 * math.sin(t * 1.3 + k * 2.1)
        return Color3.fromHSV(h, 0.62 + 0.2 * (0.5 + 0.5 * math.sin(t * 0.9 + k)), 1)
    end
    local relojRGB, ultRGB = 0, 0
    conexiones[#conexiones + 1] = RunService.Heartbeat:Connect(function(dt)
        relojRGB = relojRGB + dt
        if relojRGB - ultRGB < 0.03 then return end
        ultRGB = relojRGB
        if main.Visible then
            if rgbSub then
                rgbSub.Offset = Vector2.new(math.sin(relojRGB * 0.8 + 1) * 0.4, 0)
                rgbSub.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colorRGB(relojRGB, 3.8)), ColorSequenceKeypoint.new(0.5, colorRGB(relojRGB, 2.2)), ColorSequenceKeypoint.new(1, colorRGB(relojRGB, 0.6)) })
            end
            if rgbTitulo then
                rgbTitulo.Offset = Vector2.new(math.sin(relojRGB * 0.8) * 0.4, 0)
                rgbTitulo.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colorRGB(relojRGB, 0.6)), ColorSequenceKeypoint.new(0.5, colorRGB(relojRGB, 2.2)), ColorSequenceKeypoint.new(1, colorRGB(relojRGB, 3.8)) })
            end
            rgbBorde.Rotation = (relojRGB * 70) % 360
            rgbBorde.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colorRGB(relojRGB, 0)), ColorSequenceKeypoint.new(0.5, colorRGB(relojRGB, 1.6)), ColorSequenceKeypoint.new(1, colorRGB(relojRGB, 3.2)) })
        elseif rgbAnillo then
            if rgbOrbTitulo then
                rgbOrbTitulo.Offset = Vector2.new(math.sin(relojRGB * 0.8) * 0.4, 0)
                rgbOrbTitulo.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colorRGB(relojRGB, 0.6)), ColorSequenceKeypoint.new(0.5, colorRGB(relojRGB, 2.2)), ColorSequenceKeypoint.new(1, colorRGB(relojRGB, 3.8)) })
            end
            rgbAnillo.Rotation = (relojRGB * 90) % 360
            rgbAnillo.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colorRGB(relojRGB, 0)), ColorSequenceKeypoint.new(0.5, colorRGB(relojRGB, 1.6)), ColorSequenceKeypoint.new(1, colorRGB(relojRGB, 3.2)) })
        end
    end)

    local SW = 128
    local ID_FONDO = tostring(cfg.Background or "107349974746833")
    local fondoImg = N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = "rbxassetid://" .. ID_FONDO, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.35, ZIndex = 1 }, main)
    local velo = N("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = th().Fondo, BackgroundTransparency = 0.45, ZIndex = 2 }, main)
    T(velo, "BackgroundColor3", "Fondo")
    local veloG = N("UIGradient", { Rotation = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.55) }) }, velo)

    local lateral = N("Frame", { Size = UDim2.new(0, SW, 1, 0), BorderSizePixel = 0, BackgroundTransparency = 0.2, ZIndex = 3 }, main)
    T(lateral, "BackgroundColor3", "Panel")
    local divisor = N("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = BLANCO, BorderSizePixel = 0, BackgroundTransparency = 0.4, ZIndex = 4 }, lateral)
    G(N("UIGradient", { Rotation = 90 }, divisor))

    local cabecera = N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), ZIndex = 5 }, main)
    local tit = N("TextLabel", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), Position = UDim2.fromOffset(14, 10), Font = F_DISP, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Text = titulo, TextColor3 = BLANCO, ZIndex = 6 }, cabecera)
    rgbTitulo = N("UIGradient", {}, tit)
    local sub = N("TextLabel", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), Position = UDim2.fromOffset(0, 10), Font = F_DISP, TextSize = 14, TextColor3 = BLANCO, TextXAlignment = Enum.TextXAlignment.Left, Text = autor, ZIndex = 6 }, cabecera)
    rgbSub = N("UIGradient", {}, sub)
    local ver = T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(SW - 20, 14), Position = UDim2.fromOffset(14, 32), Font = F_MED, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(cfg.Version or ""), ZIndex = 6 }, cabecera), "TextColor3", "Acento")
    local function acomodarSub()
        sub.Position = UDim2.fromOffset(14 + tit.AbsoluteSize.X + 8, 10)
    end
    tit:GetPropertyChangedSignal("AbsoluteSize"):Connect(acomodarSub)
    task.defer(acomodarSub)

    local tituloPag = T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -SW - 110, 0, 24), Position = UDim2.fromOffset(SW + 14, 14), Font = F_DISP, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Text = "", ZIndex = 6 }, cabecera), "TextColor3", "Texto")
    local lineaCab = N("Frame", { Size = UDim2.new(1, -SW - 28, 0, 1), Position = UDim2.fromOffset(SW + 14, 55), BackgroundColor3 = BLANCO, BorderSizePixel = 0, BackgroundTransparency = 0.5, ZIndex = 5 }, main)
    G(N("UIGradient", {}, lineaCab))

    local function botonRedondo(x, tipo)
        local b = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), BorderSizePixel = 0, BackgroundTransparency = 0.3, ZIndex = 6 }, cabecera)
        T(b, "BackgroundColor3", "Tarjeta")
        N("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
        if tipo == "min" then
            local l = N("Frame", { Size = UDim2.fromOffset(12, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BorderSizePixel = 0, ZIndex = 7 }, b)
            T(l, "BackgroundColor3", "Texto")
            N("UICorner", { CornerRadius = UDim.new(1, 0) }, l)
        else
            for _, r in ipairs({ 45, -45 }) do
                local l = N("Frame", { Size = UDim2.fromOffset(13, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = r, BorderSizePixel = 0, ZIndex = 7 }, b)
                T(l, "BackgroundColor3", "Acento2")
                N("UICorner", { CornerRadius = UDim.new(1, 0) }, l)
            end
        end
        return b
    end
    local btnMin = botonRedondo(-46, "min")
    local btnCerrar = botonRedondo(-12, "x")

    local barraTabs = N("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(0, SW, 1, -126), Position = UDim2.fromOffset(0, 60), ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 5 }, main)
    N("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, barraTabs)
    N("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 2) }, barraTabs)

    local perfil = N("Frame", { Size = UDim2.new(0, SW - 20, 0, 48), Position = UDim2.new(0, 10, 1, -58), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 5 }, main)
    T(perfil, "BackgroundColor3", "Tarjeta")
    N("UICorner", { CornerRadius = UDim.new(0, 12) }, perfil)
    local pstroke = N("UIStroke", { Thickness = 1, Color = BLANCO, Transparency = 0.4 }, perfil)
    G(N("UIGradient", { Rotation = 30 }, pstroke))
    local avatar = N("ImageLabel", { BackgroundTransparency = 0, Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(8, 8), BorderSizePixel = 0, ZIndex = 6 }, perfil)
    T(avatar, "BackgroundColor3", "Panel")
    N("UICorner", { CornerRadius = UDim.new(1, 0) }, avatar)
    task.spawn(function()
        local lp = game:GetService("Players").LocalPlayer
        local ok, img = pcall(function() return game:GetService("Players"):GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
        if ok and avatar.Parent then avatar.Image = img end
    end)
    local lp0 = game:GetService("Players").LocalPlayer
    T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -50, 0, 16), Position = UDim2.fromOffset(46, 8), Font = F_BOLD, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = lp0 and lp0.DisplayName or "", ZIndex = 6 }, perfil), "TextColor3", "Texto")
    T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -50, 0, 14), Position = UDim2.fromOffset(46, 25), Font = F_MED, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Text = "@" .. (lp0 and lp0.Name or ""), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6 }, perfil), "TextColor3", "Sub")

    local contenedor = N("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -SW, 1, -60), Position = UDim2.fromOffset(SW, 60), ClipsDescendants = true, ZIndex = 4 }, main)

    local function aplicarTamano()
        main.Size = UDim2.fromOffset(W, H)
        escala.Scale = escalaValor()
    end
    local cam = workspace.CurrentCamera
    if cam then conexiones[#conexiones + 1] = cam:GetPropertyChangedSignal("ViewportSize"):Connect(aplicarTamano) end

    local boton = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(156, 46), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), BackgroundColor3 = th().Panel, BorderSizePixel = 0, Visible = false }, gui)
    T(boton, "BackgroundColor3", "Panel")
    N("UICorner", { CornerRadius = UDim.new(1, 0) }, boton)
    N("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th().Tarjeta), ColorSequenceKeypoint.new(1, th().Fondo) }) }, boton)
    local anillo = N("UIStroke", { Thickness = 2, Transparency = 0.1, Color = BLANCO }, boton)
    rgbAnillo = N("UIGradient", { Rotation = 90 }, anillo)
    local brilloOrb = N("Frame", { Size = UDim2.new(1, -22, 0, 12), Position = UDim2.fromOffset(11, 3), BackgroundColor3 = BLANCO, BorderSizePixel = 0, ZIndex = 2 }, boton)
    N("UICorner", { CornerRadius = UDim.new(1, 0) }, brilloOrb)
    N("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(1, 1) }) }, brilloOrb)
    local chip = N("Frame", { Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0), BackgroundColor3 = BLANCO, BorderSizePixel = 0, ZIndex = 3 }, boton)
    N("UICorner", { CornerRadius = UDim.new(1, 0) }, chip)
    G(N("UIGradient", { Rotation = 45 }, chip))
    N("UIStroke", { Thickness = 1.2, Color = Color3.fromRGB(255, 255, 255), Transparency = 0.6 }, chip)
    if cfg.OrbImage and tostring(cfg.OrbImage) ~= "" then
        local id = tostring(cfg.OrbImage)
        local imgOrb = N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = (id:find("rbxasset") and id) or ("rbxassetid://" .. id), ScaleType = Enum.ScaleType.Crop, ZIndex = 4 }, chip)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, imgOrb)
    else
        local icoOrb = N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Color3.fromRGB(4, 14, 22), Visible = false, ZIndex = 4 }, chip)
        ponIcono(icoOrb, cfg.OrbIcon or "sparkles")
    end
    local tOrb = N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -56, 0, 18), Position = UDim2.fromOffset(49, 8), Font = F_DISP, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(cfg.OrbText or titulo), TextColor3 = BLANCO, ZIndex = 3 }, boton)
    rgbOrbTitulo = N("UIGradient", {}, tOrb)
    T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -56, 0, 12), Position = UDim2.fromOffset(49, 27), Font = F_MED, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Text = "toca para abrir", ZIndex = 3 }, boton), "TextColor3", "Sub")
    local escalaBoton = N("UIScale", { Scale = 1 }, boton)
    task.spawn(function()
        while boton.Parent do
            tw(anillo, 1.1, { Thickness = 5, Transparency = 0.75 }, Enum.EasingStyle.Sine)
            task.wait(1.1)
            tw(anillo, 1.1, { Thickness = 2, Transparency = 0.2 }, Enum.EasingStyle.Sine)
            task.wait(1.1)
        end
    end)
    local moviendoBoton, tocoBoton = false, nil
    boton.InputBegan:Connect(function(i)
        if esPuntero(i) and not tocoBoton then
            tocoBoton = { input = i, pos = i.Position, ini = boton.Position }
            moviendoBoton = false
        end
    end)
    conexiones[#conexiones + 1] = UserInputService.InputChanged:Connect(function(i)
        if tocoBoton and esMovimiento(i, tocoBoton.input) then
            local d = i.Position - tocoBoton.pos
            if d.Magnitude > 6 then moviendoBoton = true end
            if moviendoBoton then
                boton.Position = UDim2.new(tocoBoton.ini.X.Scale, tocoBoton.ini.X.Offset + d.X, tocoBoton.ini.Y.Scale, tocoBoton.ini.Y.Offset + d.Y)
            end
        end
    end)
    conexiones[#conexiones + 1] = UserInputService.InputEnded:Connect(function(i)
        if tocoBoton and (i == tocoBoton.input or (i.UserInputType == Enum.UserInputType.MouseButton1 and tocoBoton.input.UserInputType == Enum.UserInputType.MouseButton1)) then
            local fueClick = not moviendoBoton
            tocoBoton = nil
            if fueClick then ventana:Toggle() end
        end
    end)

    function ventana:Open()
        if abierta then return end
        abierta = true
        boton.Visible = false
        main.Visible = true
        local base = escalaValor()
        escala.Scale = base * 0.86
        tw(escala, 0.35, { Scale = base }, Enum.EasingStyle.Back)
    end
    function ventana:Close()
        if not abierta then return end
        abierta = false
        tw(escala, 0.2, { Scale = escalaValor() * 0.88 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.2, function()
            if not abierta then
                main.Visible = false
                boton.Visible = true
            end
        end)
    end
    function ventana:Toggle() if abierta then ventana:Close() else ventana:Open() end end
    local alDestruir = {}
    function ventana:OnDestroy(f) if type(f) == "function" then alDestruir[#alDestruir + 1] = f end end
    local confirmando = false
    local function confirmarCierre()
        if confirmando then return end
        confirmando = true
        local velo = N("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 200 }, gui)
        tw(velo, 0.2, { BackgroundTransparency = 0.45 })
        local caja = T(N("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(310, 168), BorderSizePixel = 0, ZIndex = 201 }, velo), "BackgroundColor3", "Fondo")
        N("UICorner", { CornerRadius = UDim.new(0, 16) }, caja)
        local esc = N("UIScale", { Scale = escalaValor() * 0.9 }, caja)
        tw(esc, 0.25, { Scale = escalaValor() }, Enum.EasingStyle.Back)
        local borde2 = N("UIStroke", { Thickness = 2, Color = BLANCO }, caja)
        G(N("UIGradient", { Rotation = 35 }, borde2))
        local fondoC = N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = "rbxassetid://" .. ID_FONDO, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.7, ZIndex = 201 }, caja)
        local veloC = N("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundTransparency = 0.25, ZIndex = 202 }, caja)
        T(veloC, "BackgroundColor3", "Fondo")
        local ic = N("Frame", { Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(18, 18), BackgroundColor3 = BLANCO, BorderSizePixel = 0, ZIndex = 203 }, caja)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, ic)
        G(N("UIGradient", { Rotation = 45 }, ic))
        T(N("Frame", { Size = UDim2.fromOffset(4, 15), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.45, 0), BorderSizePixel = 0, ZIndex = 204 }, ic), "BackgroundColor3", "Oscuro")
        T(N("Frame", { Size = UDim2.fromOffset(4, 4), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.78, 0), BorderSizePixel = 0, ZIndex = 204 }, ic), "BackgroundColor3", "Oscuro")
        local tt = N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -86, 0, 20), Position = UDim2.fromOffset(68, 18), Font = F_DISP, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Text = "CERRAR " .. string.upper(titulo), TextColor3 = BLANCO, ZIndex = 203 }, caja)
        G(N("UIGradient", {}, tt))
        T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -86, 0, 44), Position = UDim2.fromOffset(68, 42), Font = F_REG, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Text = "¿Seguro que quieres cerrar todo? Se apagan todas las funciones y se cierra el script.", ZIndex = 203 }, caja), "TextColor3", "Sub")
        local function cerrarDialogo()
            confirmando = false
            tw(velo, 0.15, { BackgroundTransparency = 1 })
            task.delay(0.16, function() velo:Destroy() end)
        end
        local function boton(txt, x, acento, f)
            local b = N("TextButton", { AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(x, 1), Position = UDim2.new(x, x == 0 and 18 or -18, 1, -16), Size = UDim2.new(0.5, -27, 0, 36), BackgroundColor3 = BLANCO, BorderSizePixel = 0, ZIndex = 203 }, caja)
            N("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
            if acento then
                G(N("UIGradient", { Rotation = 0 }, b))
            else
                T(b, "BackgroundColor3", "Tarjeta")
                T(N("UIStroke", { Thickness = 1.4, Transparency = 0.3 }, b), "Color", "Acento")
            end
            local lb = N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = F_BOLD, TextSize = 13, Text = txt, ZIndex = 204 }, b)
            if acento then T(lb, "TextColor3", "Oscuro") else T(lb, "TextColor3", "Texto") end
            b.Activated:Connect(f)
        end
        boton("Cancelar", 0, false, cerrarDialogo)
        boton("Sí, cerrar", 1, true, function() ventana:Destroy() end)
    end
    btnCerrar.Activated:Connect(confirmarCierre)
    btnMin.Activated:Connect(function() ventana:Close() end)
    arrastrable(cabecera, main, function() return escala.Scale end)

    local tecla = cfg.ToggleKey
    if typeof(tecla) == "EnumItem" then
        conexiones[#conexiones + 1] = UserInputService.InputBegan:Connect(function(i, procesado)
            if not procesado and i.KeyCode == tecla then ventana:Toggle() end
        end)
    end

    function ventana:SetSize(u)
        if typeof(u) == "UDim2" then
            W, H = u.X.Offset, u.Y.Offset
            aplicarTamano()
        end
    end
    function ventana:SetTheme(n) aplicarTema(n) end
    function ventana:SetToggleKey(k) tecla = k end
    function ventana:SetTitle(t) tit.Text = tostring(t) end
    function ventana:SetAuthor(t) sub.Text = tostring(t) end
    function ventana:FinishInitialization() if primera then primera = false ventana:Open() end end
    ventana.Gui = gui
    function ventana:Destroy()
        for _, f in ipairs(alDestruir) do pcall(f) end
        for _, c in ipairs(conexiones) do pcall(function() c:Disconnect() end) end
        gui:Destroy()
    end

    local avisos = N("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(270, 400), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14) }, gui)
    N("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, avisos)
    N("UIScale", { Scale = math.clamp(escalaValor(), 0.75, 1) }, avisos)
    function ventana:Notify(o)
        o = o or {}
        local t = N("CanvasGroup", { Size = UDim2.fromOffset(260, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, GroupTransparency = 1 }, avisos)
        T(t, "BackgroundColor3", "Tarjeta")
        N("UICorner", { CornerRadius = UDim.new(0, 12) }, t)
        local st = N("UIStroke", { Thickness = 1.5, Color = BLANCO }, t)
        G(N("UIGradient", { Rotation = 20 }, st))
        N("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, t)
        N("UIListLayout", { Padding = UDim.new(0, 3) }, t)
        T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = F_BOLD, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(o.Title or ""), TextTruncate = Enum.TextTruncate.AtEnd }, t), "TextColor3", "Acento")
        T(N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = F_REG, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, RichText = true, Text = tostring(o.Content or o.Desc or "") }, t), "TextColor3", "Texto")
        tw(t, 0.3, { GroupTransparency = 0 })
        task.delay(tonumber(o.Duration) or 4, function()
            if t.Parent then
                tw(t, 0.4, { GroupTransparency = 1 })
                task.delay(0.45, function() if t.Parent then t:Destroy() end end)
            end
        end)
    end

    function ventana:Tab(o)
        o = o or {}
        local tab = {}
        local pag = N("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, Visible = false, ScrollingDirection = Enum.ScrollingDirection.Y }, contenedor)
        T(pag, "ScrollBarImageColor3", "Acento")
        N("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pag)
        N("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, pag)

        local pill = N("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = BLANCO, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = #pestanas + 1, ZIndex = 6 }, barraTabs)
        N("UICorner", { CornerRadius = UDim.new(0, 10) }, pill)
        local gp = G(N("UIGradient", { Rotation = 0 }, pill))
        N("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8) }, pill)
        N("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, pill)
        local img
        if o.Icon then
            img = N("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16), LayoutOrder = 1, Visible = false, ZIndex = 7 }, pill)
            ponIcono(img, o.Icon)
        end
        local lbl = N("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -26, 1, 0), Font = F_BOLD, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(o.Title or ""), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, ZIndex = 7 }, pill)

        local function pintar(activa)
            gp.Enabled = activa
            pill.BackgroundTransparency = activa and 0 or 1
            lbl.TextColor3 = activa and th().Oscuro or th().Sub
            if img then img.ImageColor3 = activa and th().Oscuro or th().Sub end
        end
        pintar(false)
        refrescadores[#refrescadores + 1] = { vivo = function() return pill.Parent ~= nil end, f = function() pintar(pestanaActiva == tab) end }

        function tab:Select()
            if pestanaActiva == tab then return end
            if pestanaActiva then
                pestanaActiva.pag.Visible = false
                pestanaActiva.pintar(false)
            end
            pestanaActiva = tab
            pag.Visible = true
            pag.Position = UDim2.fromOffset(0, 12)
            tw(pag, 0.25, { Position = UDim2.fromOffset(0, 0) })
            pintar(true)
            tituloPag.Text = tostring(o.Title or "")
        end
        tab.pag = pag
        tab.pintar = pintar
        pill.Activated:Connect(function() tab:Select() end)
        pestanas[#pestanas + 1] = tab

        local metodos = construirElementos(pag)
        for k, f in pairs(metodos) do
            tab[k] = function(self, ...) return f(metodos, ...) end
        end
        function tab:Destroy() pill:Destroy() pag:Destroy() end
        if #pestanas == 1 then tab:Select() end
        return tab
    end

    if not cfg.DeferOpen then task.defer(function() ventana:FinishInitialization() end) end
    return ventana
end

return Lib
