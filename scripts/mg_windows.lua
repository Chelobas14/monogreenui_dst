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

print("[monogreen_ui] windows loaded")
