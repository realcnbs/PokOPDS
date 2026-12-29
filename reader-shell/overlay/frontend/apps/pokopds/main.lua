local DataStorage = require("datastorage")
local Device = require("device")
local LuaSettings = require("luasettings")
local UIManager = require("ui/uimanager")
local Shell = require("apps/pokopds/shell")
local AutoSuspend = dofile("plugins/autosuspend.koplugin/main.lua")
local NetworkListener = require("ui/network/networklistener")

local PokOPDS = {}

function PokOPDS:show()
    local settings = LuaSettings:open(DataStorage:getSettingsDir() .. "/pokopds.lua")
    local catalogs = settings:readSetting("catalogs", {})
    local bookmarks = settings:readSetting("bookmarks", {})

    if os.getenv("POKOPDS_DEMO") == "library" then
        catalogs = {
            {
                title = "Nightstand library",
                url = "https://books.example.invalid/opds",
                download_directory = "/mnt/ext1/Books/PokOPDS",
            },
            {
                title = "Public domain shelf",
                url = "https://classics.example.invalid/catalog",
                download_directory = "/mnt/ext1/Books/PokOPDS",
            },
        }
        bookmarks = {
            { title = "Arthur C. Clarke" },
            { title = "Modernist fiction" },
        }
    end

    local shell = Shell:new{
        catalogs = catalogs,
        bookmarks = bookmarks,
        settings = settings,
    }
    -- Screensaver and USB confirmation code share a few upstream service
    -- helpers with the full reader/file manager. Expose this shell as the
    -- active UI without loading either application.
    package.loaded["apps/reader/readerui"] = { instance = nil }
    package.loaded["apps/filemanager/filemanager"] = { instance = shell }

    shell:addService(NetworkListener:new{})
    -- Keep the upstream idle controller in the shell's widget tree so it sees
    -- Suspend/Resume broadcasts. It turns off the frontlight and enters real
    -- device suspend after 15 minutes without input (the upstream default).
    if not AutoSuspend.disabled then
        shell:addService(AutoSuspend:new{ ui = shell })
    end
    UIManager:show(shell, "full")
    if require("pokopds_update").recovered then
        shell:setStatus("Update failed to start. Restored the previous app.", true)
    end
    if settings:isTrue("auto_check_updates") then
        UIManager:scheduleIn(3, function() shell:checkAppUpdate(true) end)
    end

    local demo_screen = os.getenv("POKOPDS_DEMO_SCREEN")
    if demo_screen then
        UIManager:scheduleIn(0.1, function() shell:showDemo(demo_screen) end)
    end

    local self_test = os.getenv("POKOPDS_SELF_TEST")
    if self_test then
        UIManager:scheduleIn(0.1, function() shell:runSelfTest(self_test) end)
        return
    end

    local cancel_test = os.getenv("POKOPDS_CANCELLATION_TEST")
    if cancel_test then
        local slow_url = assert(os.getenv("POKOPDS_CANCELLATION_URL"))
        UIManager:scheduleIn(0.1, function()
            shell:runCancellationTest(cancel_test, slow_url)
        end)
        return
    end

    local screenshot = os.getenv("POKOPDS_SCREENSHOT")
    if screenshot then
        UIManager:scheduleIn(0.8, function()
            Device.screen:shot(screenshot)
            UIManager:scheduleIn(0.1, function()
                UIManager:quit(0)
            end)
        end)
    end
end

return PokOPDS
