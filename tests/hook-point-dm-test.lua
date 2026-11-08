-- Run inside Hammerspoon: hs -c 'dofile(".../tests/hook-point-dm-test.lua")'
-- Isolated hs mock: no real keyboard, clipboard, or network operations.
local SOURCE = "/Users/jonathanchamberlin/repos/macros/mac/hook-point-dm.lua"
local KEYS = {escape = 53, ["return"] = 36, padenter = 76, delete = 51}
local function equal(actual, expected, message)
    assert(actual == expected, (message or "mismatch") .. ": " .. tostring(actual))
end

local function fixture()
    local f = {value = "", sent = {}, deleted = 0, clock = 0, timers = {}, flags = {},
        url = "https://www.instagram.com/direct/t/123/", clipboard = "original", count = 0,
        focus = true, alerts = {}, role = "AXTextArea", pasteWorks = true, sendWorks = true,
        pid = 1, window = 2, clipboardWorks = true}
    local web = {attributeValue = function(_, name)
        return ({AXRole = "AXWebArea", AXURL = f.url})[name]
    end}
    local element = {attributeValue = function(_, name)
        return ({AXRole = f.role, AXValue = f.value, AXParent = web})[name]
    end}
    local function timer(delay, callback, recurring)
        local t = {at = f.clock + delay, callback = callback, delay = recurring and delay}
        function t:stop() self.stopped = true end
        table.insert(f.timers, t)
        return t
    end
    local mock = {
        application = {frontmostApplication = function() return {pid = function() return f.pid end} end},
        window = {frontmostWindow = function() return {id = function() return f.window end} end},
        axuielement = {systemWideElement = function() return {attributeValue = function()
            return f.focus and element or nil
        end} end},
        keycodes = {map = KEYS},
        alert = {show = function(text) table.insert(f.alerts, text) end},
        timer = {doAfter = function(d, cb) return timer(d, cb) end,
            doEvery = function(d, cb) return timer(d, cb, true) end},
        pasteboard = {
            readAllData = function() return {text = f.clipboard} end,
            writeAllData = function(data) f.clipboard = data.text; f.count = f.count + 1 end,
            setContents = function(text)
                if not f.clipboardWorks then return false end
                f.clipboard = text; f.count = f.count + 1; return true
            end,
            changeCount = function() return f.count end,
        },
        eventtap = {checkKeyboardModifiers = function() return f.flags end,
            event = {types = {keyDown = 10, leftMouseDown = 1, rightMouseDown = 3},
                properties = {eventSourceUserData = 42, keyboardEventAutorepeat = 8}}},
    }
    function mock.eventtap.event.newKeyEvent(mods, name, down)
        return {setProperty = function(self) return self end, post = function()
            -- A cmd-flagged V key-up doesn't release the Command key itself.
            if #mods > 0 then f.flags.cmd = true end
            if name == "cmd" then f.flags.cmd = down; return end
            if not down then return end
            if name == "delete" then f.value = f.value:sub(1, -2); f.deleted = f.deleted + 1 end
            if name == "v" then
                if mods[1] == "cmd" and f.pasteWorks then f.value = f.value .. f.clipboard
                elseif mods[1] ~= "cmd" then f.value = f.value .. "v" end
            end
            if name == "return" and f.sendWorks then
                table.insert(f.sent, f.value); f.value = ""
            end
        end}
    end
    function mock.eventtap.event.newKeyEventSequence(mods, name)
        local events = {}
        for _, modifier in ipairs(mods) do
            table.insert(events, mock.eventtap.event.newKeyEvent({}, modifier, true))
        end
        table.insert(events, mock.eventtap.event.newKeyEvent({}, name, true))
        table.insert(events, mock.eventtap.event.newKeyEvent({}, name, false))
        for index = #mods, 1, -1 do
            table.insert(events, mock.eventtap.event.newKeyEvent({}, mods[index], false))
        end
        return events
    end
    function mock.eventtap.new(_, callback)
        f.callback = callback
        return {start = function() end}
    end
    -- Global expansion must work even when an app exposes no AX text information.
    mock.axuielement = nil
    f.module = assert(loadfile(SOURCE, "t", setmetatable({hs = mock}, {__index = _G})))()
    function f:advance(seconds)
        local untilTime = self.clock + seconds
        while true do
            local nextTimer
            for _, t in ipairs(self.timers) do
                if not t.stopped and t.at <= untilTime and (not nextTimer or t.at < nextTimer.at) then
                    nextTimer = t
                end
            end
            if not nextTimer then break end
            self.clock = nextTimer.at
            if nextTimer.delay then nextTimer.at = self.clock + nextTimer.delay
            else nextTimer.stopped = true end
            nextTimer.callback()
        end
        self.clock = untilTime
    end
    function f:press(char, code, flags, tag, repeatKey)
        local event = {getCharacters = function() return char end,
            getKeyCode = function() return code or 0 end,
            getFlags = function() return flags or {} end,
            getType = function() return 10 end,
            getProperty = function(_, prop) return prop == 42 and (tag or 0) or (repeatKey or 0) end}
        local blocked = self.callback(event)
        if not blocked then
            if (code == KEYS["return"] or code == KEYS.padenter) and not (flags and flags.shift) then
                if self.sendWorks then table.insert(self.sent, self.value); self.value = "" end
            else self.value = self.value .. (char or "") end
        end
        return blocked
    end
    function f:type(text) for char in text:gmatch(".") do self:press(char) end end
    return f
end

local passed = 0
local function test(name, run)
    run()
    passed = passed + 1
    print("PASS " .. name)
end

test("five messages, final letter suppressed, name pause, clipboard restoration", function()
    local f = fixture(); f:type("hpa"); f:advance(4)
    equal(#f.sent, 2); equal(f.deleted, 2); equal(f.module.status(), "waitingForName")
    equal(f.sent[1], "Sweet, here it is https://lnk.opnin.app/3b509")
    equal(f.sent[2], "In there i go through 'inbound attraction'\nI install this for clients to get them a dating life with beautiful women...\nIt turns your profile into a chick magnet that pulls in high intent leads")
    equal(f.value, "Actually {name}, while im here...\nWhen it comes to dating whats been your main issue")
    equal(f.clipboard, "original")
    f:advance(20); equal(#f.sent, 2)
    f.value = f.value:gsub("{name}", "James")
    f:press(nil, KEYS["return"])
    equal(f:press(nil, KEYS["return"], {}, nil, 1), true)
    f:advance(4)
    equal(#f.sent, 5)
    equal(f.sent[3], "Actually James, while im here...\nWhen it comes to dating whats been your main issue")
    equal(f.sent[4], "texting and getting women to meetup?")
    equal(f.sent[5], "or is it getting enough matches with the women you want")
    equal(f.module.status(), "idle"); equal(f.clipboard, "original")
end)
test("uppercase trigger", function()
    local f = fixture(); f:type("HPA"); f:advance(4); equal(#f.sent, 2)
end)
test("macOS never receives the complete replacement shortcut", function()
    local f = fixture(); f:press("h"); f:press("p")
    equal(f:press("a"), true); equal(f.value, "hp")
    f:advance(4); equal(#f.sent, 2)
end)
test("global trigger works on any domain and input type", function()
    for _, url in ipairs({"https://example.com/direct/t/123/", "https://www.instagram.com/", "https://www.instagram.com.evil.test/direct/t/123/"}) do
        local f = fixture(); f.url = url; f:type("hpa"); f:advance(4); equal(#f.sent, 2)
    end
    local f = fixture(); f.role = "AXTextField"; f:type("hpa"); f:advance(4); equal(#f.sent, 2)
end)
test("only the trigger is deleted from an existing draft", function()
    local f = fixture(); f.value = "existing "; f:type("hpa"); f:advance(4)
    assert(f.sent[1]:match("^existing Sweet,")); equal(f.deleted, 2)
end)
test("Escape stops queued sends", function()
    local f = fixture(); f:type("hpa"); f:advance(0.5); f:press(nil, KEYS.escape); f:advance(4)
    equal(#f.sent, 0); equal(f.module.status(), "idle"); equal(f.clipboard, "original")
end)
test("app or window change stops queued sends", function()
    for _, change in ipairs({function(f) f.pid = 9 end, function(f) f.window = 9 end}) do
        local f = fixture(); f:type("hpa"); f:advance(0.5); change(f); f:advance(4)
        equal(#f.sent, 0); equal(f.module.status(), "idle")
    end
end)
test("Shift Enter and held Enter don't resume; keypad Enter does", function()
    local f = fixture(); f:type("hpa"); f:advance(4)
    f:press(nil, KEYS["return"], {shift = true}); f:advance(2); equal(#f.sent, 2)
    f.value = f.value:gsub("{name}", "John")
    equal(f:press(nil, KEYS["return"], {}, nil, 1), true); equal(#f.sent, 2)
    f:press(nil, KEYS.padenter); f:advance(4); equal(#f.sent, 5)
end)
test("clipboard failure cancels", function()
    local f = fixture(); f.clipboardWorks = false; f:type("hpa"); f:advance(4)
    equal(#f.sent, 0); equal(f.module.status(), "idle")
end)
test("new clipboard contents aren't overwritten", function()
    local f = fixture(); f:type("hpa"); f:advance(0.5)
    f.clipboard = "new copy"; f.count = f.count + 1; f:advance(0.3)
    equal(f.clipboard, "new copy")
end)
test("held modifier cancels automatic keys", function()
    local f = fixture(); f:type("hpa"); f.flags = {shift = true}; f:advance(4)
    equal(#f.sent, 0); equal(f.deleted, 0); equal(f.module.status(), "idle")
end)
test("synthetic events don't start the sequence", function()
    local f = fixture()
    for char in ("hpa"):gmatch(".") do f:press(char, nil, nil, 731905) end
    f:advance(4); equal(#f.sent, 0); equal(f.module.status(), "idle")
end)
print("hook point DM: " .. passed .. " tests passed (no real messages sent)")
return passed
