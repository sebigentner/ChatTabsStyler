local addonName, ns = ...
local L = ns.L

ns.BUILTIN_FONTS = {
    { key = "FRIZQT", name = "Friz Quadrata", path = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF" },
    { key = "ARIALN", name = "Arial Narrow", path = "Fonts\\ARIALN.TTF" },
    { key = "MORPHEUS", name = "Morpheus", path = "Fonts\\MORPHEUS.TTF" },
    { key = "SKURRI", name = "Skurri", path = "Fonts\\SKURRI.TTF" },
    { key = "DORISPP", name = "Doris PP", path = "Interface\\AddOns\\ChatTabsStyler\\Fonts\\DORISPP.TTF" },
}

function ns.GetAvailableFonts()
    local list = {}
    local seenNames = {}

    for _, f in ipairs(ns.BUILTIN_FONTS) do
        table.insert(list, { key = f.key, name = f.name, path = f.path })
        seenNames[f.name:lower()] = true
    end

    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM and LSM.HashTable then
        local fonts = LSM:HashTable("font")
        local lsmEntries = {}
        if type(fonts) == "table" then
            for name, path in pairs(fonts) do
                if type(name) == "string" and type(path) == "string" and not seenNames[name:lower()] then
                    table.insert(lsmEntries, { key = name, name = name, path = path })
                    seenNames[name:lower()] = true
                end
            end
        end
        table.sort(lsmEntries, function(a, b)
            return a.name:lower() < b.name:lower()
        end)
        for _, entry in ipairs(lsmEntries) do
            table.insert(list, entry)
        end
    end

    return list
end

ns.DEFAULTS = {
    addonEnabled = true,
    useCustomStyle = true,
    showBackground = true,
    showBorder = true,
    borderSize = 1,
    tabHeight = 24,
    tabMinWidth = 44,
    tabSpacing = 2,
    paddingLeft = 12,
    paddingRight = 12,
    textOffsetY = 0,
    marginTop = 2,
    marginBottom = 2,
    marginLeft = 1,
    marginRight = 1,
    cornerStyle = "SHARP", -- "SHARP" | "SOFT"
    tabShadow = false,

    indicatorStyle = "BOTTOM", -- "BOTTOM" | "TOP" | "NONE"
    indicatorHeight = 2,
    useClassAccent = false,

    fontKey = "FRIZQT",
    fontSize = 12,
    fontOutline = "OUTLINE", -- "" | "OUTLINE" | "THICKOUTLINE"
    fontShadow = true,
    textAlign = "CENTER", -- "LEFT" | "CENTER" | "RIGHT"

    activeBgColor = { r = 0.08, g = 0.09, b = 0.13, a = 0.90 },
    inactiveBgColor = { r = 0.04, g = 0.05, b = 0.07, a = 0.55 },
    hoverBgColor = { r = 0.14, g = 0.17, b = 0.24, a = 0.85 },

    activeBorderColor = { r = 0.25, g = 0.55, b = 0.85, a = 0.90 },
    inactiveBorderColor = { r = 0.18, g = 0.20, b = 0.26, a = 0.50 },

    indicatorColor = { r = 0.00, g = 0.78, b = 1.00, a = 1.00 },

    activeTextColor = { r = 1.00, g = 1.00, b = 1.00, a = 1.00 },
    inactiveTextColor = { r = 0.65, g = 0.68, b = 0.75, a = 1.00 },
    hoverTextColor = { r = 0.90, g = 0.95, b = 1.00, a = 1.00 },
    useClassText = false,

    activeAlpha = 1.0,
    inactiveAlpha = 0.75,
    hoverOnly = false,
    fadeOutDelay = 1.5,
    chatFadeEnabled = true,
    chatFadeTime = 120,
    hideGlow = false,
}

ns.PRESETS = {
    MODERN_FLAT = {
        useCustomStyle = true,
        showBackground = true,
        showBorder = true,
        borderSize = 1,
        tabHeight = 24,
        tabPadding = 14,
        cornerStyle = "SHARP",
        tabShadow = false,
        indicatorStyle = "BOTTOM",
        indicatorHeight = 2,
        useClassAccent = false,
        fontOutline = "OUTLINE",
        fontShadow = true,
        activeBgColor = { r = 0.08, g = 0.09, b = 0.13, a = 0.90 },
        inactiveBgColor = { r = 0.04, g = 0.05, b = 0.07, a = 0.55 },
        hoverBgColor = { r = 0.14, g = 0.17, b = 0.24, a = 0.85 },
        activeBorderColor = { r = 0.25, g = 0.55, b = 0.85, a = 0.90 },
        inactiveBorderColor = { r = 0.18, g = 0.20, b = 0.26, a = 0.50 },
        indicatorColor = { r = 0.00, g = 0.78, b = 1.00, a = 1.00 },
        activeTextColor = { r = 1.00, g = 1.00, b = 1.00, a = 1.00 },
        inactiveTextColor = { r = 0.65, g = 0.68, b = 0.75, a = 1.00 },
        hoverTextColor = { r = 0.90, g = 0.95, b = 1.00, a = 1.00 },
        useClassText = false,
        activeAlpha = 1.0,
        inactiveAlpha = 0.75,
    },
    MINIMAL = {
        useCustomStyle = true,
        showBackground = false,
        showBorder = false,
        borderSize = 1,
        tabHeight = 22,
        tabPadding = 10,
        cornerStyle = "SHARP",
        tabShadow = false,
        indicatorStyle = "BOTTOM",
        indicatorHeight = 2,
        useClassAccent = false,
        fontOutline = "OUTLINE",
        fontShadow = true,
        activeBgColor = { r = 0.06, g = 0.07, b = 0.09, a = 0.40 },
        inactiveBgColor = { r = 0.00, g = 0.00, b = 0.00, a = 0.00 },
        hoverBgColor = { r = 0.10, g = 0.12, b = 0.16, a = 0.45 },
        activeBorderColor = { r = 0.20, g = 0.22, b = 0.28, a = 0.00 },
        inactiveBorderColor = { r = 0.15, g = 0.15, b = 0.18, a = 0.00 },
        indicatorColor = { r = 1.00, g = 0.82, b = 0.00, a = 1.00 },
        activeTextColor = { r = 1.00, g = 1.00, b = 1.00, a = 1.00 },
        inactiveTextColor = { r = 0.58, g = 0.60, b = 0.65, a = 1.00 },
        hoverTextColor = { r = 1.00, g = 0.92, b = 0.50, a = 1.00 },
        useClassText = false,
        activeAlpha = 1.0,
        inactiveAlpha = 0.65,
    },
    GLASS = {
        useCustomStyle = true,
        showBackground = true,
        showBorder = true,
        borderSize = 1,
        tabHeight = 24,
        tabPadding = 14,
        cornerStyle = "SOFT",
        tabShadow = false,
        indicatorStyle = "TOP",
        indicatorHeight = 2,
        useClassAccent = false,
        fontOutline = "",
        fontShadow = true,
        activeBgColor = { r = 0.14, g = 0.19, b = 0.28, a = 0.72 },
        inactiveBgColor = { r = 0.07, g = 0.09, b = 0.14, a = 0.40 },
        hoverBgColor = { r = 0.20, g = 0.26, b = 0.38, a = 0.75 },
        activeBorderColor = { r = 0.55, g = 0.75, b = 1.00, a = 0.70 },
        inactiveBorderColor = { r = 0.35, g = 0.45, b = 0.60, a = 0.35 },
        indicatorColor = { r = 0.55, g = 0.85, b = 1.00, a = 0.95 },
        activeTextColor = { r = 0.96, g = 0.98, b = 1.00, a = 1.00 },
        inactiveTextColor = { r = 0.72, g = 0.78, b = 0.88, a = 1.00 },
        hoverTextColor = { r = 1.00, g = 1.00, b = 1.00, a = 1.00 },
        useClassText = false,
        activeAlpha = 1.0,
        inactiveAlpha = 0.80,
    },
    CLASS = {
        useCustomStyle = true,
        showBackground = true,
        showBorder = true,
        borderSize = 1,
        tabHeight = 24,
        tabPadding = 14,
        cornerStyle = "SHARP",
        tabShadow = false,
        indicatorStyle = "BOTTOM",
        indicatorHeight = 2,
        useClassAccent = true,
        fontOutline = "OUTLINE",
        fontShadow = true,
        activeBgColor = { r = 0.07, g = 0.08, b = 0.10, a = 0.90 },
        inactiveBgColor = { r = 0.04, g = 0.04, b = 0.06, a = 0.55 },
        hoverBgColor = { r = 0.12, g = 0.14, b = 0.18, a = 0.85 },
        activeBorderColor = { r = 0.35, g = 0.35, b = 0.40, a = 0.80 },
        inactiveBorderColor = { r = 0.16, g = 0.16, b = 0.20, a = 0.45 },
        activeTextColor = { r = 1.00, g = 1.00, b = 1.00, a = 1.00 },
        inactiveTextColor = { r = 0.65, g = 0.68, b = 0.72, a = 1.00 },
        hoverTextColor = { r = 1.00, g = 1.00, b = 1.00, a = 1.00 },
        useClassText = true,
        tabShadow = false,
        activeAlpha = 1.0,
        inactiveAlpha = 0.75,
    },
    SHADOW = {
        useCustomStyle = true,
        showBackground = true,
        showBorder = true,
        borderSize = 1,
        tabHeight = 24,
        tabPadding = 14,
        cornerStyle = "SHARP",
        tabShadow = true,
        indicatorStyle = "BOTTOM",
        indicatorHeight = 2,
        useClassAccent = false,
        fontOutline = "OUTLINE",
        fontShadow = true,
        activeBgColor = { r = 0.02, g = 0.02, b = 0.03, a = 0.94 },
        inactiveBgColor = { r = 0.01, g = 0.01, b = 0.02, a = 0.72 },
        hoverBgColor = { r = 0.07, g = 0.07, b = 0.11, a = 0.92 },
        activeBorderColor = { r = 0.00, g = 0.00, b = 0.00, a = 0.95 },
        inactiveBorderColor = { r = 0.00, g = 0.00, b = 0.00, a = 0.75 },
        indicatorColor = { r = 0.62, g = 0.45, b = 0.98, a = 0.95 },
        activeTextColor = { r = 0.96, g = 0.96, b = 1.00, a = 1.00 },
        inactiveTextColor = { r = 0.50, g = 0.52, b = 0.58, a = 1.00 },
        hoverTextColor = { r = 0.88, g = 0.84, b = 1.00, a = 1.00 },
        useClassText = false,
        activeAlpha = 1.0,
        inactiveAlpha = 0.80,
    },
    CLEAN = {
        useCustomStyle = true,
        showBackground = true,
        showBorder = false,
        borderSize = 1,
        tabHeight = 27,
        tabMinWidth = 74,
        tabSpacing = 3,
        paddingLeft = 9,
        paddingRight = 12,
        marginTop = 2,
        marginBottom = 2,
        marginLeft = 0,
        marginRight = 1,
        textOffsetY = 0,
        textAlign = "CENTER",
        cornerStyle = "SHARP",
        tabShadow = false,
        indicatorStyle = "NONE",
        indicatorHeight = 2,
        useClassAccent = false,
        fontKey = "DORISPP",
        fontSize = 12,
        fontOutline = "",
        fontShadow = true,
        activeBgColor = { r = 0, g = 0, b = 0, a = 0.57 },
        inactiveBgColor = { r = 0, g = 0, b = 0, a = 0 },
        hoverBgColor = { r = 0.1, g = 0.12, b = 0.16, a = 0.45 },
        activeBorderColor = { r = 0, g = 0, b = 0, a = 0 },
        inactiveBorderColor = { r = 0, g = 0, b = 0, a = 0 },
        indicatorColor = { r = 1, g = 0.82, b = 0, a = 0 },
        activeTextColor = { r = 1, g = 1, b = 1, a = 1 },
        inactiveTextColor = { r = 0.92, g = 0.98, b = 1, a = 1 },
        hoverTextColor = { r = 1, g = 0.92, b = 0.5, a = 1 },
        useClassText = false,
        activeAlpha = 0.55,
        inactiveAlpha = 0,
    },
}

local function DeepCopy(src)
    if type(src) ~= "table" then
        return src
    end
    local copy = {}
    for k, v in pairs(src) do
        copy[k] = DeepCopy(v)
    end
    return copy
end

local function CopyDefaults(dst, src)
    if type(dst) ~= "table" then
        dst = {}
    end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

local function GetClassColor()
    local _, classFile = UnitClass("player")
    if C_ClassColor and C_ClassColor.GetClassColor and classFile then
        local c = C_ClassColor.GetClassColor(classFile)
        if c then
            return c.r, c.g, c.b
        end
    end
    local c = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
    if c then
        return c.r, c.g, c.b
    end
    return 0.0, 0.78, 1.0
end

local function GetFontPath(fontKey)
    for _, fontInfo in ipairs(ns.BUILTIN_FONTS) do
        if fontInfo.key == fontKey or fontInfo.name == fontKey then
            return fontInfo.path
        end
    end
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if LSM and LSM.Fetch and fontKey then
        local path = LSM:Fetch("font", fontKey, true)
        if path then
            return path
        end
    end
    return STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end

local BLIZZ_TEX_SUFFIXES = {
    "Left", "Middle", "Right",
    "ActiveLeft", "ActiveMiddle", "ActiveRight",
    "HighlightLeft", "HighlightMiddle", "HighlightRight",
}

local function SetBlizzardTabTexturesAlpha(tab, alpha)
    local tabName = tab:GetName()
    for _, suffix in ipairs(BLIZZ_TEX_SUFFIXES) do
        local tex = tab[suffix] or (tabName and _G[tabName .. suffix])
        if tex and tex.SetAlpha then
            tex:SetAlpha(alpha)
        end
    end
end

local function GetTabFontString(tab)
    local tabName = tab:GetName()
    return tab.Text or (tabName and _G[tabName .. "Text"]) or (tab.GetFontString and tab:GetFontString())
end

local function IsTabSelected(tab)
    local id = tab:GetID()
    local chatFrame = id and _G["ChatFrame" .. id]
    if not chatFrame then
        return false
    end
    if chatFrame.isDocked then
        if FCFDock_GetSelectedWindow and GENERAL_CHAT_DOCK then
            return FCFDock_GetSelectedWindow(GENERAL_CHAT_DOCK) == chatFrame
        end
        return SELECTED_CHAT_FRAME == chatFrame
    end
    return true
end

local function EnsureStyleFrame(tab)
    if tab.cbStyleFrame then
        return tab.cbStyleFrame
    end

    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local frame = CreateFrame("Frame", nil, tab, template)
    frame:SetPoint("TOPLEFT", tab, "TOPLEFT", 1, -2)
    frame:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -1, 2)
    frame:SetFrameLevel(math.max(0, tab:GetFrameLevel() - 1))

    local indicator = frame:CreateTexture(nil, "OVERLAY")
    frame.indicator = indicator

    local dropShadow = frame:CreateTexture(nil, "BACKGROUND", nil, -2)
    dropShadow:SetPoint("TOPLEFT", frame, "TOPLEFT", -2, 1)
    dropShadow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 3, -3)
    dropShadow:SetColorTexture(0, 0, 0, 0.55)
    dropShadow:Hide()
    frame.dropShadow = dropShadow

    tab.cbStyleFrame = frame

    if not tab.cbHookedHover then
        tab.cbHookedHover = true
        tab:HookScript("OnEnter", function(self)
            self.cbHovered = true
            ns.StyleTab(self)
        end)
        tab:HookScript("OnLeave", function(self)
            self.cbHovered = false
            ns.StyleTab(self)
        end)
    end

    return frame
end

local hoverTicker = nil
local hoverFadeFactor = 1.0
local lastHoveredTime = 0

local function CheckAnyChatHovered()
    if GeneralDockManager and GeneralDockManager:IsMouseOver() then
        return true
    end
    local numWindows = NUM_CHAT_WINDOWS or 10
    for i = 1, numWindows do
        local cf = _G["ChatFrame" .. i]
        if cf and cf:IsShown() and cf:IsMouseOver() then
            return true
        end
        local tab = _G["ChatFrame" .. i .. "Tab"]
        if tab and tab:IsShown() and tab:IsMouseOver() then
            return true
        end
    end
    return false
end

local isRestoringDefault = false

local function RestoreBlizzardTab(tab)
    if not tab then
        return
    end
    SetBlizzardTabTexturesAlpha(tab, 1)
    if tab.cbStyleFrame then
        tab.cbStyleFrame:Hide()
    end
    local tabName = tab:GetName()
    local glow = tab.glow or (tabName and _G[tabName .. "Glow"])
    if glow then
        glow:SetAlpha(1)
    end
    local fontString = GetTabFontString(tab)
    if fontString then
        local fontObject = GameFontNormalSmall or ChatFontNormal
        if fontObject and fontObject.GetFont then
            local f, s, fl = fontObject:GetFont()
            if f then
                fontString:SetFont(f, s or 12, fl or "")
            end
        end
        fontString:SetShadowOffset(1, -1)
        fontString:SetShadowColor(0, 0, 0, 1)
        if fontString.SetWidth then
            fontString:SetWidth(0)
        end
        if fontString.SetJustifyH then
            fontString:SetJustifyH("CENTER")
        end
        fontString:ClearAllPoints()
        fontString:SetPoint("CENTER", tab, "CENTER", 0, -2)
    end
    tab:SetHeight(32)
    if PanelTemplates_TabResize then
        PanelTemplates_TabResize(tab, 0)
    end
    if FCFTab_UpdateColors then
        FCFTab_UpdateColors(tab, IsTabSelected(tab))
    end
end

local function IsTabAlerting(tab)
    if not tab then
        return false
    end
    if tab.alerting then
        return true
    end
    local tabName = tab:GetName()
    local glow = tab.glow or (tabName and _G[tabName .. "Glow"])
    if glow and glow:IsShown() then
        return true
    end
    return false
end

local function ApplyTabAlpha(tab)
    if not tab or not ChatTabsStylerDB or isRestoringDefault then
        return
    end
    local db = ChatTabsStylerDB
    if db.addonEnabled == false then
        return
    end
    local selected = IsTabSelected(tab)
    local alerting = (not db.hideGlow) and IsTabAlerting(tab)
    local targetAlpha = selected and db.activeAlpha or db.inactiveAlpha
    if db.hoverOnly then
        targetAlpha = targetAlpha * hoverFadeFactor
    end
    if alerting then
        targetAlpha = math.max(targetAlpha, math.max(0.85, db.activeAlpha or 1.0))
    end
    if UIFrameFadeRemoveFrame then
        UIFrameFadeRemoveFrame(tab)
    end
    tab:SetAlpha(targetAlpha)
end

local function ApplyAllTabsAlpha()
    local numWindows = NUM_CHAT_WINDOWS or 10
    for i = 1, numWindows do
        local tab = _G["ChatFrame" .. i .. "Tab"]
        if tab then
            ApplyTabAlpha(tab)
        end
    end
end

function ns.StyleTab(tab)
    if not tab or not ChatTabsStylerDB or isRestoringDefault then
        return
    end
    local db = ChatTabsStylerDB
    if db.addonEnabled == false then
        RestoreBlizzardTab(tab)
        return
    end
    local selected = IsTabSelected(tab)
    local hovered = tab.cbHovered == true
    local styleFrame = EnsureStyleFrame(tab)
    local fontString = GetTabFontString(tab)
    local tabName = tab:GetName()
    local glow = tab.glow or (tabName and _G[tabName .. "Glow"])

    if glow then
        glow:SetAlpha(db.hideGlow and 0 or 1)
    end

    -- Alpha handling (including mouseover-only mode with fade delay)
    ApplyTabAlpha(tab)

    if not db.useCustomStyle then
        SetBlizzardTabTexturesAlpha(tab, 1)
        styleFrame:Hide()
        if fontString then
            fontString:SetFont(GetFontPath(db.fontKey), db.fontSize, db.fontOutline)
            if db.fontShadow then
                fontString:SetShadowOffset(1, -1)
                fontString:SetShadowColor(0, 0, 0, 0.85)
            else
                fontString:SetShadowOffset(0, 0)
            end
        end
        return
    end

    -- Custom styling enabled
    SetBlizzardTabTexturesAlpha(tab, 0)
    styleFrame:Show()
    styleFrame:ClearAllPoints()
    styleFrame:SetPoint("TOPLEFT", tab, "TOPLEFT", db.marginLeft or 1, -(db.marginTop or 2))
    styleFrame:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -(db.marginRight or 1), db.marginBottom or 2)
    styleFrame:SetFrameLevel(math.max(0, tab:GetFrameLevel() - 1))

    -- Backdrop configuration
    local edgeFile = nil
    local edgeSize = 0
    local insets = { left = 0, right = 0, top = 0, bottom = 0 }
    local bgFile = nil

    if db.showBackground ~= false then
        bgFile = (db.cornerStyle == "SOFT") and "Interface\\ChatFrame\\ChatFrameBackground" or "Interface\\Buttons\\WHITE8x8"
    end

    if db.cornerStyle == "SOFT" then
        if db.showBorder then
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border"
            edgeSize = math.max(8, (db.borderSize or 1) * 6)
            insets = { left = 2, right = 2, top = 2, bottom = 2 }
        end
    else
        if db.showBorder then
            edgeFile = "Interface\\Buttons\\WHITE8x8"
            edgeSize = math.max(1, db.borderSize or 1)
        end
    end

    styleFrame:SetBackdrop({
        bgFile = bgFile,
        edgeFile = edgeFile,
        tile = false,
        tileSize = 0,
        edgeSize = edgeSize,
        insets = insets,
    })

    -- Background color
    if db.showBackground ~= false then
        local bg = selected and db.activeBgColor or (hovered and db.hoverBgColor or db.inactiveBgColor)
        styleFrame:SetBackdropColor(bg.r, bg.g, bg.b, bg.a)
    end

    if styleFrame.dropShadow then
        if db.tabShadow then
            styleFrame.dropShadow:Show()
        else
            styleFrame.dropShadow:Hide()
        end
    end

    -- Border color
    if db.showBorder then
        local bc = selected and db.activeBorderColor or db.inactiveBorderColor
        if selected and db.useClassAccent then
            local cr, cg, cb = GetClassColor()
            styleFrame:SetBackdropBorderColor(cr, cg, cb, bc.a)
        else
            styleFrame:SetBackdropBorderColor(bc.r, bc.g, bc.b, bc.a)
        end
    end

    -- Active Indicator
    local ind = styleFrame.indicator
    if selected and db.indicatorStyle ~= "NONE" then
        local ir, ig, ib, ia = db.indicatorColor.r, db.indicatorColor.g, db.indicatorColor.b, db.indicatorColor.a
        if db.useClassAccent then
            ir, ig, ib = GetClassColor()
            ia = 1.0
        end
        ind:SetColorTexture(ir, ig, ib, ia)
        ind:ClearAllPoints()
        local insetX = (db.cornerStyle == "SOFT" and db.showBorder) and 3 or (db.showBorder and db.borderSize or 0)
        if db.indicatorStyle == "TOP" then
            ind:SetPoint("TOPLEFT", styleFrame, "TOPLEFT", insetX, -insetX)
            ind:SetPoint("TOPRIGHT", styleFrame, "TOPRIGHT", -insetX, -insetX)
        else
            ind:SetPoint("BOTTOMLEFT", styleFrame, "BOTTOMLEFT", insetX, insetX)
            ind:SetPoint("BOTTOMRIGHT", styleFrame, "BOTTOMRIGHT", -insetX, insetX)
        end
        ind:SetHeight(db.indicatorHeight or 2)
        ind:Show()
    else
        ind:Hide()
    end

    -- Font & Text color
    if fontString then
        fontString:SetFont(GetFontPath(db.fontKey), db.fontSize or 12, db.fontOutline or "")
        if db.fontShadow then
            fontString:SetShadowOffset(1, -1)
            fontString:SetShadowColor(0, 0, 0, 0.9)
        else
            fontString:SetShadowOffset(0, 0)
        end

        if selected then
            if db.useClassText then
                local cr, cg, cb = GetClassColor()
                fontString:SetTextColor(cr, cg, cb, 1.0)
            else
                local tc = db.activeTextColor
                fontString:SetTextColor(tc.r, tc.g, tc.b, tc.a)
            end
        elseif hovered then
            local tc = db.hoverTextColor
            fontString:SetTextColor(tc.r, tc.g, tc.b, tc.a)
        else
            local tc = db.inactiveTextColor
            fontString:SetTextColor(tc.r, tc.g, tc.b, tc.a)
        end

        local padLeft = db.paddingLeft or 12
        local padRight = db.paddingRight or 12
        local offsetX = (padLeft - padRight) * 0.5
        local offsetY = db.textOffsetY or 0

        fontString:ClearAllPoints()
        if fontString.SetWidth then
            fontString:SetWidth(0)
        end
        local align = db.textAlign or "CENTER"
        if fontString.SetJustifyH then
            fontString:SetJustifyH(align)
        end
        if align == "LEFT" then
            fontString:SetPoint("LEFT", tab, "LEFT", padLeft, offsetY)
        elseif align == "RIGHT" then
            fontString:SetPoint("RIGHT", tab, "RIGHT", -padRight, offsetY)
        else
            fontString:SetPoint("CENTER", tab, "CENTER", offsetX, offsetY)
        end

        local textWidth = (fontString.GetUnboundedStringWidth and fontString:GetUnboundedStringWidth())
            or fontString:GetStringWidth() or 40
        local minW = db.tabMinWidth or 44
        tab:SetWidth(math.max(minW, math.ceil(textWidth) + padLeft + padRight))

        local textHeight = (fontString.GetStringHeight and fontString:GetStringHeight()) or db.fontSize or 12
        local minH = math.ceil(textHeight + 10 + (db.marginTop or 2) + (db.marginBottom or 2))
        tab:SetHeight(math.max(db.tabHeight or 24, minH))
    else
        tab:SetHeight(db.tabHeight or 24)
    end
end

local function ApplyDockSpacing()
    if not ChatTabsStylerDB or ChatTabsStylerDB.addonEnabled == false or not ChatTabsStylerDB.useCustomStyle then
        return
    end
    local dock = GENERAL_CHAT_DOCK
    if not dock or not dock.DOCKED_CHAT_FRAMES then
        return
    end
    local spacing = ChatTabsStylerDB.tabSpacing or 2
    local prevTab = nil
    for _, chatFrame in ipairs(dock.DOCKED_CHAT_FRAMES) do
        local tab = chatFrame and chatFrame:GetID() and _G["ChatFrame" .. chatFrame:GetID() .. "Tab"]
        if tab and tab:IsShown() then
            if prevTab then
                tab:ClearAllPoints()
                tab:SetPoint("BOTTOMLEFT", prevTab, "BOTTOMRIGHT", spacing, 0)
            end
            prevTab = tab
        end
    end
end

function ns.ApplyChatFadeSettings()
    local db = ChatTabsStylerDB
    local numWindows = NUM_CHAT_WINDOWS or 10
    local enabled = true
    local timeVisible = 120
    if db and db.addonEnabled ~= false then
        enabled = db.chatFadeEnabled ~= false
        timeVisible = db.chatFadeTime or 120
    end
    for i = 1, numWindows do
        local cf = _G["ChatFrame" .. i]
        if cf then
            if cf.SetFading then
                cf:SetFading(enabled)
            end
            if cf.SetTimeVisible then
                cf:SetTimeVisible(timeVisible)
            end
        end
    end
end

function ns.StyleAllTabs()
    local numWindows = NUM_CHAT_WINDOWS or 10
    for i = 1, numWindows do
        local tab = _G["ChatFrame" .. i .. "Tab"]
        if tab then
            ns.StyleTab(tab)
        end
    end
    ApplyDockSpacing()
    ns.ApplyChatFadeSettings()
end

function ns.SetAddonEnabled(enabled)
    if not ChatTabsStylerDB then
        return
    end
    ChatTabsStylerDB.addonEnabled = enabled and true or false
    if not ChatTabsStylerDB.addonEnabled then
        if hoverTicker then
            hoverTicker:Cancel()
            hoverTicker = nil
        end
        isRestoringDefault = true
        local numWindows = NUM_CHAT_WINDOWS or 10
        for i = 1, numWindows do
            local tab = _G["ChatFrame" .. i .. "Tab"]
            if tab then
                RestoreBlizzardTab(tab)
            end
            local cf = _G["ChatFrame" .. i]
            if cf and FCFTab_UpdateAlpha then
                FCFTab_UpdateAlpha(cf)
            end
        end
        if FCFDock_UpdateTabs and GENERAL_CHAT_DOCK then
            FCFDock_UpdateTabs(GENERAL_CHAT_DOCK, true)
        end
        if FCF_DockUpdate then
            FCF_DockUpdate()
        end
        ns.ApplyChatFadeSettings()
        isRestoringDefault = false
    else
        ns.UpdateHoverWatcher()
    end
end

function ns.UpdateHoverWatcher()
    if hoverTicker then
        hoverTicker:Cancel()
        hoverTicker = nil
    end

    if ChatTabsStylerDB and ChatTabsStylerDB.addonEnabled ~= false and ChatTabsStylerDB.hoverOnly and C_Timer and C_Timer.NewTicker then
        local hoveredNow = CheckAnyChatHovered()
        lastHoveredTime = hoveredNow and GetTime() or 0
        hoverFadeFactor = hoveredNow and 1.0 or 0.0
        hoverTicker = C_Timer.NewTicker(0.05, function()
            local db = ChatTabsStylerDB
            if not db or db.addonEnabled == false or not db.hoverOnly then
                return
            end
            local now = GetTime()
            local hovered = CheckAnyChatHovered()
            if hovered then
                lastHoveredTime = now
            end
            local delay = db.fadeOutDelay or 1.5
            local wantVisible = hovered or ((now - lastHoveredTime) < delay)
            local prevFactor = hoverFadeFactor
            if wantVisible then
                hoverFadeFactor = math.min(1.0, hoverFadeFactor + 0.25)
            else
                hoverFadeFactor = math.max(0.0, hoverFadeFactor - 0.15)
            end
            if hoverFadeFactor ~= prevFactor then
                ApplyAllTabsAlpha()
            end
        end)
    else
        hoverFadeFactor = 1.0
    end
    ns.StyleAllTabs()
end

function ns.ApplyPreset(presetKey)
    local preset = ns.PRESETS[presetKey]
    if not preset or not ChatTabsStylerDB then
        return
    end
    for k, v in pairs(preset) do
        ChatTabsStylerDB[k] = DeepCopy(v)
    end
    ns.UpdateHoverWatcher()
end

function ns.SaveCustomPreset(name)
    if not ChatTabsStylerDB then
        return false
    end
    local trimmed = strtrim(name or "")
    if trimmed == "" then
        return false
    end
    ChatTabsStylerDB.customPresets = ChatTabsStylerDB.customPresets or {}
    local snapshot = {}
    for k in pairs(ns.DEFAULTS) do
        if ChatTabsStylerDB[k] ~= nil then
            snapshot[k] = DeepCopy(ChatTabsStylerDB[k])
        end
    end
    ChatTabsStylerDB.customPresets[trimmed] = snapshot
    ChatTabsStylerDB.selectedCustomPreset = trimmed
    print(string.format(L.PRESET_SAVED_MSG, trimmed))
    return true
end

function ns.ApplyCustomPreset(name)
    if not ChatTabsStylerDB or not ChatTabsStylerDB.customPresets then
        return false
    end
    local preset = ChatTabsStylerDB.customPresets[name]
    if not preset then
        return false
    end
    for k, v in pairs(preset) do
        ChatTabsStylerDB[k] = DeepCopy(v)
    end
    ChatTabsStylerDB.selectedCustomPreset = name
    ns.UpdateHoverWatcher()
    return true
end

function ns.DeleteCustomPreset(name)
    if not ChatTabsStylerDB or not ChatTabsStylerDB.customPresets then
        return
    end
    ChatTabsStylerDB.customPresets[name] = nil
    if ChatTabsStylerDB.selectedCustomPreset == name then
        ChatTabsStylerDB.selectedCustomPreset = nil
    end
end

function ns.ResetToDefaults()
    local savedPresets = ChatTabsStylerDB and ChatTabsStylerDB.customPresets
    ChatTabsStylerDB = DeepCopy(ns.DEFAULTS)
    if savedPresets then
        ChatTabsStylerDB.customPresets = savedPresets
    end
    ns.UpdateHoverWatcher()
    print(L.RESET_MSG)
end

local function SetupHooks()
    if ns.hooksInitialized then
        return
    end
    ns.hooksInitialized = true

    if FCFTab_UpdateColors then
        hooksecurefunc("FCFTab_UpdateColors", function(tab)
            ns.StyleTab(tab)
        end)
    end

    if FCFTab_UpdateAlpha then
        hooksecurefunc("FCFTab_UpdateAlpha", function(chatFrame)
            if chatFrame and chatFrame.GetID then
                local tab = _G["ChatFrame" .. chatFrame:GetID() .. "Tab"]
                if tab then
                    ApplyTabAlpha(tab)
                end
            end
        end)
    end

    if FCF_FadeInChatFrame then
        hooksecurefunc("FCF_FadeInChatFrame", function(chatFrame)
            if chatFrame and chatFrame.GetID then
                local tab = _G["ChatFrame" .. chatFrame:GetID() .. "Tab"]
                if tab then
                    ApplyTabAlpha(tab)
                end
            end
        end)
    end

    if FCF_FadeOutChatFrame then
        hooksecurefunc("FCF_FadeOutChatFrame", function(chatFrame)
            if chatFrame and chatFrame.GetID then
                local tab = _G["ChatFrame" .. chatFrame:GetID() .. "Tab"]
                if tab then
                    ApplyTabAlpha(tab)
                end
            end
        end)
    end

    if FCF_StartAlertFlash then
        hooksecurefunc("FCF_StartAlertFlash", function(chatFrame)
            if chatFrame and chatFrame.GetID then
                local tab = _G["ChatFrame" .. chatFrame:GetID() .. "Tab"]
                if tab then
                    ApplyTabAlpha(tab)
                end
            end
        end)
    end

    if FCF_StopAlertFlash then
        hooksecurefunc("FCF_StopAlertFlash", function(chatFrame)
            if chatFrame and chatFrame.GetID then
                local tab = _G["ChatFrame" .. chatFrame:GetID() .. "Tab"]
                if tab then
                    ApplyTabAlpha(tab)
                end
            end
        end)
    end

    if FCF_DockUpdate then
        hooksecurefunc("FCF_DockUpdate", function()
            ns.StyleAllTabs()
        end)
    end

    if FCFDock_UpdateTabs then
        hooksecurefunc("FCFDock_UpdateTabs", function()
            ApplyDockSpacing()
        end)
    end

    if FCF_OpenNewWindow then
        hooksecurefunc("FCF_OpenNewWindow", function()
            ns.StyleAllTabs()
        end)
    end

    if FCF_OpenTemporaryWindow then
        hooksecurefunc("FCF_OpenTemporaryWindow", function()
            ns.StyleAllTabs()
        end)
    end

    if FCF_Tab_OnClick then
        hooksecurefunc("FCF_Tab_OnClick", function()
            ns.StyleAllTabs()
        end)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("UPDATE_CHAT_WINDOWS")

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ChatTabsStylerDB = CopyDefaults(ChatTabsStylerDB, ns.DEFAULTS)
        ChatTabsStylerDB.addonEnabled = true
        SetupHooks()
        if ns.CreateOptionsPanel then
            ns.CreateOptionsPanel()
        end
    elseif event == "PLAYER_LOGIN" then
        print(L.LOADED_MSG)
        ns.UpdateHoverWatcher()
        if ns.AttachChatConfigButton then
            ns.AttachChatConfigButton()
        end
    elseif event == "PLAYER_ENTERING_WORLD" or event == "UPDATE_CHAT_WINDOWS" then
        ns.StyleAllTabs()
    end
end)
