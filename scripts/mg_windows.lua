-- Mono Green UI : dialog window template wrappers.
--
-- The flat background of CurlyWindow / RectangleWindow is only the nine-slice
-- `center` region, drawn at 1:1 (sizeX x sizeY px), while the button row lives
-- under the bottom crown which is scaled by 0.7 (and every carny button image
-- is scaled by another 0.7 inside the Menu).
--
-- Stock CurlyWindow clamps narrow dialogs down to 190 px, which is narrower
-- than a single 211 px carny_xlong button (e.g. PauseScreen passes sizeX = 0).
-- These wrappers keep the template mechanics intact but:
--   * CurlyWindow: enforce a comfortable minimum width so the title, body and
--     pause-menu buttons always sit inside the panel.
--   * both windows: when bottom_buttons are supplied, grow the panel until the
--     horizontal button row fits with a small margin on each side. The style
--     and spacing rules are mirrored from the stock implementation.

MG.ok_windows = true

local GLOBAL = GLOBAL

MG.CURLY_MIN_WIDTH = 360     -- px: Fits the 28 px "Don't Starve Together" title and a 211 px button column
MG.WINDOW_ROW_MARGIN = 24    -- px: breathing room between the button row and the panel edge
MG.CROWN_SCALE = 0.7         -- TEMPLATES.*Window: SetScale(0.7, 0.7) applies to the crowns
MG.BUTTON_IMAGE_SCALE = 0.7  -- Menu:AddItem -> button.image:SetScale(.7) for carny_long / carny_xlong
MG.BTN_XLONG_IMAGE_W = 431   -- button_carny_xlong_normal.tex size in global_redux.tex
MG.BTN_LONG_IMAGE_W = 320    -- button_carny_long_normal.tex size in global_redux.tex

local function count_row_buttons(buttons)
    if type(buttons) ~= "table" then return 0 end
    local n = 0
    for i = 1, #buttons do
        local v = buttons[i]
        -- Custom widgets (v.widget) have arbitrary sizes; leave those dialogs alone.
        if type(v) == "table" and v.widget ~= nil then return 0 end
        n = i
    end
    return n
end

local function fit_bottom_buttons(sizeX, max_w, bottom_buttons, button_spacing)
    local n = count_row_buttons(bottom_buttons)
    if n <= 0 then return sizeX end

    local X = sizeX
    local style, spacing
    for _ = 1, 2 do
        if button_spacing ~= nil then
            style = "carny_long"
            spacing = button_spacing
        elseif X / n > 209 then
            style = "carny_xlong"
            spacing = 320
        else
            style = "carny_long"
            spacing = 230
        end
        local image_w = (style == "carny_xlong") and MG.BTN_XLONG_IMAGE_W or MG.BTN_LONG_IMAGE_W
        local button_w = image_w * MG.BUTTON_IMAGE_SCALE              -- inside the bottom crown
        local row_w = (spacing * (n - 1) + button_w) * MG.CROWN_SCALE  -- on screen
        local needed = row_w + MG.WINDOW_ROW_MARGIN * 2
        if needed > X then
            X = math.min(max_w, needed)
        end
    end
    return X
end

local ok, TEMPLATES = GLOBAL.pcall(GLOBAL.require, "widgets/redux/templates")
if ok and type(TEMPLATES) == "table" then
    MG.TEMPLATES = TEMPLATES
    MG.templates_list = { TEMPLATES }

    if not MG.window_templates_wrapped then
        MG.window_templates_wrapped = true

        local orig_curly = TEMPLATES.CurlyWindow
        local orig_rect = TEMPLATES.RectangleWindow

        if type(orig_curly) == "function" then
            TEMPLATES.CurlyWindow = function(sizeX, sizeY, title_text, bottom_buttons, button_spacing, body_text)
                local X = GLOBAL.math.clamp(sizeX or 200, 190, 1000)
                if X < MG.CURLY_MIN_WIDTH then
                    X = MG.CURLY_MIN_WIDTH
                end
                X = fit_bottom_buttons(X, 1000, bottom_buttons, button_spacing)
                return orig_curly(X, sizeY, title_text, bottom_buttons, button_spacing, body_text)
            end
        else
            print("[monogreen_ui] WARNING: TEMPLATES.CurlyWindow is not a function")
        end

        if type(orig_rect) == "function" then
            TEMPLATES.RectangleWindow = function(sizeX, sizeY, title_text, bottom_buttons, button_spacing, body_text)
                local X = GLOBAL.math.clamp(sizeX or 200, 90, 1190)
                X = fit_bottom_buttons(X, 1190, bottom_buttons, button_spacing)
                return orig_rect(X, sizeY, title_text, bottom_buttons, button_spacing, body_text)
            end
        else
            print("[monogreen_ui] WARNING: TEMPLATES.RectangleWindow is not a function")
        end
    end
else
    print("[monogreen_ui] ERROR: could not load widgets/redux/templates for window wrappers")
end

-- Some other mods replace the whole widgets/redux/templates module table in
-- package.loaded (and therefore require() returns a fresh table). Keep a list
-- of every templates table we have ever seen so the per-screen patches can be
-- applied to all of them.
do
    local ok_pkg, pkg = GLOBAL.pcall(GLOBAL.require, "package")
    if ok_pkg and type(pkg) == "table" and type(pkg.loaded) == "table" then
        local orig_require = GLOBAL.require
        GLOBAL.require = function(name, ...)
            local r = orig_require(name, ...)
            if name == "widgets/redux/templates" and type(r) == "table" then
                local seen = false
                for _, t in ipairs(MG.templates_list or {}) do
                    if t == r then seen = true break end
                end
                if not seen then
                    MG.templates_list[#MG.templates_list + 1] = r
                    MG.on_templates_table(r)
                end
            end
            return r
        end
    end
end

-- ---------------------------------------------------------------------------
-- Dialog chrome: header strip, footer strip, flat panel border.
--
-- The stock dialog crowns / feet are re-coloured by the Image classifier, but
-- they carry no separation lines, so a long option list visually bleeds into
-- the title and the buttons run into the panel edge. For every Curly/Rectangle
-- window we add:
--   * a hairline under the header (title crown),
--   * a hairline above the footer (bottom crown) plus a soft inset fill behind
--     the button row -- mirroring the reference design's .win-head/.win-foot,
--   * a 1 px outline around the whole panel.
-- All decorations live inside the window root, so they follow its position,
-- scale and visibility automatically.
-- ---------------------------------------------------------------------------
local WHITE_ATLAS = "images/ui.xml"
local WHITE = "white.tex"

local function rect(parent, x, y, w, h, col, a)
    local img = parent:AddChild(Image(WHITE_ATLAS, WHITE))
    img:SetSize(math.max(1, w), math.max(1, h))
    img:SetPosition(x, y, 0)
    img:SetTint(col[1], col[2], col[3], a or col[4] or 1)
    img:SetClickable(false)
    return img
end

local C = MG.C

-- The stock crown images are 9-slice quads; Widget:GetHeight() returns the
-- scaled region height, which is what we need to place the separator lines.
local function widget_height(w, fallback)
    if w ~= nil and type(w.GetHeight) == "function" then
        local ok, h = GLOBAL.pcall(w.GetHeight, w)
        if ok and type(h) == "number" and h > 0 then
            return h
        end
    end
    return fallback
end

function MG.decorate_window(win)
    if win == nil or win.mg_decorated then return end
    win.mg_decorated = true

    local root = win.root or win
    local w = win.sizeX or 500
    local h = win.sizeY or 400

    -- Panel outline (drawn over the flat background quad).
    local frame = Widget("mg_frame")
    frame:SetClickable(false)
    root:AddChild(frame)
    rect(frame, 0, h * 0.5 - 0.5, w, 1, C.line)          -- top
    rect(frame, 0, -h * 0.5 + 0.5, w, 1, C.line)         -- bottom
    rect(frame, -w * 0.5 + 0.5, 0, 1, h, C.line)         -- left
    rect(frame, w * 0.5 - 0.5, 0, 1, h, C.line)          -- right

    local head = win.top_crown ~= nil and win.top_crown
                 or (win.GetTopCrown ~= nil and win:GetTopCrown()) or nil
    if head ~= nil then
        -- Header divider sits at the bottom edge of the title crown; the crown
        -- itself spans [top-hc*0.5, top+hc*0.5].
        local hc = widget_height(head.image, 76)
        rect(root, 0, h * 0.5 - hc * 0.5, w - 2, 1, C.line_soft)
        if head.title ~= nil then
            head.title:SetColour(C.text)
        end
    end

    local foot = win.bottom_crown ~= nil and win.bottom_crown
                 or (win.GetBottomCrown ~= nil and win:GetBottomCrown()) or nil
    if foot ~= nil then
        local fc = widget_height(foot.image, 80)
        local y0 = -h * 0.5 + fc * 0.5
        -- Soft inset band behind the button row + separator above it.
        rect(root, 0, y0 - fc * 0.5, w - 2, fc, C.panel, 0.75)
        rect(root, 0, y0, w - 2, 1, C.line_soft)
    end
end

-- Wrap the template factories on every known templates table.
function MG.on_templates_table(T)
    if T == nil or T.mg_decor_wrapped then return end
    T.mg_decor_wrapped = true

    local ok_req, WindowClass = GLOBAL.pcall(GLOBAL.require, "widgets/redux/window")
    local decorate_all = function(win)
        MG.decorate_window(win)
        -- CurlyWindow builds an inner RectangleWindow for its body.
        if win ~= nil and win.rect ~= nil then
            MG.decorate_window(win.rect)
        end
    end

    if type(T.CurlyWindow) == "function" and not T.CurlyWindow.mg_decor then
        local prev = T.CurlyWindow
        T.CurlyWindow = function(...)
            local win = prev(...)
            GLOBAL.pcall(decorate_all, win)
            return win
        end
        T.CurlyWindow.mg_decor = true
    end
    if type(T.RectangleWindow) == "function" and not T.RectangleWindow.mg_decor then
        local prev = T.RectangleWindow
        T.RectangleWindow = function(...)
            local win = prev(...)
            GLOBAL.pcall(decorate_all, win)
            return win
        end
        T.RectangleWindow.mg_decor = true
    end

    -- Fallback for windows created through paths that bypass the factories
    -- above (e.g. the class constructed directly): patch the widget classes.
    if ok_req and type(WindowClass) == "table" and not WindowClass.mg_decor_post then
        WindowClass.mg_decor_post = true
        AddClassPostConstruct("widgets/redux/window", function(self)
            -- sizeX/sizeY are set in the constructor before post-construct.
            GLOBAL.pcall(function() MG.schedule_window_decor(self) end)
        end)
    end
end

MG.on_templates_table(TEMPLATES)

-- Decorating needs the final layout; a one-frame delay keeps crowns/sizes
-- settled and is cheap.
function MG.schedule_window_decor(win)
    if win == nil or win.mg_decor_scheduled or win.mg_decorated then return end
    win.mg_decor_scheduled = true
    if win.DoTaskInTime ~= nil then
        win:DoTaskInTime(0, function() MG.decorate_window(win) end)
    else
        MG.decorate_window(win)
    end
end

print("[monogreen_ui] windows loaded")
