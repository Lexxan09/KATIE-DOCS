-- ╔══════════════════════════════════════════════════╗
-- ║           Katie HAX  –  Remote Extender          ║
-- ║           github.com/YOUR_USERNAME/KATIE-HAX-DOCS║
-- ╚══════════════════════════════════════════════════╝

-- ══════════════════════════════════════════
--   COLORS
-- ══════════════════════════════════════════
local PINK        = ImGui.ColorConvertFloat4ToU32(ImVec4(1.00, 0.27, 0.60, 1.0))
local PINK_DIM    = ImGui.ColorConvertFloat4ToU32(ImVec4(0.55, 0.10, 0.28, 1.0))
local PINK_HOVER  = ImGui.ColorConvertFloat4ToU32(ImVec4(1.00, 0.45, 0.72, 1.0))
local DARK_BG     = ImGui.ColorConvertFloat4ToU32(ImVec4(0.06, 0.06, 0.09, 0.97))
local TRANSP      = ImGui.ColorConvertFloat4ToU32(ImVec4(0.0,  0.0,  0.0,  0.0))
local WHITE       = ImGui.ColorConvertFloat4ToU32(ImVec4(1.0,  1.0,  1.0,  1.0))
local GREEN       = ImGui.ColorConvertFloat4ToU32(ImVec4(0.2,  1.0,  0.4,  1.0))
local RED_BTN     = ImGui.ColorConvertFloat4ToU32(ImVec4(0.80, 0.10, 0.20, 1.0))
local YELLOW      = ImGui.ColorConvertFloat4ToU32(ImVec4(1.0,  0.85, 0.20, 1.0))
local ORANGE      = ImGui.ColorConvertFloat4ToU32(ImVec4(1.0,  0.55, 0.10, 1.0))

-- ══════════════════════════════════════════
--   TITLE DRAW  (Big "Katie HAX" header)
-- ══════════════════════════════════════════
local function DrawKatieTitle()
    local dl = ImGui.FG
    if not dl then return end

    local win_w = ImGui.GetWindowWidth()
    local title  = "Katie HAX"

    -- gradient letters: pink → white → pink
    local colors = {
        PINK, PINK_HOVER, WHITE, WHITE, PINK_HOVER, WHITE, WHITE, PINK_HOVER, PINK,
    }

    -- measure total width so we can center
    local char_w   = 24
    local total_w  = #title * char_w
    local start_x  = (win_w - total_w) * 0.5
    local y        = 8

    ImGui.SetCursorPos(ImVec2(0, 0))
    ImGui.Dummy(ImVec2(win_w, 38))   -- reserve space

    for i = 1, #title do
        local ch  = title:sub(i, i)
        local col = colors[i] or PINK
        local cx  = start_x + (i - 1) * char_w

        -- shadow
        dl:AddText(ImVec2(cx + 2, y + 2),
            ImGui.ColorConvertFloat4ToU32(ImVec4(0, 0, 0, 0.7)), ch)
        -- main
        dl:AddText(ImVec2(cx, y), col, ch)
    end
end

-- ══════════════════════════════════════════
--   STATE ENUMS
-- ══════════════════════════════════════════
local g_StateEnum = {
    GHOST_MODE      = 1,
    FAST_DICE       = 2,
    ANTI_CHECKPOINT = 3,
    ANTI_TAKE_ITEM  = 4,
    SKIP_UPDATE     = 5,
    BLOCK_SDB       = 6,
    BLOCK_SB        = 7,
}
local g_StateName = {
    "Ghost Mode", "Fast Dice", "Anti Checkpoint",
    "Anti Take Item", "Skip Update", "Block SDB", "Block SB",
}
local g_EspEnum  = { NPC_ESP = 1, PLAYER_ESP = 2 }
local g_EspName  = { "NPC ESP", "Player ESP" }
local g_AutoName = { "PNB", "Collect", "Drop" }

-- ══════════════════════════════════════════
--   RUNTIME STATE
-- ══════════════════════════════════════════
local g_States       = { false,false,false,false,false,false,false }
local g_EspStates    = { false, false }
local g_MainTab      = 1
local g_AutoTab      = 1
local g_CustomName   = ""

-- Executor
local g_Code         = "-- Write Lua here\nlogToConsole(\"`5[Katie HAX]`` Hello!\")\n"
local g_Console      = {}
local g_ConScroll    = true
local MAX_LOG        = 100

local function logOut(msg, col)
    table.insert(g_Console, { msg = tostring(msg), col = col or WHITE })
    if #g_Console > MAX_LOG then table.remove(g_Console, 1) end
    g_ConScroll = true
end

local function runCode(src)
    if src == "" then return end
    logOut(">> Executing...", YELLOW)
    local fn, err = load(src)
    if not fn then
        logOut("[ERR] " .. tostring(err), RED_BTN)
        return
    end
    local ok, res = pcall(fn)
    if ok then
        logOut("[OK] Done.", GREEN)
    else
        logOut("[ERR] " .. tostring(res), RED_BTN)
    end
end

-- Auto-collect class
local Collector = {}
Collector.__index = Collector
function Collector:new()
    return setmetatable({
        active=false, range=3, delay=200, last=0
    }, Collector)
end
function Collector:tick()
    if not self.active then return end
    local now = getCurrentTimeInternal()
    if now - self.last >= self.delay then
        self.last = now
        requestCollectByRange(self.range)
    end
end
local g_Collect = Collector:new()

-- ══════════════════════════════════════════
--   HELPERS
-- ══════════════════════════════════════════
local function Section(label)
    ImGui.PushStyleColor(ImGui.Col.Text, PINK)
    ImGui.TextUnformatted("  " .. label)
    ImGui.PopStyleColor(1)
    ImGui.Separator()
    ImGui.Spacing()
end

local function PinkButton(label, w, h)
    ImGui.PushStyleColor(ImGui.Col.Button,        PINK)
    ImGui.PushStyleColor(ImGui.Col.ButtonHovered, PINK_HOVER)
    local clicked = ImGui.Button(label, w or 0, h or 0)
    ImGui.PopStyleColor(2)
    return clicked
end

-- ══════════════════════════════════════════
--   TAB: CHEATS
-- ══════════════════════════════════════════
local function TabCheats()
    Section("\xef\x80\x93  Patches & Cheats")

    ImGui.BeginGroupPanel("Patches", ImVec2(ImGui.GetContentRegionAvailWidth(), 0))
        if ImGui.BeginTable("##st", 2) then
            for i = 1, #g_StateName do
                ImGui.TableNextColumn()
                local ch, val = ImGui.Checkbox(g_StateName[i], g_States[i])
                if ch then
                    g_States[i] = val
                    logToConsole("`w" .. g_StateName[i] .. "``: " ..
                        (val and "`2ON``" or "`4OFF``"))
                end
            end
            ImGui.EndTable()
        end
    ImGui.EndGroupPanel()

    ImGui.Spacing()
    Section("\xef\x80\xa0  Visual Name")
    ImGui.SetNextItemWidth(ImGui.GetContentRegionAvailWidth())
    local ch2, newName = ImGui.InputTextWithHint(
        "##vname", "Set visual name...", g_CustomName, 128)
    if ch2 then
        g_CustomName = newName
        local p = getLocal()
        if p then
            sendVariant({ [0]="OnNameChanged", [1]="``"..g_CustomName.."``" }, p.netId)
        end
    end
    ImGui.Spacing()
end

-- ══════════════════════════════════════════
--   TAB: AUTOMATIONS
-- ══════════════════════════════════════════
local AutoPages = {
    function() -- PNB
        ImGui.TextUnformatted("Put & Break – coming soon")
    end,
    function() -- Collect
        local c1,v1 = ImGui.Checkbox("Enable##col", g_Collect.active)
        if c1 then g_Collect.active = v1 end
        ImGui.Spacing()
        local c2,v2 = ImGui.SliderInt("Range##col", g_Collect.range, 1, 10)
        if c2 then g_Collect.range = v2 end
        local c3,v3 = ImGui.SliderInt("Delay (ms)##col", g_Collect.delay, 60, 2000)
        if c3 then g_Collect.delay = v3 end
        if g_Collect.active then
            ImGui.PushStyleColor(ImGui.Col.Text, GREEN)
            ImGui.TextUnformatted("  ● ACTIVE")
            ImGui.PopStyleColor(1)
        end
    end,
    function() -- Drop
        ImGui.TextUnformatted("Auto Drop – coming soon")
    end,
}

local function TabAuto()
    Section("\xef\x82\x85  Automations")
    local left_w = 70
    if ImGui.BeginChild("##al", ImVec2(left_w, 0), false) then
        for i,name in ipairs(g_AutoName) do
            local active = (g_AutoTab == i)
            ImGui.PushStyleColor(ImGui.Col.Button, active and PINK or TRANSP)
            ImGui.PushStyleColor(ImGui.Col.ButtonHovered, PINK_HOVER)
            ImGui.PushStyleColor(ImGui.Col.Text, active and WHITE or PINK)
            if ImGui.Button(name.."##at"..i, left_w-4, 34) then g_AutoTab = i end
            ImGui.PopStyleColor(3)
            ImGui.Spacing()
        end
    end
    ImGui.EndChild()
    ImGui.SameLine()
    if ImGui.BeginChild("##ar", ImVec2(ImGui.GetContentRegionAvailWidth(), 0), true) then
        if AutoPages[g_AutoTab] then AutoPages[g_AutoTab]() end
    end
    ImGui.EndChild()
end

-- ══════════════════════════════════════════
--   TAB: ESP
-- ══════════════════════════════════════════
local function TabEsp()
    Section("\xef\x80\x82  ESP")
    ImGui.BeginGroupPanel("Visuals", ImVec2(ImGui.GetContentRegionAvailWidth(), 0))
        local c1,v1 = ImGui.Checkbox("NPC ESP (green)", g_EspStates[1])
        if c1 then g_EspStates[1] = v1 end
        local c2,v2 = ImGui.Checkbox("Player ESP (pink)", g_EspStates[2])
        if c2 then g_EspStates[2] = v2 end
    ImGui.EndGroupPanel()
    ImGui.Spacing()
    ImGui.PushStyleColor(ImGui.Col.Text, YELLOW)
    ImGui.TextUnformatted("  Boxes + lines drawn to your position.")
    ImGui.PopStyleColor(1)
end

-- ══════════════════════════════════════════
--   TAB: EXECUTOR
-- ══════════════════════════════════════════
local function TabExec()
    local aw = ImGui.GetContentRegionAvailWidth()
    local wh = ImGui.GetWindowHeight()

    Section("\xef\x84\xa1  Lua Executor")

    -- Toolbar
    if PinkButton("  Run  ##ex", 72, 26) then runCode(g_Code) end
    ImGui.SameLine()
    ImGui.PushStyleColor(ImGui.Col.Button,        RED_BTN)
    ImGui.PushStyleColor(ImGui.Col.ButtonHovered, ORANGE)
    if ImGui.Button(" Clear ##ex", 72, 26) then g_Code = "" end
    ImGui.PopStyleColor(2)
    ImGui.SameLine()
    ImGui.PushStyleColor(ImGui.Col.Button, ImGui.ColorConvertFloat4ToU32(ImVec4(.1,.1,.14,1)))
    ImGui.PushStyleColor(ImGui.Col.ButtonHovered, ImGui.ColorConvertFloat4ToU32(ImVec4(.18,.18,.24,1)))
    if ImGui.Button("Clear Log##ex", 90, 26) then g_Console = {} end
    ImGui.PopStyleColor(2)

    ImGui.Spacing()

    -- Code editor
    local eh = wh * 0.42
    ImGui.PushStyleColor(ImGui.Col.FrameBg, ImGui.ColorConvertFloat4ToU32(ImVec4(.03,.03,.05,1)))
    local changed, newCode = ImGui.InputTextMultiline("##luaed", g_Code, 65536, aw, eh)
    ImGui.PopStyleColor(1)
    if changed then g_Code = newCode end

    ImGui.Spacing()
    ImGui.Separator()
    ImGui.Spacing()

    -- Console
    ImGui.PushStyleColor(ImGui.Col.Text, PINK)
    ImGui.TextUnformatted("  Output Console")
    ImGui.PopStyleColor(1)

    local ch = wh * 0.28
    ImGui.PushStyleColor(ImGui.Col.ChildBg, ImGui.ColorConvertFloat4ToU32(ImVec4(.02,.02,.04,1)))
    if ImGui.BeginChild("##con", ImVec2(aw, ch), true) then
        for _,e in ipairs(g_Console) do
            ImGui.PushStyleColor(ImGui.Col.Text, e.col)
            ImGui.TextUnformatted(e.msg)
            ImGui.PopStyleColor(1)
        end
        if g_ConScroll then
            ImGui.SetScrollHereY(1.0)
            g_ConScroll = false
        end
    end
    ImGui.EndChild()
    ImGui.PopStyleColor(1)
end

-- ══════════════════════════════════════════
--   TAB: SETTINGS
-- ══════════════════════════════════════════
local g_Opacity = 0.95

local function TabSettings()
    Section("\xef\x80\x93  Settings")

    ImGui.BeginGroupPanel("Window", ImVec2(ImGui.GetContentRegionAvailWidth(), 0))
        local c1,v1 = ImGui.SliderFloat("Opacity##s", g_Opacity, 0.3, 1.0, "%.2f")
        if c1 then g_Opacity = v1 end
    ImGui.EndGroupPanel()

    ImGui.Spacing()
    ImGui.BeginGroupPanel("Info", ImVec2(ImGui.GetContentRegionAvailWidth(), 0))
        ImGui.PushStyleColor(ImGui.Col.Text, PINK)
        ImGui.TextUnformatted("  Katie HAX  |  Custom Build")
        ImGui.PopStyleColor(1)
        ImGui.TextUnformatted("  Remote Extender v1.0")
        ImGui.TextUnformatted("  Growtopia  |  x64")
        ImGui.Spacing()
        ImGui.PushStyleColor(ImGui.Col.Text, YELLOW)
        ImGui.TextUnformatted("  Hotkey: Insert")
        ImGui.PopStyleColor(1)
    ImGui.EndGroupPanel()
end

-- ══════════════════════════════════════════
--   MAIN RENDER HOOK
-- ══════════════════════════════════════════
local TAB_LABELS = { "Cheats","Auto","ESP","Exec","Config" }
local TAB_FNS    = { TabCheats, TabAuto, TabEsp, TabExec, TabSettings }

local function fRenderHook(dt)
    ImGui.SetNextWindowSize(ImVec2(640, 460), ImGui.Cond.Once)

    ImGui.PushStyleColor(ImGui.Col.WindowBg,
        ImGui.ColorConvertFloat4ToU32(ImVec4(0.07,0.07,0.10, g_Opacity)))
    ImGui.PushStyleColor(ImGui.Col.TitleBg,          PINK_DIM)
    ImGui.PushStyleColor(ImGui.Col.TitleBgActive,     PINK)
    ImGui.PushStyleColor(ImGui.Col.Border,            PINK)
    ImGui.PushStyleColor(ImGui.Col.CheckMark,         PINK)
    ImGui.PushStyleColor(ImGui.Col.SliderGrab,        PINK)
    ImGui.PushStyleColor(ImGui.Col.SliderGrabActive,  PINK_HOVER)
    ImGui.PushStyleColor(ImGui.Col.FrameBgHovered,
        ImGui.ColorConvertFloat4ToU32(ImVec4(0.3,0.05,0.15,1)))
    ImGui.PushStyleColor(ImGui.Col.FrameBgActive,
        ImGui.ColorConvertFloat4ToU32(ImVec4(0.4,0.07,0.20,1)))
    ImGui.PushStyleColor(ImGui.Col.SeparatorHovered,  PINK)
    ImGui.PushStyleColor(ImGui.Col.SeparatorActive,   PINK_HOVER)

    if ImGui.Begin("  Katie HAX##main") then

        -- Draw the big gradient title
        DrawKatieTitle()

        -- Sidebar tabs
        local sw = 72
        if ImGui.BeginChild("##sb", ImVec2(sw, 0), false) then
            for i,lbl in ipairs(TAB_LABELS) do
                local active = (g_MainTab == i)
                ImGui.PushStyleColor(ImGui.Col.Button,        active and PINK or TRANSP)
                ImGui.PushStyleColor(ImGui.Col.ButtonHovered, PINK_HOVER)
                ImGui.PushStyleColor(ImGui.Col.Text,          active and WHITE or PINK)
                if ImGui.Button(lbl.."##st"..i, sw-4, 36) then g_MainTab = i end
                ImGui.PopStyleColor(3)
                ImGui.Spacing()
            end
        end
        ImGui.EndChild()
        ImGui.SameLine()

        -- Content area
        if ImGui.BeginChild("##ct", ImVec2(ImGui.GetContentRegionAvailWidth(), 0), false) then
            if TAB_FNS[g_MainTab] then TAB_FNS[g_MainTab](dt) end
        end
        ImGui.EndChild()
    end
    ImGui.End()
    ImGui.PopStyleColor(11)

    -- ESP draw
    local pl = getLocal()
    if type(pl) == "table" then
        local origin = worldToScreen(pl.pos.x, pl.pos.y)
        if g_EspStates[1] then
            local npcs = getNpc()
            if type(npcs) == "table" then
                for _,v in pairs(npcs) do
                    if v and v.current and v.current.x then
                        local s = worldToScreen(v.current.x-16, v.current.y-16)
                        local e = worldToScreen(v.current.x+16, v.current.y+16)
                        ImGui.BG:AddRect(s, e, 0xFF00FF2C, 0, 1.5)
                        ImGui.BG:AddLine(origin, s, 0x8800FF2C, 1)
                    end
                end
            end
        end
        if g_EspStates[2] then
            local pl_list = getPlayerlist()
            if type(pl_list) == "table" then
                for _,v in pairs(pl_list) do
                    if v and v.pos then
                        local s = worldToScreen(v.pos.x-8,  v.pos.y-8)
                        local e = worldToScreen(v.pos.x+25, v.pos.y+35)
                        ImGui.BG:AddRect(s, e, 0xFFFF69B4, 0, 1.5)
                        ImGui.BG:AddLine(origin, s, 0x88FF69B4, 1)
                    end
                end
            end
        end
    end

    -- Auto collect tick
    g_Collect:tick()

    -- GC
    collectgarbage("collect")
    collectgarbage("setstepmul", 30)
end

-- ══════════════════════════════════════════
--   PACKET HOOKS
-- ══════════════════════════════════════════
local function fOnRaw(raw)
    if raw.type == 0  and g_States[g_StateEnum.GHOST_MODE]      then return true end
    if raw.type == 7  and g_States[g_StateEnum.ANTI_CHECKPOINT]  then return true end
    if raw.type == 11 and g_States[g_StateEnum.ANTI_TAKE_ITEM]   then return true end
    if raw.type == 24 and g_States[g_StateEnum.SKIP_UPDATE] then
        sendPacket(2, "action|enter_game\n")
        logToConsole("`2[SKIP]`` Update skipped.")
    end
    if raw.type == 25 then
        logToConsole("[`"..math.random(1,9).."BAN BYPASS``] Packet blocked!")
        return true
    end
    return false
end

local function fOnGUP(raw)
    if raw.type == 8 and g_States[g_StateEnum.FAST_DICE] and raw.value == 0 then
        logToConsole("`3[DICE]`` Will roll: "..(raw.padding3+1))
    end
    return false
end

local function fOnVarlist(vlist, netid)
    local h = hash32(vlist[0])
    if h == hash32("OnSDBroadcast") then
        logToConsole("`4[ANTI-SDB]`` Blocked!")
        return true
    end
    if h == hash32("OnConsoleMessage") then
        if vlist[1] and vlist[1]:match("CP:0_PL:4_OID:_CT:%[SB%]_")
            and g_States[g_StateEnum.BLOCK_SB] then
            return true
        end
    end
    return false
end

local function fOnText(type, pkt)
    local wt = pkt:lower():match("/warp%s+(%S+)")
    if wt then
        sendPacket(3,"action|join_request\nname|"..wt:upper().."\ninvitedWorld|0\n")
        logToConsole("`"..math.random(1,9).."Warping``: `w"..wt:upper().."``")
        return true
    end
    if pkt:lower():match("/bscan") then
        local nm = {}
        for _,t in pairs(getTile()) do
            if t then
                for _,k in ipairs({"fg","bg"}) do
                    local id = t[k]
                    if id and id ~= 0 then nm[id] = (nm[id] or 0)+1 end
                end
            end
        end
        local d = ""
        for id,c in pairs(nm) do d=d..id..","..c.."," end
        local dlg =
            "add_label_with_icon|big|World Blocks|left|6016|\n"..
            "add_spacer|small\n"..
            "add_label_with_icon_button_list|small|`w%s : %s|left|bScan_|itemID_itemAmount|"..
            d.."\nadd_spacer|small|\nend_dialog|bscan|Exit||\nadd_quick_exit|\n"
        local v={} v[0]="OnDialogRequest" v[1]=dlg
        sendVariant(v,-1,100)
        return true
    end
    if pkt:lower():match("/fscan") then
        local mp = {}
        for _,o in pairs(getWorldObject()) do
            if o and o.id then mp[o.id]=(mp[o.id] or 0)+(o.amount or 1) end
        end
        local d = ""
        for id,a in pairs(mp) do d=d..id..","..a.."," end
        local dlg =
            "add_label_with_icon|big|Floating Objects|left|6016|\n"..
            "add_spacer|small\n"..
            "add_label_with_icon_button_list|small|`w%s : %s|left|fScan_|itemID_itemAmount|"..
            d.."\nadd_spacer|small|\nend_dialog|fscan|Exit||\nadd_quick_exit|\n"
        local v={} v[0]="OnDialogRequest" v[1]=dlg
        sendVariant(v,-1,100)
        return true
    end
    return false
end

-- ══════════════════════════════════════════
--   REGISTER
-- ══════════════════════════════════════════
AddHook("onvarlist",          "KH_01", fOnVarlist)
AddHook("OnRender",           "KH_02", fRenderHook)
AddHook("onrawpacket",        "KH_03", fOnRaw)
AddHook("ongameupdatepacket", "KH_04", fOnGUP)
AddHook("ontextpacket",       "KH_05", fOnText)

logToConsole("`5[Katie HAX]`` Remote extender loaded! \xe2\x99\xa5")
