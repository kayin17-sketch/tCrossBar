-- Test harness for the FFXI macro bar changes.  Runs under LuaJIT with stubs
-- for the Ashita API (d3d8, ffi, gdifonts, updaters, settings, bindings).

-- Usage: luajit tests/test_ffxi.lua [repo_root]   (default: current directory)
local base = (arg and arg[1]) or '.'
if base:sub(-1) ~= '/' then base = base .. '/' end
package.path = base .. '?.lua;' .. package.path

--Ashita's T{} helper (constructor + append/contains).
local function wrapT(t)
    t = t or {}
    return setmetatable(t, { __index = {
        append = function(self, v) table.insert(self, v) end,
        contains = function(self, v) for _,x in ipairs(self) do if x == v then return true end end return false end,
    } })
end
T = function(t) return wrapT(t) end

function Error(text) print('[ERR] ' .. tostring(text)) end
function Message(text) print('[MSG] ' .. tostring(text)) end
function Log(...) end --Ashita log sink; diagnostics call it on mouse-down.

--Stubbed modules (package.loaded so require() picks them up deterministically).
package.loaded['d3d8'] = {
    D3DCOLOR_ARGB = function(a, r, g, b) return a * 16777216 + r * 65536 + g * 256 + b end,
    get_device = function() return nil end,
    gc_safe_release = function(o) return o end,
}

do
    local ffi = {}
    local spriteObj = { Begin = function() end, End = function() end, Draw = function() end }
    ffi.new = function(t, v)
        if t == 'D3DXVECTOR2' then return { x = (v and v[1]) or 0, y = (v and v[2]) or 0 } end
        if t == 'RECT' then return { left = v[1], top = v[2], right = v[3], bottom = v[4] } end
        if string.find(t, 'ID3DXSprite') then
            return setmetatable({}, { __index = function(_, k) if k == 0 then return spriteObj end end })
        end
        return {}
    end
    ffi.C = { D3DXCreateSprite = function(dev, arr) arr[0] = arr[0] or {}; return 0 end, S_OK = 0 }
    ffi.cast = function(t, p) return p end
    package.loaded['ffi'] = ffi
end

package.loaded['gdifonts.include'] = {
    create_object = function(data, autosize)
        return {
            settings = data,
            OffsetX = data.OffsetX or 0,
            OffsetY = data.OffsetY or 0,
            text = '',
            set_text = function(self, t) self.text = t end,
            get_texture = function(self) return nil, { left = 0, right = 10 } end,
        }
    end,
}

package.loaded['gdifonts.encoding'] = { UTF8_To_ShiftJIS = function(s) return s end }

for _, name in ipairs({ 'ability', 'command', 'empty', 'item', 'spell', 'trust', 'weaponskill' }) do
    package.loaded['updaters.' .. name] = {
        New = function(self)
            return {
                Initialize = function(s, ...) end,
                Tick = function(s) end,
                Destroy = function(s) end,
            }
        end,
    }
end

--Globals the addon expects.
gSettings = {
    SinglePosition = { 100, 200 },
    DoublePosition = { 500, 300 },
    ClickToActivate = true,
    ShowEmpty = true,
    ShowFrame = true,
    ShowCost = true,
    ShowRecast = true,
    ShowName = true,
    ShowHotkey = false,
    ShowFade = true,
    ShowCross = true,
    ShowTrigger = true,
    ShowReadyPulse = false,
    ReadyPulseHz = 1.0,
    ReadyPulseMinAlpha = 0.45,
    ShowSkillchainIcon = true,
    ShowSkillchainAnimation = true,
    ShowSinglePalette = false,
    ShowPalette = true,
    TriggerDuration = 0.25,
    --Active controller mapping (xbox defaults), as InitializeControls builds it.
    --v2.24 slot order: dpad left/down/right/up, then X/A/B/Y.
    Controls = {
        xbox = {
            Macro1 = 'Dpad_Left', Macro2 = 'Dpad_Down', Macro3 = 'Dpad_Right', Macro4 = 'Dpad_Up',
            Macro5 = 'X', Macro6 = 'A', Macro7 = 'B', Macro8 = 'Y',
            ComboLeft = 'L2', ComboRight = 'R2',
        },
    },
}

--The controller object the addon exposes; Layout.Name keys into gSettings.Controls.
gController = { Layout = { Name = 'xbox' } }

--Controller layout files read ashita.interface_version at load time.
ashita = {}

local saveCount = 0
settings = { save = function() saveCount = saveCount + 1 end }

gBindings = {
    GetFormattedBindings = function() return {} end,
    GetDisplayText = function() return 'Base' end,
}

gTextureCache = { GetTexture = function() return nil end }

gSingleDisplay = nil
gDoubleDisplay = nil

--Load the real addon modules.
local SingleDisplay = require('singledisplay')
local DoubleDisplay = require('doubledisplay')
gSingleDisplay = SingleDisplay
gDoubleDisplay = DoubleDisplay

local layout = assert(loadfile(base .. 'resources/layouts/ffxi.lua'))()

--Mimic PrepareLayout: DragHandle dimensions come from its texture entry.
layout.Single.DragHandle.Width = 26
layout.Single.DragHandle.Height = 26
layout.Double.DragHandle.Width = 26
layout.Double.DragHandle.Height = 26

local failures = 0
local function check(name, cond)
    if cond then
        print('ok   - ' .. name)
    else
        failures = failures + 1
        print('FAIL - ' .. name)
    end
end

--------------------------------------------------------------------------
-- 1. Layout geometry
--------------------------------------------------------------------------
check('Single has exactly 8 elements', #layout.Single.Elements == 8)

local rowOk, prev = true, nil
for i, e in ipairs(layout.Single.Elements) do
    if e.OffsetY ~= 0 then rowOk = false end
    if prev ~= nil and e.OffsetX ~= prev + 50 then rowOk = false end
    prev = e.OffsetX
end
check('Single elements form ONE horizontal row (50px spacing)', rowOk)
check('Single Panel.Width fits the row (7*50+44=394)', layout.Single.Panel.Width == 394)
check('Single Panel.Height is one frame tall (44)', layout.Single.Panel.Height == 44)

check('Double has 16 elements', #layout.Double.Elements == 16)
check('Double row 1 at OffsetY=0, row 2 at OffsetY=58',
    layout.Double.Elements[1].OffsetY == 0 and layout.Double.Elements[8].OffsetY == 0
    and layout.Double.Elements[9].OffsetY == 58 and layout.Double.Elements[16].OffsetY == 58)

local classic = assert(loadfile(base .. 'resources/layouts/classic.lua'))()
check('classic layout still loads (8 single / 16 double)',
    #classic.Single.Elements == 8 and #classic.Double.Elements == 16)

--------------------------------------------------------------------------
-- 2. SingleDisplay initialization
--------------------------------------------------------------------------
SingleDisplay:Initialize(layout.Single)
check('SingleDisplay is valid', SingleDisplay.Valid == true)
check('AllowDrag defaults to true (FFXI-style grab-and-move)', SingleDisplay.AllowDrag == true)
check('Not visible before first Render', SingleDisplay.Visible == false)

local groupsOk = true
for group = 1, 6 do
    for i = 1, 8 do
        local e = SingleDisplay.ElementGroups[group][i]
        if e.OffsetY ~= 0 then groupsOk = false end
        if e.PositionX ~= 100 + (i - 1) * 50 then groupsOk = false end
        if e.PositionY ~= 200 then groupsOk = false end
        if e.HitBox.MinX ~= e.PositionX + 2 or e.HitBox.MaxX ~= e.PositionX + 42 then groupsOk = false end
        if e.HitBox.MinY ~= e.PositionY + 2 or e.HitBox.MaxY ~= e.PositionY + 42 then groupsOk = false end
    end
end
check('All 6 groups: icons positioned in one row with correct hitboxes', groupsOk)

--------------------------------------------------------------------------
-- 3. HitTest
--------------------------------------------------------------------------
SingleDisplay:Render(1)
check('Visible after Render(1)', SingleDisplay.Visible == true)

local hit, idx = SingleDisplay:HitTest(122, 222)
check('HitTest icon 1', hit == true and idx == 1)
hit, idx = SingleDisplay:HitTest(100 + 100 + 22, 222)
check('HitTest icon 3', hit == true and idx == 3)
hit, idx = SingleDisplay:HitTest(100 + 350 + 22, 222)
check('HitTest icon 8 (last in row)', hit == true and idx == 8)
hit = SingleDisplay:HitTest(50, 50)
check('HitTest outside panel returns false', hit == false)
hit, idx = SingleDisplay:HitTest(145, 222)
check('HitTest in the gap between icons returns index 0', hit == true and idx == 0)

--------------------------------------------------------------------------
-- 4. DragTest (visibility gating + whole-panel grab)
--------------------------------------------------------------------------
check('DragTest inside panel', SingleDisplay:DragTest({ x = 300, y = 220 }) == true)
check('DragTest outside panel', SingleDisplay:DragTest({ x = 300, y = 400 }) == false)
check('DragTest on the drag handle icon', SingleDisplay:DragTest({ x = 100 + 368 + 13, y = 200 - 28 + 13 }) == true)

SingleDisplay:Render(0)
check('Not visible after Render(0)', SingleDisplay.Visible == false)
check('DragTest false while bar is hidden', SingleDisplay:DragTest({ x = 300, y = 220 }) == false)
SingleDisplay:Render(1)

--------------------------------------------------------------------------
-- 5. Drag moves the bar and saves settings
--------------------------------------------------------------------------
local before = saveCount
SingleDisplay:HandleMouse({ message = 513, x = 300, y = 220, blocked = false })
SingleDisplay:HandleMouse({ message = 512, x = 310, y = 240, blocked = false })
SingleDisplay:HandleMouse({ message = 514, x = 310, y = 240, blocked = false })
check('Drag moved position by the mouse delta (10, 20)',
    gSettings.SinglePosition[1] == 110 and gSettings.SinglePosition[2] == 220)
check('Drag saved settings once', saveCount == before + 1)
check('Elements follow the drag', SingleDisplay.ElementGroups[1][1].PositionX == 110
    and SingleDisplay.ElementGroups[1][1].PositionY == 220)

--------------------------------------------------------------------------
-- 6. Click (press+release without movement) activates the macro
--------------------------------------------------------------------------
gSettings.SinglePosition = { 100, 200 }
SingleDisplay:UpdatePosition()
SingleDisplay:Render(1)

local e3 = SingleDisplay.ElementGroups[1][3]
e3.Activation = 0
SingleDisplay:HandleMouse({ message = 513, x = 222, y = 222, blocked = false })
SingleDisplay:HandleMouse({ message = 514, x = 222, y = 222, blocked = false })
check('Click without drag activates the macro under the cursor', e3.Activation > 0)

--------------------------------------------------------------------------
-- 7. AllowDrag = false -> click activates on press (legacy behavior)
--------------------------------------------------------------------------
SingleDisplay.AllowDrag = false
e3.Activation = 0
SingleDisplay:HandleMouse({ message = 513, x = 222, y = 222, blocked = false })
check('AllowDrag=false: click activates on mouse-down', e3.Activation > 0)
SingleDisplay.AllowDrag = true

--------------------------------------------------------------------------
-- 8. DoubleDisplay: two rows, drag, and row-2 click routes to state 2
--------------------------------------------------------------------------
DoubleDisplay:Initialize(layout.Double)
check('DoubleDisplay is valid', DoubleDisplay.Valid == true)
check('Double AllowDrag defaults to true', DoubleDisplay.AllowDrag == true)

local rowsOk = true
for i = 1, 8 do
    local e = DoubleDisplay.Elements[i]
    if e.OffsetY ~= 0 or e.PositionY ~= 300 then rowsOk = false end
    if e.PositionX ~= 500 + (i - 1) * 50 then rowsOk = false end
end
for i = 9, 16 do
    local e = DoubleDisplay.Elements[i]
    if e.OffsetY ~= 58 or e.PositionY ~= 358 then rowsOk = false end
    if e.PositionX ~= 500 + (i - 9) * 50 then rowsOk = false end
end
check('Double: two rows of 8 at correct positions', rowsOk)

DoubleDisplay:Render(1)
check('Double visible after Render', DoubleDisplay.Visible == true)

DoubleDisplay:HandleMouse({ message = 513, x = 600, y = 320, blocked = false })
DoubleDisplay:HandleMouse({ message = 512, x = 600, y = 350, blocked = false })
DoubleDisplay:HandleMouse({ message = 514, x = 600, y = 350, blocked = false })
check('Double drag moved position vertically by the mouse delta',
    gSettings.DoublePosition[1] == 500 and gSettings.DoublePosition[2] == 330)

gSettings.DoublePosition = { 500, 300 }
DoubleDisplay:UpdatePosition()
DoubleDisplay:Render(1)

local e10 = SingleDisplay.ElementGroups[2][2]
e10.Activation = 0
--Row 2, icon 2 of the double display: x = 500+50+22 = 572, y = 300+58+22 = 380
DoubleDisplay:HandleMouse({ message = 513, x = 572, y = 380, blocked = false })
DoubleDisplay:HandleMouse({ message = 514, x = 572, y = 380, blocked = false })
check('Double click on row-2 icon routes to L2/R2 state 2 macro 2', e10.Activation > 0)

--------------------------------------------------------------------------
-- 9. Shortcut labels (controller button in the bottom-left corner)
--------------------------------------------------------------------------
check('Single layout defines a Shortcut text object', type(layout.Single.Shortcut) == 'table')
check('Double layout defines a Shortcut text object', type(layout.Double.Shortcut) == 'table')

local sc = layout.Single.Shortcut
check('Shortcut sits bottom-left inside the 44px button, left-aligned',
    sc.OffsetX >= 0 and sc.OffsetX <= 6 and sc.OffsetY >= 26 and sc.font_alignment == 0)
check('Shortcut stays inside the icon area (2..42)',
    sc.OffsetX >= layout.Single.Icon.OffsetX and
    (sc.OffsetY + sc.font_height) <= (layout.Single.Icon.OffsetY + layout.Single.Icon.Height) + 4)
check('Recast moved out of the bottom-left corner (top-right, right-aligned)',
    layout.Single.Recast.OffsetY <= 4 and layout.Single.Recast.font_alignment == 2
    and layout.Double.Recast.OffsetY <= 4 and layout.Double.Recast.font_alignment == 2)

check('SingleDisplay elements know their slot index',
    SingleDisplay.ElementGroups[1][1].SlotIndex == 1
    and SingleDisplay.ElementGroups[1][3].SlotIndex == 3
    and SingleDisplay.ElementGroups[1][8].SlotIndex == 8
    and SingleDisplay.ElementGroups[2][3].SlotIndex == 3)
check('DoubleDisplay elements know slot and row',
    DoubleDisplay.Elements[1].SlotIndex == 1 and DoubleDisplay.Elements[1].SlotGroup == 1
    and DoubleDisplay.Elements[8].SlotIndex == 8 and DoubleDisplay.Elements[8].SlotGroup == 1
    and DoubleDisplay.Elements[10].SlotIndex == 2 and DoubleDisplay.Elements[10].SlotGroup == 2
    and DoubleDisplay.Elements[16].SlotIndex == 8 and DoubleDisplay.Elements[16].SlotGroup == 2)

check('GetShortcutLabel pretty-prints dpad buttons',
    SingleDisplay.ElementGroups[1][1]:GetShortcutLabel() == '←'
    and SingleDisplay.ElementGroups[1][3]:GetShortcutLabel() == '→'
    and SingleDisplay.ElementGroups[1][4]:GetShortcutLabel() == '↑')
check('GetShortcutLabel passes face buttons through as-is',
    SingleDisplay.ElementGroups[1][5]:GetShortcutLabel() == 'X'
    and SingleDisplay.ElementGroups[1][7]:GetShortcutLabel() == 'B')

--Render path: a bound element gets its label written onto the Shortcut font object.
local noopSprite = { Begin = function() end, End = function() end, Draw = function() end }
local e3 = SingleDisplay.ElementGroups[1][3]
e3:UpdateBinding({ ActionType = 'Spell', Label = 'Fire', Image = 'fire.png' })
e3.FontObjects.Shortcut.text = ''
e3:RenderText(noopSprite)
check('RenderText writes the shortcut label onto the button', e3.FontObjects.Shortcut.text == '→')

--Remapped controller (DualSense): Macro5 = Triangle -> '△'.
gController.Layout.Name = 'dualsense'
gSettings.Controls.dualsense = {
    Macro1 = 'Dpad_Up', Macro2 = 'Dpad_Right', Macro3 = 'Dpad_Down', Macro4 = 'Dpad_Left',
    Macro5 = 'Triangle', Macro6 = 'Circle', Macro7 = 'Cross', Macro8 = 'Square',
}
check('Shortcut labels follow the active controller layout',
    SingleDisplay.ElementGroups[1][5]:GetShortcutLabel() == '△'
    and SingleDisplay.ElementGroups[1][8]:GetShortcutLabel() == '□')
gController.Layout.Name = 'xbox'

--Master toggle off -> label untouched.
gSettings.ShowShortcut = false
e3.FontObjects.Shortcut.text = 'KEEP'
e3:RenderText(noopSprite)
check('ShowShortcut=false hides the label', e3.FontObjects.Shortcut.text == 'KEEP')
gSettings.ShowShortcut = nil  -- configs saved before this setting: nil means ON

--Empty slots still show their button (ShowEmpty is on in the stub).
local e8 = SingleDisplay.ElementGroups[1][8]
e8.Binding = nil
e8.FontObjects.Shortcut.text = ''
e8:RenderText(noopSprite)
check('Empty slot still shows its shortcut label', e8.FontObjects.Shortcut.text == 'Y')

--No controller info -> no label, no crash.
e8.FontObjects.Shortcut.text = ''
local savedController = gController
gController = nil
e8:RenderText(noopSprite)
check('Missing controller mapping leaves the label empty', e8.FontObjects.Shortcut.text == '')
gController = savedController

--Layouts without a Shortcut entry (classic) create no Shortcut font object.
check('classic layout has no Shortcut object (unaffected)', classic.Single.Shortcut == nil)

--------------------------------------------------------------------------
-- 10. Controller slot order mirrors the physical controller
--------------------------------------------------------------------------
local xboxDefaults = assert(loadfile(base .. 'resources/controllers/xbox.lua'))().Defaults
check('Xbox defaults: dpad left/down/right/up then X/A/B/Y',
    xboxDefaults.Macro1 == 'Dpad_Left' and xboxDefaults.Macro2 == 'Dpad_Down'
    and xboxDefaults.Macro3 == 'Dpad_Right' and xboxDefaults.Macro4 == 'Dpad_Up'
    and xboxDefaults.Macro5 == 'X' and xboxDefaults.Macro6 == 'A'
    and xboxDefaults.Macro7 == 'B' and xboxDefaults.Macro8 == 'Y')

local dsDefaults = assert(loadfile(base .. 'resources/controllers/dualsense.lua'))().Defaults
check('DualSense defaults: Square/Cross/Circle/Triangle (left/bottom/right/top)',
    dsDefaults.Macro1 == 'Dpad_Left' and dsDefaults.Macro5 == 'Square'
    and dsDefaults.Macro6 == 'Cross' and dsDefaults.Macro7 == 'Circle'
    and dsDefaults.Macro8 == 'Triangle')

local spDefaults = assert(loadfile(base .. 'resources/controllers/switchpro.lua'))().Defaults
check('SwitchPro defaults: X/B/A/Y (left/bottom/right/top)',
    spDefaults.Macro5 == 'X' and spDefaults.Macro6 == 'B'
    and spDefaults.Macro7 == 'A' and spDefaults.Macro8 == 'Y')

--------------------------------------------------------------------------
print('')
if failures == 0 then
    print('ALL TESTS PASSED')
else
    print(failures .. ' FAILURE(S)')
end
os.exit(failures == 0 and 0 or 1)