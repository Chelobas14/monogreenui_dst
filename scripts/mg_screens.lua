-- Mono Green UI : screen-level customisations.

MG.ok_screens = true

local GLOBAL = GLOBAL
local C = MG.C
local Text = MG.Text
local Image = MG.Image
local Widget = MG.Widget

local function add_rect(parent, x, y, w, h, colour)
    local img = parent:AddChild(Image("images/ui.xml", "white.tex"))
    img:SetSize(w, h)
    img:SetPosition(x, y, 0)
    img:SetTint(colour[1], colour[2], colour[3], colour[4] or 1)
    return img
end

local function add_label(parent, left, y, region_w, size, str, colour)
    local t = parent:AddChild(Text(MG.BASE_FONT, size, str, colour))
    t:SetRegionSize(region_w, math.ceil(size * 1.4))
    t:SetHAlign(GLOBAL.ANCHOR_LEFT)
    t:SetVAlign(GLOBAL.ANCHOR_MIDDLE)
    t:SetPosition(left + region_w * 0.5, y, 0)
    return t
end

local function kill_field(self, key)
    local w = self[key]
    if w ~= nil then
        GLOBAL.pcall(function() w:Kill() end)
        self[key] = nil
    end
end

-- A hairline between stacked menu rows keeps adjacent buttons from reading as
-- one solid slab. It is added to each row (not the menu) so it follows focus
-- movement and re-layout automatically.
local function add_menu_rules(menu, spacing, width)
    if menu == nil or type(menu.items) ~= "table" then return end
    for i = 1, #menu.items - 1 do
        local item = menu.items[i]
        if item ~= nil then
            local rule = add_rect(item, 0, -spacing * 0.5, width, 1, C.line_soft)
            rule:SetClickable(false)
        end
    end
end

-- Settings/controls grids use touching 40 px rows. Draw the same thin rule at
-- the foot of every row so the list keeps a visible rhythm.
local function add_grid_rules(grid, width)
    if grid == nil or type(grid.children) ~= "table" then return end
    for _, item in pairs(grid.children) do
        if item ~= nil then
            local rule = add_rect(item, 0, -19, width, 1, C.line_soft)
            rule:SetClickable(false)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Multiplayer main screen
-- ---------------------------------------------------------------------------
AddClassPostConstruct("screens/redux/multiplayermainscreen", function(self)
    local fixed = self.fixed_root
    if fixed == nil then return end

    -- Winter's Feast snowfall is parented to banner_root, clear the reference
    -- first so it is not killed twice.
    self.banner_snowfall = nil
    kill_field(self, "banner_front")
    kill_field(self, "banner_root")
    kill_field(self, "sidebar")
    kill_field(self, "logo")
    kill_field(self, "kit_puppet")
    kill_field(self, "snowfall")

    -- The MOTD promo panel (big illustrated banner + tiles + page dots) is the
    -- last piece of stock artwork on this screen. Keep the widget alive (it may
    -- still be awaiting a MotdManager callback) but hide it and detach every
    -- screen reference. OnBecomeActive / OnControl / GetHelpText already guard
    -- against motd_panel == nil.
    local motd = self.motd_panel
    if motd ~= nil then
        GLOBAL.pcall(function()
            motd:Hide()
            motd:SetClickable(false)
        end)
        self.motd_panel = nil
        if self.menu ~= nil and self.menu.focus_flow ~= nil then
            self.menu.focus_flow[GLOBAL.MOVE_RIGHT] = nil
            self.menu.focus_flow_args[GLOBAL.MOVE_RIGHT] = nil
        end
    end

    -- Flat full-screen background. Move the art to the back first, then the
    -- background: final order is bg -> art -> stock widgets -> brand.
    local bg = add_rect(fixed, 0, 0, 3000, 3000, C.bg)
    self.mg_bg = bg

    local art = fixed:AddChild(Image(MG.MENU_ART_ATLAS, MG.MENU_ART_TEX))
    local art_w = GLOBAL.RESOLUTION_X and GLOBAL.RESOLUTION_X * 0.56 or 1075
    local art_h = art_w
    if GLOBAL.RESOLUTION_Y then
        art_h = math.min(art_h, GLOBAL.RESOLUTION_Y * 1.05)
    end
    art:SetSize(art_w, art_h)
    art:SetPosition((GLOBAL.RESOLUTION_X or 1920) * 0.22, 0, 0)
    art:SetClickable(false)
    art:MoveToBack()
    self.mg_menu_art = art
    bg:MoveToBack()

    -- Brand block in the left column, aligned with the main menu text.
    local brand = fixed:AddChild(Widget("mg_brand"))
    brand:SetPosition(0, 0, 0)
    self.mg_brand = brand

    local left = -558
    local bar_x = left - 24

    add_rect(brand, bar_x, 205, 4, 108, C.accent)
    add_label(brand, left, 232, 500, 54, "DON'T STARVE", C.text)
    add_label(brand, left, 178, 500, 54, "TOGETHER", C.accent)

    local line_w = 340
    add_rect(brand, bar_x + line_w * 0.5, 132, line_w, 1.5, C.line_soft)
    add_rect(brand, bar_x + 36, 132, 72, 3, C.accent)
    add_label(brand, left, 106, 400, 13, "MINIMAL UI  /  MONO GREEN", C.muted)

    -- Keep the main menu list legible without turning it into one solid tile.
    add_menu_rules(self.menu, 38, 235)

    print("[monogreen_ui] main menu styled")
end)

-- ---------------------------------------------------------------------------
-- Settings screen: keep the left navigation inside the dialog and give the
-- option rows visible separation.
-- ---------------------------------------------------------------------------
AddClassPostConstruct("screens/redux/optionsscreen", function(self)
    local menu = self.subscreener ~= nil and self.subscreener.menu or nil
    if menu ~= nil then
        -- Stock StandardMenu sits at x = -765 on a 1920 px screen, far outside
        -- the 830 px dialog. Pull it into the dialog's left gutter and shrink
        -- it so the row ends before the option grid starts.
        menu:SetPosition(-165, -130, 0)
        menu:SetScale(0.84)
        add_menu_rules(menu, 38, 230)
    end
    if self.tooltip ~= nil then
        self.tooltip:SetPosition(-190, -215, 0)
    end

    add_grid_rules(self.grid, 430)
    add_grid_rules(self.grid_graphics, 430)
    add_grid_rules(self.grid_advanced, 430)
    add_grid_rules(self.grid_controller, 430)
end)

print("[monogreen_ui] screens loaded")
