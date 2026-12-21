--[[
    FFXI macro bar layout (default for this fork).

    Single: all 8 macro icons are arranged in a single horizontal row,
            just like the FINAL FANTASY XI macro bar.  Hold L2 to show the
            L2 row, hold R2 to show the R2 row -- never both at once
            (requires LTRT Mode = 'Single' and 'Always Show Double' off).

    Double: two rows of 8 (L2 row on top, R2 row underneath), used when
            'Always Show Double' is enabled.

    Element order follows the default controller layout (physical
    arrangement, left to right on the bar):
        1. Dpad Left    5. X
        2. Dpad Down    6. A
        3. Dpad Right   7. B
        4. Dpad Up      8. Y
    Must remain 8 objects per row.

    Each button also carries a Shortcut label in its bottom-left corner:
    the physical controller button that fires the slot (↑ ↓ ← →, Y, B,
    A, X...).  Recast timers moved to the top-right corner so the two
    labels never overlap.
]]--

local SPACING = 50;   -- Horizontal distance between icons (44px frame + 6px gap).
local FRAME   = 44;   -- Frame texture size.

return {
    Single = {
        --Amount is not fixed, you can adjust as desired.
        SkillchainFrames = T{
            'misc/crawl1.png',
            'misc/crawl2.png',
            'misc/crawl3.png',
            'misc/crawl4.png',
            'misc/crawl5.png',
            'misc/crawl6.png',
            'misc/crawl7.png'
        },

        --Time, in seconds, between frame changes for skillchain animation.
        SkillchainFrameLength = 0.08,

        --[[
            Textures to be preloaded and sized.
            Can be a string, or a table with Path, Width, and Height entries.
            If using a string, will be sized to match the Width and Height specified for Icon.
        ]]--
        Textures = T{
            Cross         = 'misc/cross.png',
            Frame         = { Path='misc/frame.png', Width=44, Height=44 },
            Trigger       = 'misc/trigger.png',
            Liquefaction  = 'skillchains/Liquefaction.png',
            Scission      = 'skillchains/Scission.png',
            Reverberation = 'skillchains/Reverberation.png',
            Detonation    = 'skillchains/Detonation.png',
            Induration    = 'skillchains/Induration.png',
            Impaction     = 'skillchains/Impaction.png',
            Transfixion   = 'skillchains/Transfixion.png',
            Compression   = 'skillchains/Compression.png',
            Fusion        = 'skillchains/Fusion.png',
            Gravitation   = 'skillchains/Gravitation.png',
            Distortion    = 'skillchains/Distortion.png',
            Fragmentation = 'skillchains/Fragmentation.png',
            Light         = 'skillchains/Light.png',
            Darkness      = 'skillchains/Darkness.png',
            DragHandle    = { Path='misc/drag.png', Width=26, Height=26 },
        },

        --Transparency to be used when bound macro's action is not known.  [0-255]
        FadeOpacity = 128,

        --Opacity of the overlay shown when a macro is activated.  [0-255]
        TriggerOpacity = 128,

        --Icon to be displayed when draggability is enabled.
        --Sits above the top-right corner of the bar; the whole bar is
        --draggable anyway, this is just a visual affordance.
        DragHandle = {
            OffsetX = 368,
            OffsetY = -28,
            Texture = 'DragHandle',
        },

        --The border of each macro element.  Offsets are relative to the macro element's placement.
        Frame = {
            OffsetX = 0,
            OffsetY = 0,
            Width = 44,
            Height = 44,
        },

        --The inner icon for each macro element.  Offsets are relative to the macro element's placement.
        Icon = {
            OffsetX = 2,
            OffsetY = 2,
            Width = 40,
            Height = 40,
        },

        --The text object to display macro or hotkey activation.
        Hotkey = {
            box_height = 0,
            box_width = 0,
            font_alignment = 0,
            font_color = 0xFFFFFFFF,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 12,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 1,
            OffsetX = 2,
            OffsetY = 2,
        },

        --The controller button that fires this slot's macro (↑ ↓ ← →,
        --Y, B, A, X...).  Drawn in the bottom-left corner of the button,
        --on top of the icon.  Only the FFXI layout defines this object;
        --layouts without a Shortcut entry simply don't show it.
        Shortcut = {
            box_height = 0,
            box_width = 0,
            font_alignment = 0,
            font_color = 0xFFFFFFFF,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 10,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 1,
            OffsetX = 3,
            OffsetY = 30,
        },
        Cost = {
            box_height = 0,
            box_width = 0,
            font_alignment = 2,
            font_color = 0xFF389609,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 9,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 42,
            OffsetY = 31,
        },
        Recast = {
            box_height = 0,
            box_width = 0,
            font_alignment = 2,
            font_color = 0xFFBFCC04,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 9,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 42,
            OffsetY = 2,
        },
        Name = {
            box_height = 0,
            box_width = 0,
            font_alignment = 1,
            font_color = 0xFFFFFFFF,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 9,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 22,
            OffsetY = 44,
        },

        --Text object to display palette name.  Centered above the bar.
        Palette = {
            box_height = 0,
            box_width = 0,
            font_alignment = 1,
            font_color = 0xFFFF0000,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 15,
            gradient_color = 0xFFFC0384,
            gradient_style = 3,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 197,
            OffsetY = -20,
        },

        --No controller guide overlays in this layout: the bar is a plain
        --single row of macro slots, exactly like the FFXI macro bar.
        FixedObjects = T{},

        --Size of entire panel.  Used for prescreening element clicks and automatic positioning.  Not enforced for rendering.
        Panel = {
            Width = (7 * SPACING) + FRAME,
            Height = FRAME,
        },

        --[[
            Table of element positions.  SingleDisplay has 8 elements.
            All elements share OffsetY = 0: one single horizontal row.
        ]]--
        Elements = T{
            { OffsetX = 0 * SPACING, OffsetY = 0 },
            { OffsetX = 1 * SPACING, OffsetY = 0 },
            { OffsetX = 2 * SPACING, OffsetY = 0 },
            { OffsetX = 3 * SPACING, OffsetY = 0 },
            { OffsetX = 4 * SPACING, OffsetY = 0 },
            { OffsetX = 5 * SPACING, OffsetY = 0 },
            { OffsetX = 6 * SPACING, OffsetY = 0 },
            { OffsetX = 7 * SPACING, OffsetY = 0 },
        },
    },

    Double = {
        --Amount is not fixed, you can adjust as desired.
        SkillchainFrames = T{
            'misc/crawl1.png',
            'misc/crawl2.png',
            'misc/crawl3.png',
            'misc/crawl4.png',
            'misc/crawl5.png',
            'misc/crawl6.png',
            'misc/crawl7.png'
        },

        --Time, in seconds, between frame changes for skillchain animation.
        SkillchainFrameLength = 0.08,

        Textures = T{
            Cross         = 'misc/cross.png',
            Frame         = { Path='misc/frame.png', Width=44, Height=44 },
            Trigger       = 'misc/trigger.png',
            Liquefaction  = 'skillchains/Liquefaction.png',
            Scission      = 'skillchains/Scission.png',
            Reverberation = 'skillchains/Reverberation.png',
            Detonation    = 'skillchains/Detonation.png',
            Induration    = 'skillchains/Induration.png',
            Impaction     = 'skillchains/Impaction.png',
            Transfixion   = 'skillchains/Transfixion.png',
            Compression   = 'skillchains/Compression.png',
            Fusion        = 'skillchains/Fusion.png',
            Gravitation   = 'skillchains/Gravitation.png',
            Distortion    = 'skillchains/Distortion.png',
            Fragmentation = 'skillchains/Fragmentation.png',
            Light         = 'skillchains/Light.png',
            Darkness      = 'skillchains/Darkness.png',
            DragHandle    = { Path='misc/drag.png', Width=26, Height=26 },
        },

        FadeOpacity = 128,
        TriggerOpacity = 128,

        --Sits above the top-right corner of the upper row.
        DragHandle = {
            OffsetX = 368,
            OffsetY = -28,
            Texture = 'DragHandle',
        },

        Frame = {
            OffsetX = 0,
            OffsetY = 0,
            Width = 44,
            Height = 44,
        },

        Icon = {
            OffsetX = 2,
            OffsetY = 2,
            Width = 40,
            Height = 40,
        },

        Hotkey = {
            box_height = 0,
            box_width = 0,
            font_alignment = 0,
            font_color = 0xFFFFFFFF,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 12,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 1,
            OffsetX = 2,
            OffsetY = 2,
        },

        --See the Shortcut object in the Single layout above: same label,
        --same bottom-left corner, for both rows of the double display.
        Shortcut = {
            box_height = 0,
            box_width = 0,
            font_alignment = 0,
            font_color = 0xFFFFFFFF,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 10,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 1,
            OffsetX = 3,
            OffsetY = 30,
        },
        Cost = {
            box_height = 0,
            box_width = 0,
            font_alignment = 2,
            font_color = 0xFF389609,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 9,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 42,
            OffsetY = 31,
        },
        Recast = {
            box_height = 0,
            box_width = 0,
            font_alignment = 2,
            font_color = 0xFFBFCC04,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 9,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 42,
            OffsetY = 2,
        },
        Name = {
            box_height = 0,
            box_width = 0,
            font_alignment = 1,
            font_color = 0xFFFFFFFF,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 9,
            gradient_color = 0x00000000,
            gradient_style = 0,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 22,
            OffsetY = 44,
        },

        --Text object to display palette name.  Centered above the upper row.
        Palette = {
            box_height = 0,
            box_width = 0,
            font_alignment = 1,
            font_color = 0xFFFF0000,
            font_family = 'Arial',
            font_flags = 0,
            font_height = 15,
            gradient_color = 0xFFFC0384,
            gradient_style = 3,
            outline_color = 0xFF000000,
            outline_width = 2,
            OffsetX = 197,
            OffsetY = -20,
        },

        FixedObjects = T{},

        --Size of entire panel.
        Panel = {
            Width = (7 * SPACING) + FRAME,
            Height = 58 + FRAME,
        },

        --[[
            Table of element positions.  DoubleDisplay has 16 elements.
            Elements 1-8:  L2 row (top).
            Elements 9-16: R2 row (directly underneath).
            Vertical spacing is 58 so macro names under the top row do not
            collide with the bottom row's frames.
        ]]--
        Elements = T{
            { OffsetX = 0 * SPACING, OffsetY = 0 },
            { OffsetX = 1 * SPACING, OffsetY = 0 },
            { OffsetX = 2 * SPACING, OffsetY = 0 },
            { OffsetX = 3 * SPACING, OffsetY = 0 },
            { OffsetX = 4 * SPACING, OffsetY = 0 },
            { OffsetX = 5 * SPACING, OffsetY = 0 },
            { OffsetX = 6 * SPACING, OffsetY = 0 },
            { OffsetX = 7 * SPACING, OffsetY = 0 },
            { OffsetX = 0 * SPACING, OffsetY = 58 },
            { OffsetX = 1 * SPACING, OffsetY = 58 },
            { OffsetX = 2 * SPACING, OffsetY = 58 },
            { OffsetX = 3 * SPACING, OffsetY = 58 },
            { OffsetX = 4 * SPACING, OffsetY = 58 },
            { OffsetX = 5 * SPACING, OffsetY = 58 },
            { OffsetX = 6 * SPACING, OffsetY = 58 },
            { OffsetX = 7 * SPACING, OffsetY = 58 },
        },
    },
};