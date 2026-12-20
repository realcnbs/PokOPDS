-- Execute the packaged model dispatch without opening a physical framebuffer.
require("setupkoenv")
local model
package.loaded["ffi/inkview"] = { GetDeviceModel = function() return model end }
local profiles = {
    pocketbook = {
        "617", "618", "619", "627", "628", "629", "632", "633", "634", "634K3",
        "700", "700K3", "710", "740", "740-2", "740-3", "741", "743C", "743K3",
        "743G", "743g", "970", "1040",
    },
    pocketbookhf = { "635", "635K3", "1030", "5084" },
}
for target, ids in pairs(profiles) do
    local driver = arg[1] .. "/" .. target .. "/frontend/device/pocketbook/device.lua"
    for _, id in ipairs(ids) do
        model = "PB" .. id
        local device = dofile(driver)
        assert(device.ota_model == target and device:isPocketBook(), model)
        if id == "617" then assert(device:hasDPad() and not device:isTouchDevice()) end
        if id == "700" then assert(device.model == model and device.display_dpi == 300) end
        if id == "5084" then assert(device.model == model) end
    end
    model = "PB-unknown"
    local ok, err = pcall(dofile, driver)
    assert(not ok and err:find("unrecognized PocketBook model", 1, true))
end
print("device-profile-tests: ok")
