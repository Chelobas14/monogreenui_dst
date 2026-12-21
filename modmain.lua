-- Mono Green UI : client-only minimal flat interface.
-- Entry point: registers the bundled Arial BMFont, then loads the palette/text
-- hooks, image classifier, window template wrappers and screen customisations.
-- Every step is guarded so a failure in one part never leaves the game with a
-- half-initialised global.

local pcall, xpcall, debug = GLOBAL.pcall, GLOBAL.xpcall, GLOBAL.debug
local ok_loaded, loaded = pcall(function() return GLOBAL.__monogreen_ui_loaded end)
if ok_loaded and loaded then
    return
end
GLOBAL.__monogreen_ui_loaded = true

MG = {}
GLOBAL.__monogreen_ui = MG

-- ---------------------------------------------------------------------------
-- Bundled Arial font: fonts/mg_arial.zip (font.fnt + KTEX/DXT5 font.tex)
-- prefabs/global.lua registers Asset("FONT", font.filename) for every FONTS
-- entry, and LoadFonts() (GlobalInit) loads it under the alias below.
-- ---------------------------------------------------------------------------
MG.FONT_ALIAS = "mg_arial"
MG.FONT_REL = "fonts/mg_arial.zip"
-- TheSim:LoadFont() expects the real path of the zip (mod prefabs always pass
-- MODROOT.."fonts/..." to Asset("FONT")); the bare "fonts/..." logical path is
-- only valid for stock fonts packed into data/databundles/fonts.zip.
MG.FONT_FILE = MODROOT .. MG.FONT_REL

-- Main-menu illustration: a pre-baked DXT5 texture with a soft alpha mask so
-- the right-hand artwork melts into the flat dark background on the left.
MG.MENU_ART_ATLAS = "images/mg_menu_art.xml"
MG.MENU_ART_TEX = "mg_menu_art.tex"

do
    local ok, err = pcall(function()
        local fonts = GLOBAL.FONTS
        if type(fonts) ~= "table" then return end
        local present = false
        for i = 1, #fonts do
            if fonts[i].alias == MG.FONT_ALIAS then
                present = true
                break
            end
        end
        if not present then
            fonts[#fonts + 1] = {
                filename = MG.FONT_FILE,
                alias = MG.FONT_ALIAS,
                fallback = GLOBAL.DEFAULT_FALLBACK_TABLE_OUTLINE,
            }
        end
    end)
    if not ok then
        print("[monogreen_ui] ERROR registering font: " .. tostring(err))
    end
end

Assets = {
    GLOBAL.Asset("FONT", MG.FONT_FILE),
    GLOBAL.Asset("ATLAS", MG.MENU_ART_ATLAS),
    GLOBAL.Asset("IMAGE", "images/mg_menu_art.tex"),
}

local function load_script(path, flag)
    local ok, err = xpcall(function() modimport(path) end, debug.traceback)
    if not ok then
        print("[monogreen_ui] ERROR while loading " .. path .. ": " .. tostring(err))
        return false
    end
    if flag ~= nil and not MG[flag] then
        print("[monogreen_ui] ERROR: " .. path .. " did not finish (" .. flag .. " missing)")
        return false
    end
    return true
end

if load_script("scripts/mg_core.lua", "ok_core") then
    if load_script("scripts/mg_widgets.lua", "ok_widgets") then
        load_script("scripts/mg_windows.lua", "ok_windows")
        load_script("scripts/mg_screens.lua", "ok_screens")
        load_script("scripts/mg_hud.lua", "ok_hud")
    end
end

print("[monogreen_ui] loaded")
