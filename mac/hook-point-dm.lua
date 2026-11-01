-- hook point DM: global hpa/HPA sequence, with a manual pause for the name.
local M = {}
local TRIGGER = "hpa"
local EVENT_TAG = 731905
local PASTE_DELAY = 0.35
local SEND_DELAY = 0.75
local POLL_INTERVAL = 0.2
local TAG_PROPERTY = hs.eventtap.event.properties.eventSourceUserData
local TYPES = hs.eventtap.event.types
local KEYS = hs.keycodes.map
local messages = {
    "Sweet, here it is https://lnk.opnin.app/3b509",
    "In there I go through the process I engineered that build me an abundant dating life, and if you can copy that and integrate it, honestly it can change your entire life...I went from getting nowhere spending hours daily spam approaching chicks to now having an 'inbound attraction system' that pulls me in high intent leads basically lol. im actually helping guys install this currently... if you've any questions on it, hit me up, Im here to help",
    "Actually {name}, while im here... When it comes to dating specifically whats been your main issue",
    "like texting and getting women to meetup?",
    "or is it more getting enough matches with the types of women you actually want",
}
local buffer = ""
local session = nil

local function context()
    local app = hs.application.frontmostApplication()
    local window = hs.window.frontmostWindow()
    if not app then return nil end
    return {pid = app:pid(), window = window and window:id()}
end

function M.cancel(reason)
    local active = session
    session, buffer = nil, ""
    if not active then return end
    if active.timer then active.timer:stop() end
    if active.guard then active.guard:stop() end
    if reason then hs.alert.show("hook point DM: " .. reason) end
end

local function validContext()
    if not session then return false end
    local now = context()
    if now and now.pid == session.pid and now.window == session.window then return true end
    M.cancel("cancelled — app or window changed")
    return false
end

local function after(delay, callback)
    local active = session
    active.timer = hs.timer.doAfter(delay, function()
        if session == active and validContext() then callback() end
    end)
end

local function key(modifiers, name)
    -- The sequence helper builds V without Cmd flags on Hammerspoon 1.1.1.
    for _, down in ipairs({true, false}) do
        hs.eventtap.event.newKeyEvent(modifiers, name, down)
            :setProperty(TAG_PROPERTY, EVENT_TAG):post()
    end
    -- A cmd-flagged V-up alone leaves the last observed Command flag set.
    for _, modifier in ipairs(modifiers) do
        hs.eventtap.event.newKeyEvent({}, modifier, false)
            :setProperty(TAG_PROPERTY, EVENT_TAG):post()
    end
end

local function paste(text)
    local previous = hs.pasteboard.readAllData()
    if not hs.pasteboard.setContents(text) then
        M.cancel("cancelled — couldn't write clipboard")
        return false
    end
    local count = hs.pasteboard.changeCount()
    key({"cmd"}, "v")
    -- Restore only if the user hasn't copied something else in the meantime.
    M.clipboardTimer = hs.timer.doAfter(PASTE_DELAY, function()
        if hs.pasteboard.changeCount() == count then
            hs.pasteboard.writeAllData(previous)
        end
        M.clipboardTimer = nil
    end)
    return true
end

local function noModifiers()
    local flags = hs.eventtap.checkKeyboardModifiers()
    return not (flags.cmd or flags.ctrl or flags.alt or flags.shift or flags.fn)
end

local insertMessage
local function sendMessage(index)
    if not noModifiers() then
        M.cancel("cancelled — modifier held")
        return
    end
    key({}, "return")
    after(SEND_DELAY, function()
        if index == #messages then
            M.cancel()
        else
            insertMessage(index + 1)
        end
    end)
end

insertMessage = function(index)
    if not noModifiers() then
        M.cancel("cancelled — modifier held")
        return
    end
    if not paste(messages[index]) then return end
    after(PASTE_DELAY, function()
        if index == 3 then
            session.phase = "waitingForName"
            hs.alert.show("hook point DM: replace {name}, then press Enter. Esc cancels.")
        else
            sendMessage(index)
        end
    end)
end

local function start(origin)
    session = origin
    session.phase = "sending"
    session.guard = hs.timer.doEvery(POLL_INTERVAL, validContext)
    -- Swallow the final letter before macOS Text Replacement can expand hpa.
    after(POLL_INTERVAL, function()
        if not noModifiers() then
            M.cancel("cancelled — release modifier keys after typing hpa")
            return
        end
        for _ = 1, #TRIGGER - 1 do key({}, "delete") end
        after(POLL_INTERVAL, function() insertMessage(1) end)
    end)
end

local function handleActive(event)
    if not validContext() then return false end
    local code, flags = event:getKeyCode(), event:getFlags()
    if code == KEYS.escape then M.cancel("cancelled"); return true end
    if session.phase ~= "waitingForName" then
        -- Keep stray typing from entering a draft between automatic messages.
        return true
    end
    if code ~= KEYS["return"] and code ~= KEYS.padenter then return false end
    if flags.shift or flags.cmd or flags.ctrl or flags.alt then return false end
    if event:getProperty(hs.eventtap.event.properties.keyboardEventAutorepeat) == 1 then return true end
    session.phase = "sending"
    -- The user's Enter sends the edited message; wait before the follow-ups.
    after(SEND_DELAY, function() insertMessage(4) end)
    return false
end

M.watcher = hs.eventtap.new({TYPES.keyDown, TYPES.leftMouseDown, TYPES.rightMouseDown}, function(event)
    if event:getProperty(TAG_PROPERTY) == EVENT_TAG then return false end
    if event:getType() ~= TYPES.keyDown then buffer = ""; return false end
    if session then return handleActive(event) end
    local flags = event:getFlags()
    local char = event:getCharacters()
    if flags.cmd or flags.alt or flags.ctrl or not char or not char:match("^[hHpPaA]$") then
        buffer = ""
        return false
    end
    buffer = (buffer .. char:lower()):sub(-#TRIGGER)
    if buffer ~= TRIGGER then return false end
    buffer = ""
    local origin = context()
    if origin then
        start(origin)
        return true
    end
    return false
end)
M.watcher:start()

function M.status()
    return session and session.phase or "idle"
end

return M
