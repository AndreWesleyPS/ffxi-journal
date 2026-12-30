--[[
The icons over the NPCs, drawn against the depth of the world (XI on Anything only).

XI on Anything runs the addons after the game has drawn the frame, and the Direct3D device the addons get is a
stand-in with no depth: what ImGui draws is over walls and rocks. So the icons are drawn here with the device of
the game itself, as flat pictures facing the screen at the depth of the point over the NPC. The depth of the
world is still there (the game keeps it until its next frame), and what is nearer than the icon covers it:
a wall hides all of it, a pillar only the part behind it.

The game's picture of the world is not always the size of the screen: Render Scale and upscaling make the
world and its depth larger or smaller. A depth only works with a picture of its own size, so then the icons
are drawn on a clear picture of that size, against the depth, and that picture is stretched over the screen.
What it found is written in config/addons/journal/walls-log.txt.

The way to the device of the game, its depth and the saving of its states come from zonelines/overlay.lua.
On Ashita itself (32 bits) nothing here is used: worldmark.lua draws with ImGui as before.
]]

local ffi = require('ffi')

local M = { why = 'not used yet' }

M.active = jit ~= nil and jit.arch ~= 'x86'

local read = ashita.memory.read_uint32

-- Where the game puts its picture of the world, and the depth of it, in its graphics object.
local WORLD = '89B9940100008B15????????8B4C2434898A9C0100008B15????????8982A4010000'
local GFX_DEVICE, GFX_SCREEN, GFX_DEPTH = 0x0C, 0x90, 0x1A4

local CALL = {
    CreateTexture = { 0x50, 8 }, SetRenderTarget = { 0x7C, 3 }, GetRenderTarget = { 0x80, 2 },
    GetDepthStencilSurface = { 0x84, 2 }, SetTransform = { 0x94, 3 }, GetTransform = { 0x98, 3 },
    SetViewport = { 0xA0, 2 }, GetViewport = { 0xA4, 2 }, SetRenderState = { 0xC8, 3 },
    GetRenderState = { 0xCC, 3 }, GetTexture = { 0xF0, 3 }, SetTexture = { 0xF4, 3 },
    GetTextureStageState = { 0xF8, 4 }, SetTextureStageState = { 0xFC, 4 }, DrawPrimitiveUP = { 0x120, 5 },
    SetVertexShader = { 0x130, 2 }, GetVertexShader = { 0x134, 2 }, SetPixelShader = { 0x160, 2 },
    GetPixelShader = { 0x164, 2 }, Clear = { 0x90, 7 },
}
local RELEASE, LOCK, UNLOCK, SURFACE_DESC = { 0x08, 1 }, { 0x40, 5 }, { 0x44, 2 }, { 0x20, 2 }
local SURFACE_LEVEL = { 0x3C, 3 }

-- What the drawing changes, put back afterwards.
local STATES = { 7, 8, 9, 14, 15, 19, 20, 22, 23, 24, 25, 27, 28, 47, 52, 137, 152, 168, 171 }
local STAGES = {
    { 0, { 1, 2, 3, 4, 5, 6, 11, 13, 14, 16, 17, 18, 24 } },
    { 1, { 1, 4 } },
}

-- A corner of a picture: x, y, z, 1/w (already on the screen), the color, u, v.
local FVF = 0x144 -- XYZRHW | DIFFUSE | TEX1
local STRIDE = 28
local MAX_QUADS = 256

local place, device = nil, 0
local screen, depth = 0, 0
local scratch, buffer = nil, nil
local methods = {}
local copies = {} -- [stand-in texture] = texture of the game, or false
local saved = nil
local queued = {} -- { texture, quads = { ... } } in the order they come
local width, height = 0, 0 -- the screen
-- The clear picture of the size of the depth, when the world is larger than the screen.
local own = { texture = 0, surface = 0, w = 0, h = 0 }
local apart = false
local logged = nil

local function raw(object, method, ...)
    local at = read(read(object) + method[1])
    local call = methods[at]

    if call == nil then
        local params = {}

        for i = 1, method[2] do
            params[i] = 'uint32_t'
        end
        call = ffi.cast('uint32_t (__stdcall*)(' .. table.concat(params, ', ') .. ')', at)
        methods[at] = call
    end
    return call(object, ...)
end

local function dev(name, ...)
    return raw(device, CALL[name], ...)
end

local function ask(name, ...)
    local args = { ... }

    args[#args + 1] = scratch
    ashita.memory.write_uint32(scratch, 0)
    dev(name, unpack(args))
    return read(scratch)
end

local function measure(surface)
    if surface == 0 or raw(surface, SURFACE_DESC, scratch) ~= 0 then return 0, 0 end
    return read(scratch + 24), read(scratch + 28)
end

local function save()
    local s = { states = {}, stages = {} }

    s.target, s.depth = ask('GetRenderTarget'), ask('GetDepthStencilSurface')
    dev('GetViewport', scratch)
    s.viewport = ffi.string(ffi.cast('char*', scratch), 24)

    for _, state in ipairs(STATES) do
        s.states[state] = ask('GetRenderState', state)
    end
    for _, stage in ipairs(STAGES) do
        for _, kind in ipairs(stage[2]) do
            s.stages[#s.stages + 1] = { stage[1], kind, ask('GetTextureStageState', stage[1], kind) }
        end
    end
    s.textures = { ask('GetTexture', 0), ask('GetTexture', 1) }
    s.vertex, s.pixel = ask('GetVertexShader'), ask('GetPixelShader')
    return s
end

local function restore(s)
    dev('SetRenderTarget', s.target, s.depth)
    ffi.copy(ffi.cast('uint8_t*', scratch), s.viewport, 24)
    dev('SetViewport', scratch)

    for state, value in pairs(s.states) do
        dev('SetRenderState', state, value)
    end
    for _, one in ipairs(s.stages) do
        dev('SetTextureStageState', one[1], one[2], one[3])
    end
    for i, texture in ipairs(s.textures) do
        dev('SetTexture', i - 1, texture)
        if texture ~= 0 then raw(texture, RELEASE) end
    end
    dev('SetVertexShader', s.vertex)
    dev('SetPixelShader', s.pixel)

    if s.target ~= 0 then raw(s.target, RELEASE) end
    if s.depth ~= 0 then raw(s.depth, RELEASE) end
end

-- A copy for the game's device of a texture of the stand-in (A8R8G8B8 only), kept until the addon goes.
local function copy(texture)
    local cached = copies[texture]

    if cached ~= nil then return cached ~= false and cached or nil end

    copies[texture] = false

    local ok, desc = texture:GetLevelDesc(0)

    if ok ~= 0 or desc == nil or tonumber(desc.Format) ~= 21 then return nil end

    local w, h = tonumber(desc.Width), tonumber(desc.Height)

    ashita.memory.write_uint32(scratch, 0)
    if dev('CreateTexture', w, h, 1, 0, 21, 1, scratch) ~= 0 then return nil end

    local made = read(scratch)

    if made == 0 then return nil end

    local locked, from = texture:LockRect(0, nil, 0x10)

    if locked == 0 and raw(made, LOCK, 0, scratch, 0, 0) == 0 then
        local pitch, bits = read(scratch), read(scratch + 4)

        for y = 0, h - 1 do
            ffi.copy(ffi.cast('uint8_t*', bits + y * pitch), ffi.cast('uint8_t*', from.pBits) + y * from.Pitch, w * 4)
        end
        raw(made, UNLOCK, 0)
    end
    if locked == 0 then texture:UnlockRect(0) end

    copies[texture] = made
    return made
end

local function log(text)
    if text == logged then return end
    logged = text

    pcall(function()
        local folder = AshitaCore:GetInstallPath() .. '\\config\\addons\\journal\\'

        ashita.fs.create_directory(folder)

        local file = io.open(folder .. 'walls-log.txt', 'a')

        if file == nil then return end
        file:write(os.date('%Y-%m-%d %H:%M:%S  '), text, '\n')
        file:close()
    end)
end

local function drop_own()
    if own.surface ~= 0 then raw(own.surface, RELEASE) end
    if own.texture ~= 0 then raw(own.texture, RELEASE) end
    own.texture, own.surface, own.w, own.h = 0, 0, 0, 0
end

-- The clear picture of w x h (a render target, A8R8G8B8), made once per size.
local function make_own(w, h, levels)
    if own.surface ~= 0 and own.w == w and own.h == h then return true end

    drop_own()
    ashita.memory.write_uint32(scratch, 0)
    if dev('CreateTexture', w, h, levels, 1, 21, 0, scratch) ~= 0 then return false end

    own.texture = read(scratch)
    ashita.memory.write_uint32(scratch, 0)
    if own.texture == 0 or raw(own.texture, SURFACE_LEVEL, 0, scratch) ~= 0 then
        drop_own()
        return false
    end

    own.surface, own.w, own.h = read(scratch), w, h
    return own.surface ~= 0
end

-- Ready to draw this frame: the size of the game's picture of the world (width, height), or nil.
function M.Open()
    if not M.active or M.broken then return nil end

    place = place or ashita.memory.find('FFXiMain.dll', 0, WORLD, 0, 0) or 0

    local graphics = place ~= 0 and read(read(place + 8)) or 0

    if graphics == 0 then
        M.why = 'the graphics of the game were not found'
        return nil
    end

    device = read(graphics + GFX_DEVICE)
    screen, depth = read(graphics + GFX_SCREEN), read(graphics + GFX_DEPTH)

    if device == 0 or screen == 0 or depth == 0 then
        M.why = 'no world yet'
        return nil
    end

    scratch = scratch or ashita.memory.alloc(256)
    buffer = buffer or ashita.memory.alloc(MAX_QUADS * 6 * STRIDE)

    if scratch == nil or buffer == nil then
        M.why = 'no memory'
        return nil
    end

    local w, h = measure(screen)
    local dw, dh = measure(depth)

    apart = w ~= dw or h ~= dh

    if w == 0 or h == 0 or dw == 0 or dh == 0 then
        M.why = ('the world is %dx%d and the screen %dx%d'):format(dw, dh, w, h)
        log(M.why .. ': icons drawn over everything')
        return nil
    end

    -- XI on Anything draws a one-level picture smaller than the screen at the size of the screen (its menus),
    -- which would not fit the depth: two levels keep the size asked for.
    if apart and not make_own(dw, dh, (dw < w or dh < h) and 2 or 1) then
        M.why = ('no picture of %dx%d for the icons'):format(dw, dh)
        log(M.why .. ': icons drawn over everything')
        return nil
    end

    width, height, queued = w, h, {}
    M.why = ('against the depth of the world, %dx%d on a screen of %dx%d'):format(dw, dh, w, h)
    log(M.why)
    return dw, dh
end

-- One picture: the stand-in texture, its box on the game's picture (pixels), its depth (0 near, 1 far) and
-- 1/w, its color (0xAARRGGBB) and the part of it to draw { u1, v1, u2, v2 }. False when it cannot be.
function M.Quad(texture, x1, y1, x2, y2, z, rhw, color, uv)
    local made = copy(texture)

    if made == nil then return false end

    local last = queued[#queued]

    if last == nil or last.texture ~= made then
        last = { texture = made, quads = {} }
        queued[#queued + 1] = last
    end
    last.quads[#last.quads + 1] = { x1, y1, x2, y2, z, rhw, color, uv or { 0, 0, 1, 1 } }
    return true
end

local function corner(p, x, y, z, rhw, color, u, v)
    local f = ffi.cast('float*', p)

    f[0], f[1], f[2], f[3] = x - 0.5, y - 0.5, z, rhw
    ffi.cast('uint32_t*', p + 16)[0] = color
    f = ffi.cast('float*', p + 20)
    f[0], f[1] = u, v
end

local function draw(group)
    local at, count = 0, 0
    local base = ffi.cast('uint8_t*', buffer)

    dev('SetTexture', 0, group.texture)

    for _, q in ipairs(group.quads) do
        if count >= MAX_QUADS * 2 then
            dev('DrawPrimitiveUP', 4, count, buffer, STRIDE)
            at, count = 0, 0
        end

        local x1, y1, x2, y2, z, rhw, color, uv = q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8]
        local p = base + at

        corner(p, x1, y1, z, rhw, color, uv[1], uv[2])
        corner(p + STRIDE, x2, y1, z, rhw, color, uv[3], uv[2])
        corner(p + STRIDE * 2, x2, y2, z, rhw, color, uv[3], uv[4])
        corner(p + STRIDE * 3, x1, y1, z, rhw, color, uv[1], uv[2])
        corner(p + STRIDE * 4, x2, y2, z, rhw, color, uv[3], uv[4])
        corner(p + STRIDE * 5, x1, y2, z, rhw, color, uv[1], uv[4])
        at, count = at + STRIDE * 6, count + 2
    end
    if count > 0 then dev('DrawPrimitiveUP', 4, count, buffer, STRIDE) end
end

-- Lays the clear picture, with the icons on it, over the screen (no depth).
local function lay_over()
    local p = ffi.cast('uint8_t*', buffer)
    local white = 0xFFFFFFFF

    dev('SetRenderTarget', screen, 0)
    dev('SetRenderState', 7, 0) -- no depth test,
    dev('SetRenderState', 15, 0) -- every point,
    dev('SetRenderState', 27, 1) -- blended by its alpha
    dev('SetTexture', 0, own.texture)
    corner(p, 0, 0, 0, 1, white, 0, 0)
    corner(p + STRIDE, width, 0, 0, 1, white, 1, 0)
    corner(p + STRIDE * 2, width, height, 0, 1, white, 1, 1)
    corner(p + STRIDE * 3, 0, 0, 0, 1, white, 0, 0)
    corner(p + STRIDE * 4, width, height, 0, 1, white, 1, 1)
    corner(p + STRIDE * 5, 0, height, 0, 1, white, 0, 1)
    dev('DrawPrimitiveUP', 4, 2, buffer, STRIDE)
    dev('SetTexture', 0, 0)
end

-- Draws what was queued and gives the game its device back.
function M.Close()
    if #queued == 0 then return end

    local groups = queued

    queued = {}

    local got, state = pcall(save)

    if not got then return M.Fail(state) end
    saved = state

    local ok, why = pcall(function()
        dev('SetRenderTarget', apart and own.surface or screen, depth)
        if apart then dev('Clear', 0, 0, 1, 0, 0, 0) end -- the colors only, never the depth
        dev('SetRenderState', 7, 1) -- depth test on,
        dev('SetRenderState', 23, 4) -- nearer or as near passes,
        dev('SetRenderState', 14, 0) -- the depth is not written
        -- On the clear picture nothing is blended (its alpha has to stay as the icon's); what is empty
        -- in an icon is skipped.
        dev('SetRenderState', 15, apart and 1 or 0)
        dev('SetRenderState', 24, 0)
        dev('SetRenderState', 25, 5)
        dev('SetRenderState', 27, apart and 0 or 1) -- blended by the alpha of the picture
        dev('SetRenderState', 19, 5)
        dev('SetRenderState', 20, 6)
        dev('SetRenderState', 171, 1)
        dev('SetRenderState', 22, 1) -- both faces
        dev('SetRenderState', 28, 0) -- no fog
        dev('SetRenderState', 137, 0) -- no light
        dev('SetRenderState', 8, 3)
        dev('SetRenderState', 9, 2)
        dev('SetRenderState', 52, 0)
        dev('SetRenderState', 152, 0)
        dev('SetRenderState', 168, 15)
        dev('SetTextureStageState', 0, 1, 4) -- color: picture * vertex
        dev('SetTextureStageState', 0, 2, 2)
        dev('SetTextureStageState', 0, 3, 0)
        dev('SetTextureStageState', 0, 4, 4) -- alpha: picture * vertex
        dev('SetTextureStageState', 0, 5, 2)
        dev('SetTextureStageState', 0, 6, 0)
        dev('SetTextureStageState', 0, 11, 0)
        dev('SetTextureStageState', 0, 13, 3) -- clamped
        dev('SetTextureStageState', 0, 14, 3)
        dev('SetTextureStageState', 0, 16, 2) -- smooth
        dev('SetTextureStageState', 0, 17, 2)
        dev('SetTextureStageState', 0, 18, 0)
        dev('SetTextureStageState', 0, 24, 0)
        dev('SetTextureStageState', 1, 1, 1)
        dev('SetTextureStageState', 1, 4, 1)
        dev('SetVertexShader', FVF)
        dev('SetPixelShader', 0)

        for _, group in ipairs(groups) do
            draw(group)
        end
        if apart then lay_over() end
    end)

    local s = saved

    saved = nil

    local back, err = pcall(restore, s)

    if not ok then M.Fail(why) elseif not back then M.Fail(err) end
end

-- From now on, ImGui as before.
function M.Fail(why)
    M.broken = true
    M.why = 'off: ' .. tostring(why)
    log(M.why)
    queued = {}
end

function M.Dispose()
    if device ~= 0 then pcall(drop_own) end
    for _, made in pairs(copies) do
        if made then pcall(raw, made, RELEASE) end
    end
    copies = {}
    if scratch ~= nil then ashita.memory.dealloc(scratch) end
    if buffer ~= nil then ashita.memory.dealloc(buffer) end
    scratch, buffer = nil, nil
end

return M
