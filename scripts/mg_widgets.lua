-- Mono Green UI : image / chrome / glyph hooks and atlas role classifier.

MG.ok_widgets = true

local GLOBAL = GLOBAL
local C = MG.C

local Image = require "widgets/image"
local Widget = require "widgets/widget"
local Text = MG.Text or require "widgets/text"
MG.Image = Image
MG.Widget = Widget

-- ---------------------------------------------------------------------------
-- Roles
-- ---------------------------------------------------------------------------
local R = {
    -- Buttons: ghost at rest (surface + hairline border), lighter on hover,
    -- green only for a pressed/primary action, muted when disabled.
    btn_normal            = C.surface,
    btn_hover             = C.surface2,
    btn_down              = C.accent_dark,
    btn_disabled          = C.line_soft,
    btn_selected          = C.accent,
    btn_primary           = C.accent,
    btn_ghost             = C.surface,
    -- Sidebar rows: hover fills surface-2; the active row gets surface-2 plus
    -- a 3 px accent bar (added by update_decor below).
    menu_focus            = C.surface2,
    menu_selected         = C.surface2,
    tab_normal            = C.panel2,
    tab_hover             = C.surface2,
    tab_selected          = C.surface2,
    tab_highlight         = C.accent_wash,
    tab_place             = C.accent_dark,
    tab_researchable      = C.accent_wash,
    tab_researchable_off  = C.panel2,
    row_normal            = C.panel2,
    row_hover             = C.raised,
    row_selected          = C.accent_wash,
    focus_wash            = C.accent_soft,
    window_bg             = C.surface,
    panel                 = C.panel,
    panel2                = C.panel2,
    checkbox_off          = C.panel,
    checkbox_off_focus    = C.surface2,
    checkbox_on           = C.accent,
    checkbox_on_focus     = C.accent_bright,
    checkbox_on_disabled  = C.line_soft,
    checkbox_off_disabled = C.line_soft,
    textbox_normal        = C.panel,
    textbox_hover         = C.surface,
    textbox_focus         = C.accent_deep,
    spinner_normal        = C.panel,
    spinner_focus         = C.panel,
    spinner_changed       = C.accent_wash,
    slot                  = C.surface,
    slot_alt              = C.surface2,
    slot_equip            = C.surface2,
    slot_select           = C.slot_select,
    hud_bg                = C.panel,
    hud_bg_alt            = C.panel2,
    scrollbar_track       = C.line_soft,
    scrollbar_handle      = C.accent_dark,
    divider               = C.line_soft,
    bg                    = C.bg,
    bg_alt                = C.panel,
    tooltip_bg            = C.tooltip_bg,
    -- direct colours used by a few specific rules
    line                  = C.line,
    line_soft             = C.line_soft,
    inset                 = C.panel,
    surface2              = C.surface2,
    accent_soft           = C.accent_soft,
    accent_ink            = C.accent_ink,
    accent                = C.accent,
    accent_bright         = C.accent_bright,
    accent_dark           = C.accent_dark,
    accent_deep           = C.accent_deep,
    text_soft             = C.text_soft,
    text                  = C.text,
    muted                 = C.muted,
    dim                   = C.dim,
}
MG.ROLES = R

-- Roles that get a 1 px outline, and roles that get the active accent bar.
-- Keeping these explicit avoids decorating large background panels.
local FRAME_ROLES = {
    btn_normal = "line", btn_hover = "raised2", btn_down = "accent",
    btn_disabled = "line_soft", btn_selected = "accent",
    btn_primary = "accent", btn_ghost = "line",
    tab_normal = "line", tab_hover = "raised2", tab_selected = "accent",
    spinner_normal = "line", spinner_focus = "accent", spinner_changed = "accent",
    checkbox_off = "line", checkbox_off_focus = "accent",
    checkbox_on = "accent", checkbox_on_focus = "accent_bright",
    textbox_normal = "line", textbox_hover = "raised2", textbox_focus = "accent",
}
local BAR_ROLES = {
    menu_selected = true, tab_selected = true, btn_selected = true,
    btn_primary = true, row_selected = true,
}

local GLYPH_COLORS = {
    normal   = C.text_soft,
    over     = C.accent_bright,
    down     = C.accent,
    disabled = C.dim,
}

-- ---------------------------------------------------------------------------
-- Classifier
-- ---------------------------------------------------------------------------
local NONE = { kind = "none" }
local HIDDEN = { kind = "hidden" }

local function chrome(role) return { kind = "chrome", role = role } end
local function hidden() return HIDDEN end
local function thinline() return { kind = "thinline", role = "line_soft" } end
local function glyph(ch, state) return { kind = "glyph", glyph = ch, state = state or "normal" } end

local function base_name(path)
    if type(path) ~= "string" then return "" end
    local s = path:gsub("\\", "/")
    return (s:match("([^/]+)$") or s):lower()
end

local function state_from_suffix(s)
    if s == "disabled" then return "disabled" end
    if s == "over" or s == "hover" or s == "highlight" or s == "hl" or s == "halfshadow" then return "over" end
    if s == "down" or s == "place" or s == "onclick" then return "down" end
    return "normal"
end

local function btn_role_from_suffix(s)
    local st = state_from_suffix(s)
    if st == "disabled" then return "btn_disabled" end
    if st == "over" then return "btn_hover" end
    if st == "down" then return "btn_down" end
    return "btn_normal"
end

local function ui_classify(n)
    if n:match("^button") or n:match("^in%-window_button") then
        if n:find("disabled", 1, true) then return chrome("btn_disabled") end
        if n:find("place", 1, true) or n:find("onclick", 1, true) or n:find("down", 1, true) then
            return chrome("btn_down")
        end
        if n:find("over", 1, true) or n:find("hl", 1, true) or n:find("highlight", 1, true) or n:find("halfshadow", 1, true) then
            return chrome("btn_hover")
        end
        return chrome("btn_normal")
    end

    if n == "checkbox_off" then return chrome("checkbox_off") end
    if n == "checkbox_off_highlight" then return chrome("checkbox_off_focus") end
    if n == "checkbox_off_disabled" then return chrome("checkbox_off_disabled") end
    if n == "checkbox_on" then return chrome("checkbox_on") end
    if n == "checkbox_on_highlight" then return chrome("checkbox_on_focus") end
    if n == "checkbox_on_disabled" then return chrome("checkbox_on_disabled") end
    if n == "radiobutton_off" then return chrome("checkbox_off") end
    if n == "radiobutton_on" then return chrome("checkbox_on") end

    if n:match("^spinner_") then
        if n:find("focus", 1, true) then return chrome("spinner_focus") end
        if n:find("changing", 1, true) then return chrome("spinner_changed") end
        return chrome("spinner_normal")
    end

    if n:match("^single_option_bg") then return chrome("row_normal") end
    if n == "option_highlight" then return chrome("focus_wash") end

    if n:match("^line_horizontal_") or n:match("^line_vertical_") then return chrome("divider") end
    if n == "scrollbarline" then return chrome("scrollbar_track") end
    if n == "scrollbarbox" then return chrome("scrollbar_handle") end
    if n == "bg_plain" then return chrome("bg") end
    if n == "white_bg" then return chrome("bg_alt") end
    if n:match("^new_label") then return chrome("accent") end
    if n == "update_banner" then return chrome("accent_dark") end
    if n:match("^votewindow_") then return chrome("window_bg") end

    -- Glyphs
    if n:match("^arrow2_up") then return glyph("^", state_from_suffix(n:match("_(%a+)$") or "")) end
    if n:match("^arrow2_down") then return glyph("v", state_from_suffix(n:match("_(%a+)$") or "")) end
    if n:match("^arrow2_left") or n:match("^arrow_left") then
        return glyph("<", state_from_suffix(n:match("_(%a+)$") or ""))
    end
    if n:match("^arrow2_right") or n:match("^arrow_right") then
        return glyph(">", state_from_suffix(n:match("_(%a+)$") or ""))
    end
    if n == "arrow_scrollbar_up" then return glyph("^", "normal") end
    if n == "arrow_scrollbar_down" then return glyph("v", "normal") end
    if n:match("^spin_arrow") then
        return glyph("<", state_from_suffix(n:match("_(%a+)$") or ""))
    end
    local dir = n:match("^crafting_inventory_arrow_([lr])_(%a+)$")
    if dir then
        return glyph(dir == "l" and "<" or ">", state_from_suffix(GLOBAL.select(2, n:match("^crafting_inventory_arrow_([lr])_(%a+)$"))))
    end

    if n == "inventory_corner" or n == "inventory_filler" or n == "inventory_bg_arrow" then
        return hidden()
    end
    return nil
end

local function global_redux_classify(n)
    if n:match("^button_carny_") or n:match("^button_view_sales_") then
        return chrome(btn_role_from_suffix(n:match("_(%a+)$") or ""))
    end
    if n == "listbtn" or n:match("^listbtn_") then
        return chrome(btn_role_from_suffix(n:match("^listbtn_(.+)$") or ""))
    end

    if n == "puppet_focus" or n == "option_highlight" then return chrome("focus_wash") end
    if n == "menu_focus" then return chrome("menu_focus") end
    if n == "menu_selected" then return chrome("menu_selected") end
    if n == "menu_wardrobe_selection" then return chrome("btn_selected") end

    if n == "checkbox_normal" then return chrome("checkbox_off") end
    if n == "checkbox_normal_check" then return chrome("checkbox_on") end
    if n == "checkbox_focus" then return chrome("checkbox_off_focus") end
    if n == "checkbox_focus_check" then return chrome("checkbox_on_focus") end

    if n == "radiobutton_gold_off" or n == "radiobutton_filled_gold_off" then return chrome("checkbox_off") end
    if n == "radiobutton_gold_hover" or n == "radiobutton_filled_gold_hover" then return chrome("checkbox_off_focus") end
    if n == "radiobutton_gold_on" or n == "radiobutton_filled_gold_on" then return chrome("checkbox_on") end
    if n == "radiobutton_filled_gold_new" then return chrome("checkbox_on_focus") end
    if n == "radiobutton_gold_glow" or n == "radiobutton_filled_gold_glow" then return chrome("focus_wash") end

    if n == "scrollbar_arrow_up" then return glyph("^", "normal") end
    if n == "scrollbar_arrow_down" then return glyph("v", "normal") end
    if n:match("^arrow2_left") or n == "arrow_left_disabled" then
        return glyph("<", state_from_suffix(n:match("_(%a+)$") or ""))
    end
    if n:match("^arrow2_right") or n == "arrow_right_disabled" then
        return glyph(">", state_from_suffix(n:match("_(%a+)$") or ""))
    end
    if n == "scrollbar_bar" then return chrome("scrollbar_track") end
    if n == "scrollbar_handle" then return chrome("scrollbar_handle") end

    if n:match("^textbox3_gold") then
        local s = n:match("_(%a+)$") or "normal"
        if s == "hover" then return chrome("textbox_hover") end
        if s == "focus" then return chrome("textbox_focus") end
        return chrome("textbox_normal")
    end

    if n:match("^spinner_background_") then
        local s = n:match("^spinner_background_(.+)$")
        if s == "edited" then return chrome("spinner_changed") end
        return chrome("spinner_normal")
    end
    if n == "spinner_focus" then return chrome("spinner_focus") end
    if n == "wardrobe_spinner_bg" then return chrome("spinner_normal") end
    if n == "wardrobe_spinner_bg_focus" then return chrome("spinner_focus") end

    if n == "item_divider" or n == "shop_dialog_divider" then return chrome("divider") end
    if n:match("^list_divider_") then
        if n:match("_1$") then return chrome("divider") end
        return hidden()
    end

    if n == "progressbar_wxplarge_frame" then return chrome("line_soft") end
    if n == "progressbar_wxplarge_fill" then return chrome("accent") end
    if n == "progressbar_wxplarge_glow" then return chrome("accent_deep") end

    return nil
end

local function frontend_redux_classify(n)
    if n == "listitem_thick_normal" or n == "serverlist_listitem_normal" then return chrome("row_normal") end
    if n == "listitem_thick_hover" or n == "serverlist_listitem_hover" then return chrome("row_hover") end
    if n == "listitem_thick_selected" or n == "serverlist_listitem_selected" then return chrome("row_selected") end

    if n == "list_tabs_normal" then return chrome("tab_normal") end
    if n == "list_tabs_selected" then return chrome("tab_selected") end
    if n == "list_tabs_hover" then return chrome("focus_wash") end

    if n == "achievement_backing" then return chrome("row_normal") end
    if n == "achievement_backing_hover" then return chrome("row_hover") end
    if n == "achievement_backing_selected" then return chrome("row_selected") end

    if n:match("^button_shop_vshort_") then
        return chrome(btn_role_from_suffix(n:match("_(%a+)$") or ""))
    end
    if n == "shop_item_row" then return chrome("row_normal") end

    if n == "achievements_divider_top" or n == "achievements_divider_bottom"
        or n == "achievements_wide_divider_top" or n == "achievements_wide_divider_bottom" then
        return thinline()
    end
    if n == "menu_wardrobe_focus" then return chrome("focus_wash") end
    return nil
end

local function frontend_classify(n)
    if n == "button_long" or n == "button_xlong" or n == "button_square" then
        return chrome("btn_normal")
    end
    if n:match("^button_long_") or n:match("^button_xlong_") or n:match("^button_square_") then
        return chrome(btn_role_from_suffix(n:match("_(%a+)$") or ""))
    end

    if n == "tab1_button" or n == "tab2_button" then return chrome("tab_normal") end
    if n == "tab1_button_highlight" or n == "tab2_button_highlight" then return chrome("tab_hover") end
    if n == "tab1_selected" or n == "tab2_selected" then return chrome("tab_selected") end

    if n == "scribble_black" then return chrome("tooltip_bg") end
    if n == "turnarrow_icon" then return glyph("<", "normal") end
    if n == "turnarrow_icon_over" then return glyph("<", "over") end

    if n == "submenu_greybox" or n == "sidemenu_bg" or n == "nav_bg_med" or n == "nav_bg_short" then
        return chrome("bg_alt")
    end
    if n == "nav_selected" or n == "nav_selected2" then return chrome("accent_deep") end

    if n == "textbox_solid_gold" or n == "textbox_solid_grey" or n == "textbox_outline_grey" then
        return chrome("textbox_normal")
    end
    if n == "textbox_outline_white" then return chrome("textbox_hover") end
    return nil
end

local function hud_classify(n)
    if n == "inventory_bg" or n == "craft_bg" then return chrome("hud_bg") end
    if n == "inventory_bg_cover" or n == "craft_bg_cover" then return chrome("hud_bg_alt") end
    if n == "inventory_bg_arrow" or n == "inventory_corner" or n == "inventory_filler" then return hidden() end

    if n == "inv_slot" then return chrome("slot") end
    if n:match("^inv_slot_") then return chrome("slot_alt") end
    if n:match("^equip_slot") then return chrome("slot_equip") end
    if n == "slot_select" then return chrome("slot_select") end

    if n == "craft_slot" then return chrome("slot") end
    if n == "craft_slot_place" then return chrome("accent_deep") end
    if n == "craft_slot_locked_highlight" then return chrome("accent") end
    if n == "craft_slotbg" then return chrome("slot_alt") end
    if n == "craft_sep" or n == "craft_sep_h" or n == "craft_end_short" then return chrome("divider") end

    if n:match("^tab_") then
        if n == "tab_normal" or n == "tab_researchable_off" then return chrome("tab_normal") end
        if n == "tab_selected" then return chrome("tab_selected") end
        if n == "tab_highlight" then return chrome("tab_highlight") end
        if n == "tab_place" then return chrome("tab_place") end
        if n == "tab_researchable" then return chrome("tab_researchable") end
        return chrome("tab_normal")
    end

    if n == "craft_end_normal" then return glyph("^", "normal") end
    if n == "craft_end_normal_mouseover" then return glyph("^", "over") end
    if n == "craft_end_normal_disabled" then return glyph("^", "disabled") end
    if n == "turnarrow_icon" then return glyph("<", "normal") end
    if n == "turnarrow_icon_over" then return glyph("<", "over") end

    if n:match("^fishing_slot_") or n:match("^cook_slot_") then return chrome("slot_alt") end
    if n == "slingshot_ammo_slot" or n == "sisturn_slot_petals" then return chrome("slot_alt") end
    if n == "battlesong_slot" or n == "elixir_slot" or n == "houndstooth_ammo_slot"
        or n == "preparedfood_slot" or n == "soul_slot" or n == "spore_slot"
        or n == "turf_slot" or n == "yotb_sewing_slot" then
        return chrome("slot_alt")
    end
    return nil
end

local function crafting_menu_classify(n)
    if n == "backing" or n == "side" or n == "skins_backing" then return chrome("window_bg") end
    if n == "top" or n == "bottom" or n == "page_bg" or n == "pinslot_unpin_backing" then return chrome("panel2") end
    if n == "horizontal_bar" then return chrome("divider") end
    if n == "page_arrow" then return glyph(">", "normal") end
    if n == "page_arrow_hl" then return glyph(">", "over") end

    -- Frame textures are transparent inserts that sit behind the slot content
    -- (ImageButton:MoveToBack); replacing them with an opaque quad would hide
    -- the recipe icon, so keep them invisible like the filter frames.
    if n == "slot_frame" or n == "slot_frame_highlight" or n == "slot_frame_select" then
        return hidden()
    end
    if n == "slot_bg" then return chrome("slot") end
    if n == "slot_bg_buffered" then return chrome("accent_dark") end
    if n == "slot_bg_prototype" or n == "slot_bg_missing_mats" then return chrome("slot_alt") end

    if n == "filterslot_frame" or n == "filterslot_frame_highlight" or n == "filterslot_frame_select" then
        return hidden()
    end
    if n == "filterslot_bg" then return chrome("slot") end
    if n == "filterslot_bg_highlight" then return chrome("accent_deep") end
    if n == "filterslot_bg_buffered" then return chrome("accent_dark") end

    if n == "pinslot_bg" then return chrome("slot") end
    if n == "pinslot_bg_buffered" then return chrome("accent_dark") end
    if n == "pinslot_bg_missing_mats" or n == "pinslot_bg_prototype" then return chrome("slot_alt") end
    if n == "pinslot_unpin_button" then return chrome("btn_normal") end

    if n == "crafting_tab" then return chrome("tab_normal") end

    if n == "scrollbar_arrow_up" then return glyph("^", "normal") end
    if n == "scrollbar_arrow_up_hl" then return glyph("^", "over") end
    if n == "scrollbar_arrow_down" then return glyph("v", "normal") end
    if n == "scrollbar_arrow_down_hl" then return glyph("v", "over") end
    if n == "scrollbar_bar" then return chrome("scrollbar_track") end
    if n == "scrollbar_handle" then return chrome("scrollbar_handle") end

    if n == "popup_end" or n == "popup_short" then return chrome("tooltip_bg") end
    return nil
end

local function textboxes_classify(n)
    if n:match("^textbox2_") then return chrome("textbox_normal") end
    if n:match("^textbox3_gold") then
        local s = n:match("_(%a+)$") or "normal"
        if s == "hover" then return chrome("textbox_hover") end
        if s == "focus" then return chrome("textbox_focus") end
        return chrome("textbox_normal")
    end
    if n == "textbox_long" or n == "textbox_short" then return chrome("textbox_normal") end
    if n == "textbox_long_over" or n == "textbox_short_over" then return chrome("textbox_hover") end
    if n == "speech_bubble" then return chrome("tooltip_bg") end
    return nil
end

local function classify_raw(abase, n)
    if abase == "ui.xml" then
        return ui_classify(n)
    elseif abase == "global_redux.xml" then
        return global_redux_classify(n)
    elseif abase == "frontend_redux.xml" then
        return frontend_redux_classify(n)
    elseif abase == "frontend.xml" then
        return frontend_classify(n)
    elseif abase == "hud.xml" or abase == "hud2.xml" then
        return hud_classify(n)
    elseif abase == "crafting_menu.xml" then
        return crafting_menu_classify(n)
    elseif abase == "textboxes.xml" then
        return textboxes_classify(n)
    elseif abase == "bg_redux_dark_right.xml" then
        if n == "dark_right" then return chrome("bg") end
    elseif abase == "bg_redux_dark_sidebar.xml" or abase == "bg_redux_black_sidebar.xml" then
        if n == "dark_sidebar" or n == "black_sidebar" then return chrome("bg_alt") end
    elseif abase == "fepanel_fills.xml" then
        if n:match("^panel_fill_") then return chrome("window_bg") end
    elseif abase == "options_bg.xml" then
        if n:match("^options_panel_bg") then return chrome("window_bg") end
    elseif abase == "options.xml" then
        if n == "panel_frame" then return chrome("window_bg") end
    elseif abase == "fepanels_redux.xml" then
        if n:match("^shop_panel") then return chrome("window_bg") end
    elseif abase == "globalpanels2.xml" then
        if n == "panel_long" or n == "panel_upsell" then return chrome("window_bg") end
    elseif abase == "dialogcurly_9slice.xml" or abase == "dialogrect_9slice.xml" then
        if n == "center" then return chrome("window_bg") end
        return hidden()
    end
    return nil
end

local CLASSIFY_CACHE = {}
function MG.classify(atlas, tex)
    if type(tex) ~= "string" then return NONE end
    local abase = base_name(atlas)
    local key = abase .. "|" .. tex:lower()
    local hit = CLASSIFY_CACHE[key]
    if hit ~= nil then return hit end
    local n = tex:lower():gsub("%.tex$", "")
    local res = classify_raw(abase, n) or NONE
    CLASSIFY_CACHE[key] = res
    return res
end

-- ---------------------------------------------------------------------------
-- Image hooks
-- ---------------------------------------------------------------------------
local UI_ATLAS_RESOLVED = GLOBAL.resolvefilepath("images/ui.xml")
local WHITE_TEX = "white.tex"

MG.ImageOrig = {
    SetTexture = Image.SetTexture,
    SetTint = Image.SetTint,
    OnMouseOver = Image.OnMouseOver,
    OnMouseOut = Image.OnMouseOut,
    OnEnable = Image.OnEnable,
    OnDisable = Image.OnDisable,
}

local function update_glyph(self, info, req_a)
    local g = self.mg_glyph
    if not g then return end
    if not info or info.kind ~= "glyph" or req_a <= 0.01 then
        g:Hide()
        return
    end
    local col = GLYPH_COLORS[info.state] or GLYPH_COLORS.normal
    g:Show()
    if g.mg_glyph_char ~= info.glyph then
        g.mg_glyph_char = info.glyph
        g:SetString(info.glyph)
    end
    g:SetColour(col[1], col[2], col[3], col[4] * req_a)
end

local function ensure_glyph(self, ch)
    local g = self.mg_glyph
    if not g then
        g = Text(MG.BASE_FONT, 18, ch, C.text_soft)
        g:SetHAlign(GLOBAL.ANCHOR_MIDDLE)
        g:SetVAlign(GLOBAL.ANCHOR_MIDDLE)
        g:SetClickable(false)
        self:AddChild(g)
        self.mg_glyph = g
        g.mg_glyph_char = ch
    end
    return g
end

-- ---------------------------------------------------------------------------
-- Component decor: a 1 px outline for button-like chrome and a 3 px accent
-- bar for the active row. All pieces are plain white quads tinted from the
-- palette, so they follow the widget's scale/position automatically.
-- ---------------------------------------------------------------------------
local function decor_color(name)
    if name == "accent" then return C.accent end
    if name == "accent_bright" then return C.accent_bright end
    if name == "raised2" then return C.raised2 end
    if name == "line_soft" then return C.line_soft end
    return C.line
end

local function place_quad(img, w, h, x, y, col, a)
    img:SetSize(math.max(1, w), math.max(1, h))
    img:SetPosition(x, y, 0)
    img:SetTint(col[1], col[2], col[3], a or 1)
    img:SetClickable(false)
end

-- The white.tex quad is stretched to the size of whatever texture it replaces,
-- so a chrome quad only matches its logical box as long as the widget scale is
-- 1:1. Widgets that are scaled down afterwards (the stock carny buttons inside
-- Menu items get SetScale(0.7)) would otherwise draw oversized plates that
-- overlap their neighbours; mg_quad_scale lets those call sites shrink the
-- quad back so the visible box always equals the layout slot.
function Image:SetMgQuadScale(sx, sy)
    self.mg_quad_sx = sx or 1
    self.mg_quad_sy = sy or sx or 1
    if self.inst and self.inst.ImageWidget and self.mg_cur_kind ~= nil then
        self.mg_decor_key = nil
        apply_display(self, self.mg_cur_atlas or self.mg_base_atlas,
                      self.mg_cur_tex or self.mg_base_tex)
    end
end

local function update_decor(self, w, h)
    w, h = w or 40, h or 20
    local kind = self.mg_cur_kind
    local role = self.mg_cur_role
    local key = tostring(kind) .. "|" .. tostring(role) .. "|"
        .. math.floor(w + 0.5) .. "x" .. math.floor(h + 0.5)
    if self.mg_decor_key == key then return end
    self.mg_decor_key = key

    -- Scaled quads: the outline/bar children live in unscaled image space, so
    -- they must be compensated by the inverse quad scale to stay hairlines.
    local qsx = self.mg_quad_sx or 1
    local qsy = self.mg_quad_sy or qsx
    local csx = 1 / qsx
    local csy = 1 / qsy

    local frame_col = (kind == "chrome") and FRAME_ROLES[role] or nil
    local show_bar = (kind == "chrome") and BAR_ROLES[role] or false

    if frame_col then
        if not self.mg_edges then
            local e = {}
            for i = 1, 4 do
                e[i] = self:AddChild(Image("images/ui.xml", "white.tex"))
            end
            self.mg_edges = e
        end
        local col = decor_color(frame_col)
        local e = self.mg_edges
        place_quad(e[1], w * csx, 1 * csy, 0, (h - 1) * 0.5, col)
        place_quad(e[2], w * csx, 1 * csy, 0, -(h - 1) * 0.5, col)
        place_quad(e[3], 1 * csx, h * csy, -(w - 1) * 0.5, 0, col)
        place_quad(e[4], 1 * csx, h * csy, (w - 1) * 0.5, 0, col)
        for i = 1, 4 do e[i]:Show() end
    elseif self.mg_edges then
        for i = 1, 4 do self.mg_edges[i]:Hide() end
    end

    if show_bar then
        if not self.mg_bar then
            self.mg_bar = self:AddChild(Image("images/ui.xml", "white.tex"))
        end
        -- 5 native px reads as ~3 px on the 0.6-scaled menu rows; keep the bar
        -- at a constant screen thickness under quad scaling as well.
        place_quad(self.mg_bar, 5 * csx, math.max(1, h - 10) * csy, 0, 0, C.accent)
        self.mg_bar:SetPosition(-w * 0.5 + 2.5 * csx, 0, 0)
        self.mg_bar:Show()
    elseif self.mg_bar then
        self.mg_bar:Hide()
    end
end

local function apply_display(self, atlas, tex, default_tex)
    local info = MG.classify(atlas, tex)
    if self.mg_force_role ~= nil then
        info = { kind = "chrome", role = self.mg_force_role }
    end
    self.mg_cur_kind = info.kind
    self.mg_cur_role = info.role
    self.mg_cur_glyph = info

    local req = self.mg_req_tint or { 1, 1, 1, 1 }
    local req_a = req[4] or 1
    local iw = self.inst.ImageWidget

    if info.kind == "none" then
        iw:SetTexture(atlas, tex, default_tex)
        if self.mg_glyph then self.mg_glyph:Hide() end
        iw:SetTint(req[1], req[2], req[3], req[4])
        self.tint = { req[1], req[2], req[3], req[4] }
        -- Image:SetTexture always refreshes the transform; skipping it leaves
        -- freshly assigned textures (recipe tiles, inventory images) invisible.
        update_decor(self, 0, 0)
        self.inst.UITransform:UpdateTransform()
        return
    end

    -- Read original region metrics first, then replace the picture with a flat
    -- coloured quad of the same size (optionally shrunk via SetMgQuadScale so
    -- widgets that are scaled down by their parent keep a correct footprint).
    iw:SetTexture(atlas, tex, default_tex)
    local w, h = iw:GetSize()
    iw:SetTexture(UI_ATLAS_RESOLVED, WHITE_TEX)

    if info.kind == "thinline" and h > 2 then
        h = 2
    end
    local qsx = self.mg_quad_sx or 1
    local qsy = self.mg_quad_sy or qsx
    iw:SetSize(w * qsx, h * qsy)

    if info.kind == "chrome" or info.kind == "thinline" then
        local role = R[info.role] or C.panel
        local a = req_a <= 0.01 and 0 or (role[4] or 1)
        iw:SetTint(role[1], role[2], role[3], a)
        self.tint = { role[1], role[2], role[3], a }
        if self.mg_glyph then self.mg_glyph:Hide() end
    elseif info.kind == "hidden" then
        iw:SetTint(1, 1, 1, 0)
        self.tint = { 1, 1, 1, 0 }
        if self.mg_glyph then self.mg_glyph:Hide() end
    elseif info.kind == "glyph" then
        iw:SetTint(1, 1, 1, 0)
        self.tint = { 1, 1, 1, 0 }
        local g = ensure_glyph(self, info.glyph)
        local sz = math.max(8, math.floor(math.min(w, h) * 0.82 + 0.5))
        if g.mg_glyph_size ~= sz then
            g.mg_glyph_size = sz
            g:SetSize(sz)
        end
        update_glyph(self, info, req_a)
    end

    update_decor(self, w, h)
    self.inst.UITransform:UpdateTransform()
end

function Image:SetTexture(atlas, tex, default_tex)
    local resolved = type(atlas) == "string" and GLOBAL.resolvefilepath(atlas) or atlas
    self.mg_base_atlas = resolved
    self.mg_base_tex = tex
    self.mg_cur_atlas = resolved
    self.mg_cur_tex = tex
    self.atlas = resolved
    self.texture = tex
    apply_display(self, resolved, tex, default_tex)
end

function Image:SetMouseOverTexture(atlas, tex)
    local resolved = type(atlas) == "string" and GLOBAL.resolvefilepath(atlas) or atlas
    self.mg_mo_atlas = resolved
    self.mg_mo_tex = tex
    self.mouseovertex = tex
end

function Image:SetDisabledTexture(atlas, tex)
    local resolved = type(atlas) == "string" and GLOBAL.resolvefilepath(atlas) or atlas
    self.mg_dis_atlas = resolved
    self.mg_dis_tex = tex
    self.disabledtex = tex
end

function Image:SetTint(r, g, b, a)
    if type(r) == "table" then
        r, g, b, a = r[1], r[2], r[3], r[4]
    end
    if r == nil then r = 1 end
    if g == nil then g = r end
    if b == nil then b = r end
    if a == nil then a = 1 end
    self.mg_req_tint = { r, g, b, a }

    local kind = self.mg_cur_kind or "none"
    local iw = self.inst and self.inst.ImageWidget
    if not iw then return end

    if kind == "chrome" or kind == "thinline" then
        local role_name = self.mg_force_role or self.mg_cur_role
        local role = R[role_name] or C.panel
        local aa = a <= 0.01 and 0 or (role[4] or 1)
        iw:SetTint(role[1], role[2], role[3], aa)
        self.tint = { role[1], role[2], role[3], aa }
        if kind == "chrome" then
            local w, h = iw:GetSize()
            update_decor(self, w, h)
        end
    elseif kind == "hidden" then
        iw:SetTint(1, 1, 1, 0)
        self.tint = { 1, 1, 1, 0 }
    elseif kind == "glyph" then
        iw:SetTint(1, 1, 1, 0)
        self.tint = { 1, 1, 1, 0 }
        update_glyph(self, self.mg_cur_glyph, a)
    else
        iw:SetTint(r, g, b, a)
        self.tint = { r, g, b, a }
    end
end

function Image:OnMouseOver()
    if self.enabled and self.mg_mo_tex then
        self.mg_cur_atlas = self.mg_mo_atlas
        self.mg_cur_tex = self.mg_mo_tex
        apply_display(self, self.mg_mo_atlas, self.mg_mo_tex)
    end
    Widget.OnMouseOver(self)
end

function Image:OnMouseOut()
    if self.enabled and self.mg_mo_tex then
        self.mg_cur_atlas = self.mg_base_atlas
        self.mg_cur_tex = self.mg_base_tex
        apply_display(self, self.mg_base_atlas, self.mg_base_tex)
    end
    Widget.OnMouseOut(self)
end

function Image:OnEnable()
    if self.mouse_over_self then
        self:OnMouseOver()
    elseif self.mg_base_tex then
        self.mg_cur_atlas = self.mg_base_atlas
        self.mg_cur_tex = self.mg_base_tex
        apply_display(self, self.mg_base_atlas, self.mg_base_tex)
    end
end

function Image:OnDisable()
    if self.mg_dis_tex then
        self.mg_cur_atlas = self.mg_dis_atlas
        self.mg_cur_tex = self.mg_dis_tex
        apply_display(self, self.mg_dis_atlas, self.mg_dis_tex)
    end
end

print("[monogreen_ui] widgets loaded")
