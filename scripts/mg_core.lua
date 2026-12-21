-- Mono Green UI : core palette, global colours, fonts and text/button hooks.

MG.ok_core = true

local GLOBAL = GLOBAL

local function rgb(r, g, b, a)
    return { r / 255, g / 255, b / 255, a or 1 }
end

-- Palette mirrors the reference dark UI: neutral greys with a single green
-- accent. Old field names are kept so every downstream role keeps working;
-- the semantic aliases below make the HTML mapping explicit.
local C = {
    bg            = rgb(10, 13, 16),    -- --bg
    panel         = rgb(17, 22, 26),    -- --inset
    panel2        = rgb(21, 26, 31),    -- --surface
    surface       = rgb(21, 26, 31),    -- --surface (ghost button fill)
    surface2      = rgb(27, 34, 40),    -- --surface-2 (active / hover fill)
    raised        = rgb(24, 30, 36),    -- row hover
    raised2       = rgb(43, 52, 61),    -- ghost button hover border
    line          = rgb(37, 45, 53),    -- --line
    line_soft     = rgb(30, 38, 45),    -- --line-soft
    text          = rgb(243, 245, 247), -- --ink
    text_soft     = rgb(198, 206, 214), -- --ink-soft
    muted         = rgb(139, 149, 161), -- --muted
    dim           = rgb(94, 104, 115),  -- --muted-2
    accent        = rgb(61, 220, 151),  -- --accent
    accent_bright = rgb(110, 231, 160),
    accent_dark   = rgb(44, 197, 132),  -- --accent-2
    accent_deep   = rgb(4, 21, 12),     -- --accent-ink
}
C.inset       = C.panel
C.accent_ink  = C.accent_deep
C.accent_soft = { C.accent[1], C.accent[2], C.accent[3], 0.14 }
C.accent_wash = C.accent_soft
C.slot_select = { C.accent[1], C.accent[2], C.accent[3], 0.35 }
C.tooltip_bg  = { C.panel2[1], C.panel2[2], C.panel2[3], 0.96 }
C.hidden      = { 1, 1, 1, 0 }

MG.C = C

-- Base palette colours (used to recognise colours that must be kept verbatim).
MG.BASE_PALETTE = {
    C.bg, C.panel, C.panel2, C.surface, C.surface2, C.raised, C.raised2,
    C.line, C.line_soft, C.text, C.text_soft, C.muted, C.dim,
    C.accent, C.accent_bright, C.accent_dark, C.accent_deep,
    C.inset, C.accent_ink,
}

local PAL_TOL = 0.02

function MG.is_palette(r, g, b)
    for i = 1, #MG.BASE_PALETTE do
        local c = MG.BASE_PALETTE[i]
        if math.abs(c[1] - r) <= PAL_TOL and math.abs(c[2] - g) <= PAL_TOL and math.abs(c[3] - b) <= PAL_TOL then
            return true
        end
    end
    return false
end

function MG.copy_color(c, a)
    return { c[1], c[2], c[3], a ~= nil and a or (c[4] or 1) }
end

function MG.set_rgba(dst, src)
    dst[1], dst[2], dst[3], dst[4] = src[1], src[2], src[3], src[4] or 1
end

-- Map arbitrary text colour to the monochrome palette.
function MG.map_text_colour(r, g, b, a)
    a = a or 1
    if MG.is_palette(r, g, b) then
        return { r, g, b, a }
    end

    local maxc = math.max(r, g, b)
    local minc = math.min(r, g, b)
    local l = (maxc + minc) * 0.5
    local sat = maxc > 0 and (maxc - minc) / maxc or 0

    local out
    if sat < 0.12 then
        -- achromatic
        if l < 0.30 then
            out = C.text_soft
        elseif l < 0.48 then
            out = C.muted
        elseif l < 0.72 then
            out = C.text_soft
        else
            out = C.text
        end
    elseif r >= g and g >= b and (r - b) > 0.08 then
        -- warm (gold / brown / orange / yellow)
        if l >= 0.55 then
            out = C.text_soft
        elseif l >= 0.32 then
            out = C.muted
        else
            out = C.dim
        end
    elseif g >= r and g >= b then
        -- green
        if l >= 0.75 then
            out = C.accent_bright
        else
            out = C.accent
        end
    else
        -- blue / purple / magenta
        if l >= 0.5 then
            out = C.text_soft
        else
            out = C.muted
        end
    end
    return { out[1], out[2], out[3], a }
end

-- ---------------------------------------------------------------------------
-- Global colours
-- ---------------------------------------------------------------------------
local function assign_global_color(tbl, key, src)
    if type(tbl) == "table" and type(tbl[key]) == "table" then
        MG.set_rgba(tbl[key], src)
    else
        MG.set_rgba(src, src)
    end
end

local function mutate_or_replace(container, key, src)
    local t = container[key]
    if type(t) == "table" then
        MG.set_rgba(t, src)
    else
        container[key] = MG.copy_color(src)
    end
end

do
    local UC = GLOBAL.UICOLOURS
    if type(UC) == "table" then
        -- GOLD must be mutated before UICOLOURS aliases are inspected.
        if type(GLOBAL.GOLD) == "table" then MG.set_rgba(GLOBAL.GOLD, C.text_soft) end
        if type(GLOBAL.GREY) == "table" then MG.set_rgba(GLOBAL.GREY, C.muted) end
        if type(GLOBAL.WHITE) == "table" then MG.set_rgba(GLOBAL.WHITE, C.text) end
        if type(GLOBAL.RED) == "table" then MG.set_rgba(GLOBAL.RED, C.text_soft) end
        if type(GLOBAL.BROWN) == "table" then MG.set_rgba(GLOBAL.BROWN, C.muted) end

        mutate_or_replace(UC, "GOLD_CLICKABLE", C.text_soft)
        mutate_or_replace(UC, "GOLD_FOCUS", C.text)
        mutate_or_replace(UC, "GOLD_SELECTED", C.text_soft)
        mutate_or_replace(UC, "GOLD_UNIMPORTANT", C.muted)
        mutate_or_replace(UC, "HIGHLIGHT_GOLD", C.accent)
        mutate_or_replace(UC, "GOLD", C.text_soft)
        mutate_or_replace(UC, "BROWN_MEDIUM", C.muted)
        mutate_or_replace(UC, "BROWN_DARK", C.dim)
        mutate_or_replace(UC, "BLUE", C.muted)
        mutate_or_replace(UC, "GREY", C.muted)
        mutate_or_replace(UC, "WHITE", C.text)
        mutate_or_replace(UC, "BRONZE", C.accent_dark)
        mutate_or_replace(UC, "EGGSHELL", C.text_soft)
        mutate_or_replace(UC, "IVORY", C.text)
        mutate_or_replace(UC, "IVORY_70", C.muted)
        mutate_or_replace(UC, "PURPLE", C.muted)
        mutate_or_replace(UC, "RED", C.text_soft)
        mutate_or_replace(UC, "SLATE", C.muted)
        mutate_or_replace(UC, "SILVER", C.muted)
        -- BLACK is intentionally left untouched: it is a key colour used by
        -- many widgets that draw dark cards / drop shadows.
    end

    if type(GLOBAL.FRONTEND_TITLE_COLOUR) == "table" then MG.set_rgba(GLOBAL.FRONTEND_TITLE_COLOUR, C.text) end
    if type(GLOBAL.PORTAL_TEXT_COLOUR) == "table" then MG.set_rgba(GLOBAL.PORTAL_TEXT_COLOUR, C.text) end
    if type(GLOBAL.FADE_WHITE_COLOUR) == "table" then MG.set_rgba(GLOBAL.FADE_WHITE_COLOUR, C.text) end
end

-- ---------------------------------------------------------------------------
-- Fonts: every text widget is mapped to the bundled Arial BMFont. The stock
-- font aliases stay loaded (they remain the glyph-fallback chain for
-- controllers/emoji/fallback_*), we only remap the names to "mg_arial".
-- ---------------------------------------------------------------------------
MG.BASE_FONT = "mg_arial"
MG.FONT_MAP = {}

-- Every stock alias declared in fonts.lua, plus the localized aliases that
-- the Russian Language Pack installs at RegisterPrefabs/Start time
-- ("ru_opensans50" etc). All of them are routed to mg_arial by resolve_font.
local alias_globals = {
    "DEFAULTFONT", "DIALOGFONT", "TITLEFONT", "UIFONT", "BUTTONFONT",
    "NEWFONT", "NEWFONT_SMALL", "NEWFONT_OUTLINE", "NEWFONT_OUTLINE_SMALL",
    "NUMBERFONT", "SMALLNUMBERFONT", "BODYTEXTFONT",
    "CHATFONT", "CHATFONT_OUTLINE", "HEADERFONT",
    "TALKINGFONT", "TALKINGFONT_WORMWOOD", "TALKINGFONT_TRADEIN",
    "TALKINGFONT_HERMIT", "TALKINGFONT_CHARLIE",
    "CODEFONT",
    "FALLBACK_FONT", "FALLBACK_FONT_FULL",
    "FALLBACK_FONT_OUTLINE", "FALLBACK_FONT_FULL_OUTLINE",
}

-- Font name constants global to game scripts. DEFAULT_FALLBACK_TABLE and
-- DEFAULT_FALLBACK_TABLE_OUTLINE keep pointing at the stock fallback aliases
-- because they were built when fonts.lua was required.
local function apply_font_globals()
    for _, name in ipairs(alias_globals) do
        if GLOBAL[name] ~= nil then
            GLOBAL[name] = MG.BASE_FONT
        end
    end
end
MG.apply_font_globals = apply_font_globals

do
    local stock_aliases = {
        "opensans", -- DEFAULTFONT / DIALOGFONT
        "bp100", -- TITLEFONT
        "bp50", -- UIFONT
        "buttonfont", -- BUTTONFONT
        "spirequal", "spirequal_small", "spirequal_outline", "spirequal_outline_small",
        "stint-ucr", -- NUMBERFONT / BODYTEXTFONT
        "stint-small", -- SMALLNUMBERFONT
        "stint-ucr20",
        "talkingfont", "talkingfont_wormwood", "talkingfont_tradein",
        "talkingfont_hermit", "talkingfont_charlie",
        "hammerhead", -- HEADERFONT
        "bellefair", -- CHATFONT
        "bellefair_outline", -- CHATFONT_OUTLINE
        "ptmono", -- CODEFONT
        "fallback_font", "fallback_font_full",
        "fallback_font_outline", "fallback_font_full_outline",
        "belisaplumilla50", "belisaplumilla100",
    }
    for _, v in ipairs(stock_aliases) do
        MG.FONT_MAP[v] = MG.BASE_FONT
    end
    for _, name in ipairs(alias_globals) do
        local v = GLOBAL[name]
        if type(v) == "string" and v ~= "" then
            MG.FONT_MAP[v] = MG.BASE_FONT
        end
    end
    apply_font_globals()
end

-- Other mods (the Russian Language Pack in particular) overwrite the global
-- font constants with their own aliases ("ru_opensans50", "ru_bp50", ...)
-- after modmain has run. Route them back to Arial as well: force every string
-- font name to the bundled font; glyphs missing there fall back through the
-- stock fallback chain registered for mg_arial.
local function resolve_font(font)
    if type(font) ~= "string" or font == "" then return font end
    return MG.BASE_FONT
end
MG.resolve_font = resolve_font

do
    local mm = GLOBAL.ModManager
    if type(mm) == "table" and type(mm.RegisterPrefabs) == "function" then
        local orig = mm.RegisterPrefabs
        mm.RegisterPrefabs = function(self, ...)
            local a, b, c, d = orig(self, ...)
            apply_font_globals()
            return a, b, c, d
        end
    end
    if type(GLOBAL.Start) == "function" then
        local orig_start = GLOBAL.Start
        GLOBAL.Start = function(...)
            apply_font_globals()
            local a, b, c, d = orig_start(...)
            apply_font_globals()
            return a, b, c, d
        end
    end
end

-- Text hooks
-- ---------------------------------------------------------------------------
local Text = require "widgets/text"
MG.Text = Text

function MG.fix_text_font(self)
    local f = resolve_font(self.font)
    if f and f ~= self.font then
        if self.inst and self.inst.TextWidget then
            self.inst.TextWidget:SetFont(f)
        end
        self.font = f
    end
end

function Text:SetColour(r, g, b, a)
    local cr, cg, cb, ca
    if type(r) == "table" then
        cr, cg, cb, ca = r[1], r[2], r[3], r[4]
    else
        cr, cg, cb, ca = r, g, b, a
    end
    if cr == nil then cr = 1 end
    if cg == nil then cg = cr end
    if cb == nil then cb = cr end
    if ca == nil then ca = 1 end

    local out
    if self.mg_keep_dark then
        out = { 0, 0, 0, ca * 0.35 }
    else
        out = MG.map_text_colour(cr, cg, cb, ca)
    end
    self.colour = out
    self.inst.TextWidget:SetColour(out[1], out[2], out[3], out[4])
end

function Text:SetAlpha(a)
    local c = self.colour or { 1, 1, 1, 1 }
    a = a or 1
    self.colour = { c[1], c[2], c[3], a }
    self.inst.TextWidget:SetColour(c[1], c[2], c[3], a)
end

function Text:SetFont(font)
    local f = resolve_font(font)
    self.inst.TextWidget:SetFont(f)
    self.font = f
end

AddClassPostConstruct("widgets/text", MG.fix_text_font)

-- TextEdit inherits copies of Text's methods at class-creation time, so patch
-- it explicitly as well.
do
    local ok, TextEdit = GLOBAL.pcall(require, "widgets/textedit")
    if ok and type(TextEdit) == "table" then
        MG.TextEdit = TextEdit
        TextEdit.SetColour = Text.SetColour
        TextEdit.SetAlpha = Text.SetAlpha
        TextEdit.SetFont = Text.SetFont
        AddClassPostConstruct("widgets/textedit", MG.fix_text_font)

        function TextEdit:SetEditCursorColour(r, g, b, a)
            local c = C.accent
            self.inst.TextWidget:SetEditCursorColour(c[1], c[2], c[3], 1)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Button shadow hook
-- ---------------------------------------------------------------------------
do
    local Button = require "widgets/button"
    MG.Button = Button
    local orig_button_settext = Button.SetText
    MG.orig_button_settext = orig_button_settext

    function MG.Button_SetText(self, msg, dropShadow, dropShadowOffset)
        orig_button_settext(self, msg, dropShadow, dropShadowOffset)
        if dropShadow and self.text_shadow then
            self.text_shadow.mg_keep_dark = true
            self.text_shadow:SetColour(0.1, 0.1, 0.1, 1)
        end
    end

    Button.SetText = MG.Button_SetText

    AddClassPostConstruct("widgets/button", function(self)
        local m = self.SetText
        if m == orig_button_settext or m == MG.Button_SetText then
            self.SetText = MG.Button_SetText
        end

        -- Ghost button text states from the reference UI: soft label at rest,
        -- bright on focus, muted when disabled, accent-ink on a filled button.
        -- Widgets that set explicit colours afterwards override these.
        self.textcolour = C.text_soft
        self.textfocuscolour = C.text
        self.textdisabledcolour = C.dim
        self.textselectedcolour = C.accent_ink
        if self.text ~= nil then
            self.text:SetColour(self.textcolour)
        end
    end)
end

print("[monogreen_ui] core loaded")
