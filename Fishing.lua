script_name("Fishing")
script_author("Ademods")
local_version = "1.0"

local imgui = require("mimgui")
local encoding = require("encoding")
encoding.default = "CP1251"
local u8 = encoding.UTF8
require("lib.moonloader")

local showWindow = imgui.new.bool(false)
local isRunning = imgui.new.bool(false)
local speed = imgui.new.int(1)

local keys = {
    {name = "ALT", value = 1024, type = 4},
    {name = "Y", value = 64, type = 36},
    {name = "H", value = 192, type = 36},
    {name = "F", value = 16, type = 4}
}

-- Warna border nyala bergelombang merah seperti api
local function getFlameColor()
    local t = os.clock() * 4
    local flicker = (math.sin(t * 2) + 1) / 2
    local r = 0.7 + flicker * 0.3
    local g = 0.1 + flicker * 0.2
    local b = 0.0
    return imgui.ImVec4(r, g, b, 0.95)
end

-- Tema futuristik merah api + transparan
imgui.OnInitialize(function()
    local style = imgui.GetStyle()
    local colors = style.Colors

    style.WindowRounding = 12
    style.FrameRounding = 12
    style.GrabRounding = 10
    style.ScrollbarRounding = 8
    style.WindowBorderSize = 2
    style.FrameBorderSize = 1

    colors[imgui.Col.Text]               = imgui.ImVec4(1.0, 0.9, 0.9, 1.0)
    colors[imgui.Col.WindowBg]           = imgui.ImVec4(0.05, 0.01, 0.01, 0.85)
    colors[imgui.Col.Border]             = imgui.ImVec4(1.0, 0.2, 0.0, 0.8)
    colors[imgui.Col.FrameBg]            = imgui.ImVec4(0.2, 0.05, 0.05, 0.6)
    colors[imgui.Col.FrameBgHovered]     = imgui.ImVec4(0.4, 0.1, 0.1, 0.9)
    colors[imgui.Col.FrameBgActive]      = imgui.ImVec4(0.8, 0.2, 0.1, 1.0)
    colors[imgui.Col.Button]             = imgui.ImVec4(0.6, 0.1, 0.1, 0.8)
    colors[imgui.Col.ButtonHovered]      = imgui.ImVec4(0.9, 0.2, 0.2, 0.9)
    colors[imgui.Col.ButtonActive]       = imgui.ImVec4(1.0, 0.3, 0.1, 1.0)
    colors[imgui.Col.SliderGrab]         = imgui.ImVec4(1.0, 0.2, 0.1, 0.9)
    colors[imgui.Col.SliderGrabActive]   = imgui.ImVec4(1.0, 0.4, 0.2, 1.0)
end)

local function drawButton()
    local buttonWidth = 160
    local buttonHeight = 50
    local windowWidth = imgui.GetWindowWidth()
    imgui.SetCursorPosX((windowWidth - buttonWidth) / 2)

    if isRunning[0] then
        imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(1.0, 0.2, 0.2, 1.0))
        imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(1.0, 0.4, 0.3, 1.0))
        imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(1.0, 0.5, 0.4, 1.0))
        if imgui.Button("STOP", imgui.ImVec2(buttonWidth, buttonHeight)) then
            isRunning[0] = false
        end
        imgui.PopStyleColor(3)
    else
        imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(0.8, 0.1, 0.1, 0.9))
        imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(1.0, 0.3, 0.2, 1.0))
        imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(1.0, 0.4, 0.3, 1.0))
        if imgui.Button("START", imgui.ImVec2(buttonWidth, buttonHeight)) then
            isRunning[0] = true
        end
        imgui.PopStyleColor(3)
    end
end

-- Fungsi untuk menyalin teks ke clipboard
local function copyToClipboard(text)
    setClipboardText(text)
    sampAddChatMessage("{FF4500}[Fishing]{FFFFFF} Link telah disalin ke clipboard!", -1)
end

imgui.OnFrame(function()
    return showWindow[0]
end, function()
    local style = imgui.GetStyle()
    style.Colors[imgui.Col.Border] = getFlameColor()

    imgui.SetNextWindowPos(imgui.ImVec2(600, 400), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
    
    imgui.Begin(u8("##FishingUI"), showWindow,
        imgui.WindowFlags.NoResize +
        imgui.WindowFlags.NoTitleBar +
        imgui.WindowFlags.NoScrollbar +
        imgui.WindowFlags.NoCollapse +
        imgui.WindowFlags.AlwaysAutoResize)

    -- Judul di tengah
    imgui.SetCursorPosX((imgui.GetWindowWidth() - imgui.CalcTextSize("Auto Fishing").x) / 2)
    imgui.TextColored(imgui.ImVec4(1.0, 0.3, 0.3, 1.0), "Auto Fishing")

    -- Garis pemisah dan deskripsi di bawah garis
    imgui.Separator()
    imgui.SetCursorPosX((imgui.GetWindowWidth() - imgui.CalcTextSize("Status : Online | Private").x) / 2)
    imgui.TextColored(imgui.ImVec4(1.0, 0.6, 0.6, 0.8), "Status : Online | Private")

    imgui.NewLine()
    imgui.Text(u8("Speed Fishing:"))
    local sliderWidth = imgui.GetWindowWidth() - 20
    imgui.SetCursorPosX((imgui.GetWindowWidth() - sliderWidth) / 2)
    imgui.SliderInt("##Speed", speed, 1, 100000, u8("%dx"))

    imgui.NewLine()
    drawButton()

    imgui.NewLine()
    -- (hapus garis di sini, biar button link langsung di atas copyright)
    
    -- Tombol link TT & WA mepet garis atas copyright
    local windowWidth = imgui.GetWindowWidth()
    local buttonWidth = 120
    local buttonHeight = 35
    local spacing = 20
    local totalWidth = (buttonWidth * 2) + spacing
    imgui.SetCursorPosX((windowWidth - totalWidth) / 2)
    if imgui.Button("TT", imgui.ImVec2(buttonWidth, buttonHeight)) then
        copyToClipboard("https://www.tiktok.com/@ademodsx")
    end
    imgui.SameLine()
    if imgui.Button("WA", imgui.ImVec2(buttonWidth, buttonHeight)) then
        copyToClipboard("https://wa.me/6289503417432")
    end

    -- Garis tepat di bawah tombol link
    imgui.NewLine()
    imgui.Separator()

    imgui.NewLine()
    imgui.SetCursorPosX((imgui.GetWindowWidth() - imgui.CalcTextSize("Copyright © Ademods").x) / 2)
    imgui.TextColored(imgui.ImVec4(1.0, 0.4, 0.4, 0.8), "Copyright © Ademods")

    imgui.End()
end)

function main()
    while not isSampAvailable() do wait(0) end
    sampAddChatMessage("{FF4500}[Fishing]{FFFFFF} Creator Ademods, /fish", -1)

    sampRegisterChatCommand("fish", function()
        showWindow[0] = not showWindow[0]
    end)

    lua_thread.create(function()
        while true do
            if isRunning[0] then
                for i = 1, 100000 do
                    if not isRunning[0] then break end
                    for _, key in ipairs(keys) do
                        SendKey(key.value, key.type)
                        wait(1000 / speed[0])
                    end
                end
                isRunning[0] = false
                sampAddChatMessage("{FF4500}[Fishing]{FFFFFF} Selesai", -1)
            end
            wait(0)
        end
    end)
end

function SendKey(value, type)
    local playerId = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
    if playerId and playerId ~= -1 then
        local memPtr = allocateMemory(68)
        sampStorePlayerOnfootData(playerId, memPtr)
        setStructElement(memPtr, type, type == 36 and 1 or 2, value, false)
        sampSendOnfootData(memPtr)
        freeMemory(memPtr)
    end
end
