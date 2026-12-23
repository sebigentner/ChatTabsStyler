local addonName, ns = ...
local L = ns.L

local controlsToRefresh = {}
local activeDropdownMenu = nil

local function CloseActiveDropdown()
    if activeDropdownMenu then
        activeDropdownMenu:Hide()
        activeDropdownMenu = nil
    end
end

local function OpenColorPicker(colorTable, onChange)
    local origR, origG, origB, origA = colorTable.r, colorTable.g, colorTable.b, colorTable.a or 1

    if ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow then
        local info = {
            r = origR,
            g = origG,
            b = origB,
            opacity = origA,
            hasOpacity = true,
            swatchFunc = function()
                local r, g, b = ColorPickerFrame:GetColorRGB()
                local a = ColorPickerFrame:GetColorAlpha()
                colorTable.r, colorTable.g, colorTable.b, colorTable.a = r, g, b, a
                onChange()
            end,
            opacityFunc = function()
                local r, g, b = ColorPickerFrame:GetColorRGB()
                local a = ColorPickerFrame:GetColorAlpha()
                colorTable.r, colorTable.g, colorTable.b, colorTable.a = r, g, b, a
                onChange()
            end,
            cancelFunc = function(prev)
                colorTable.r = prev.r or origR
                colorTable.g = prev.g or origG
                colorTable.b = prev.b or origB
                colorTable.a = prev.opacity or origA
                onChange()
            end,
        }
        ColorPickerFrame:SetupColorPickerAndShow(info)
    elseif ColorPickerFrame then
        ColorPickerFrame.hasOpacity = true
        ColorPickerFrame.opacity = 1 - origA
        ColorPickerFrame.previousValues = { origR, origG, origB, origA }
        ColorPickerFrame.func = function()
            local r, g, b = ColorPickerFrame:GetColorRGB()
            local a = 1 - (OpacitySliderFrame and OpacitySliderFrame:GetValue() or 0)
            colorTable.r, colorTable.g, colorTable.b, colorTable.a = r, g, b, a
            onChange()
        end
        ColorPickerFrame.opacityFunc = ColorPickerFrame.func
        ColorPickerFrame.cancelFunc = function(prev)
            colorTable.r, colorTable.g, colorTable.b, colorTable.a = prev[1], prev[2], prev[3], prev[4]
            onChange()
        end
        ColorPickerFrame:SetColorRGB(origR, origG, origB)
        ColorPickerFrame:Hide()
        ColorPickerFrame:Show()
    end
end

local function CreateDynamicButton(parent, text, onClick)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetText(text)
    local textWidth = btn:GetFontString():GetStringWidth() or 60
    btn:SetSize(math.max(88, textWidth + 24), 24)
    btn:SetScript("OnClick", function()
        CloseActiveDropdown()
        onClick()
    end)
    return btn
end

local function CreateSectionHeader(parent, text, x, y)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    label:SetText(text)
    label:SetTextColor(0.25, 0.78, 1.0)

    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(0.25, 0.78, 1.0, 0.28)
    line:SetHeight(1)
    line:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -4)
    line:SetPoint("RIGHT", parent, "RIGHT", -24, 0)
    return label
end

local function CreateCheckbox(parent, labelText, dbKey, x, y, onChange)
    local cb = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
    cb:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    local text = cb.Text or _G[cb:GetName() .. "Text"]
    if text then
        text:SetText(labelText)
        text:SetFontObject("GameFontHighlight")
    end
    cb:SetScript("OnClick", function(self)
        CloseActiveDropdown()
        ChatTabsStylerDB[dbKey] = self:GetChecked() and true or false
        if onChange then
            onChange()
        else
            ns.StyleAllTabs()
        end
        ns.RefreshOptionsUI()
    end)
    function cb:SetControlEnabled(enabled)
        if enabled then
            self:Enable()
            if text then text:SetTextColor(1, 1, 1) end
        else
            self:Disable()
            if text then text:SetTextColor(0.5, 0.5, 0.5) end
        end
    end
    table.insert(controlsToRefresh, function()
        cb:SetChecked(ChatTabsStylerDB[dbKey] == true)
    end)
    return cb
end

local sliderCounter = 0
local function CreateSlider(parent, labelText, dbKey, minVal, maxVal, step, isPercent, x, y, onChange)
    sliderCounter = sliderCounter + 1
    local slider = CreateFrame("Slider", "ChatTabsStylerSlider" .. sliderCounter, parent, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    slider:SetWidth(200)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)

    local low = _G[slider:GetName() .. "Low"]
    local high = _G[slider:GetName() .. "High"]
    local title = _G[slider:GetName() .. "Text"]
    if low then low:SetText(isPercent and (math.floor(minVal * 100) .. "%") or tostring(minVal)) end
    if high then high:SetText(isPercent and (math.floor(maxVal * 100) .. "%") or tostring(maxVal)) end

    local function UpdateTitle(val)
        if title then
            if isPercent then
                title:SetText(string.format("%s: %d%%", labelText, math.floor(val * 100 + 0.5)))
            elseif step < 1 then
                title:SetText(string.format("%s: %.1f", labelText, val))
            else
                title:SetText(string.format("%s: %d", labelText, math.floor(val + 0.5)))
            end
        end
    end

    slider:SetScript("OnValueChanged", function(self, value)
        local rounded
        if isPercent then
            rounded = math.floor(value * 100 + 0.5) / 100
        elseif step < 1 then
            rounded = math.floor(value / step + 0.5) * step
            rounded = math.floor(rounded * 10 + 0.5) / 10
        else
            rounded = math.floor(value / step + 0.5) * step
        end
        if ChatTabsStylerDB[dbKey] ~= rounded then
            ChatTabsStylerDB[dbKey] = rounded
            UpdateTitle(rounded)
            if onChange then
                onChange()
            else
                ns.StyleAllTabs()
            end
        else
            UpdateTitle(rounded)
        end
    end)

    function slider:SetControlEnabled(enabled)
        if enabled then
            self:Enable()
            self:SetAlpha(1)
            if title then title:SetTextColor(1, 0.82, 0) end
            if low then low:SetTextColor(1, 1, 1) end
            if high then high:SetTextColor(1, 1, 1) end
        else
            self:Disable()
            self:SetAlpha(0.45)
            if title then title:SetTextColor(0.5, 0.5, 0.5) end
            if low then low:SetTextColor(0.5, 0.5, 0.5) end
            if high then high:SetTextColor(0.5, 0.5, 0.5) end
        end
    end

    table.insert(controlsToRefresh, function()
        local val = ChatTabsStylerDB[dbKey] or minVal
        slider:SetValue(val)
        UpdateTitle(val)
    end)
    return slider
end

local function CreateColorSwatch(parent, labelText, dbKey, x, y)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(210, 24)
    holder:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local swatch = CreateFrame("Button", nil, holder, template)
    swatch:SetSize(22, 18)
    swatch:SetPoint("LEFT", holder, "LEFT", 0, 0)
    swatch:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    swatch:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)

    local label = holder:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", swatch, "RIGHT", 8, 0)
    label:SetText(labelText)

    local function RefreshSwatch()
        local c = ChatTabsStylerDB[dbKey]
        if c then
            swatch:SetBackdropColor(c.r, c.g, c.b, c.a or 1)
        end
    end

    swatch:SetScript("OnClick", function()
        CloseActiveDropdown()
        local c = ChatTabsStylerDB[dbKey]
        if not c then
            return
        end
        OpenColorPicker(c, function()
            RefreshSwatch()
            ns.StyleAllTabs()
        end)
    end)

    function holder:SetControlEnabled(enabled)
        if enabled then
            swatch:Enable()
            swatch:SetAlpha(1)
            label:SetTextColor(1, 1, 1)
        else
            swatch:Disable()
            swatch:SetAlpha(0.35)
            label:SetTextColor(0.5, 0.5, 0.5)
        end
    end

    table.insert(controlsToRefresh, RefreshSwatch)
    return holder
end

local function CreateDropdown(parent, labelText, dbKey, itemsOrProvider, x, y)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(210, 44)
    holder:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local label = holder:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
    label:SetText(labelText)

    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local btn = CreateFrame("Button", nil, holder, template)
    btn:SetSize(200, 24)
    btn:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -4)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    btn:SetBackdropColor(0.08, 0.09, 0.12, 0.95)
    btn:SetBackdropBorderColor(0.35, 0.38, 0.45, 0.9)

    local btnText = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    btnText:SetPoint("LEFT", btn, "LEFT", 8, 0)
    btnText:SetPoint("RIGHT", btn, "RIGHT", -20, 0)
    btnText:SetJustifyH("LEFT")

    local arrow = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    arrow:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
    arrow:SetText("v")

    local menu = CreateFrame("Frame", nil, btn, template)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
    menu:SetWidth(200)
    menu:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    menu:SetBackdropColor(0.07, 0.08, 0.11, 0.98)
    menu:SetBackdropBorderColor(0.35, 0.55, 0.85, 0.9)
    menu:Hide()

    local scroll = CreateFrame("ScrollFrame", nil, menu, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", menu, "TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -24, 4)

    local menuContent = CreateFrame("Frame", nil, scroll)
    menuContent:SetWidth(172)
    scroll:SetScrollChild(menuContent)

    local function GetItems()
        if type(itemsOrProvider) == "function" then
            return itemsOrProvider()
        end
        return itemsOrProvider
    end

    local function UpdateText()
        local items = GetItems()
        local current = ChatTabsStylerDB and ChatTabsStylerDB[dbKey]
        for _, item in ipairs(items) do
            if item.value == current then
                btnText:SetText(item.label)
                return
            end
        end
        btnText:SetText((current and tostring(current)) or (items[1] and items[1].label) or "")
    end

    local rowPool = {}
    local function RebuildMenu()
        local items = GetItems()
        for _, r in ipairs(rowPool) do
            r:Hide()
        end
        local totalH = math.max(1, #items) * 22
        menuContent:SetHeight(totalH)
        local visibleH = math.min(220, totalH + 8)
        menu:SetHeight(visibleH)

        if totalH + 8 <= 220 then
            scroll:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -4, 4)
            if scroll.ScrollBar then scroll.ScrollBar:Hide() end
            menuContent:SetWidth(192)
        else
            scroll:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -24, 4)
            if scroll.ScrollBar then scroll.ScrollBar:Show() end
            menuContent:SetWidth(172)
        end

        for idx, item in ipairs(items) do
            local row = rowPool[idx]
            if not row then
                row = CreateFrame("Button", nil, menuContent)
                row:SetHeight(20)
                local hl = row:CreateTexture(nil, "HIGHLIGHT")
                hl:SetAllPoints()
                hl:SetColorTexture(0.25, 0.55, 0.85, 0.35)
                row.text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
                row.text:SetPoint("RIGHT", row, "RIGHT", -4, 0)
                row.text:SetJustifyH("LEFT")
                rowPool[idx] = row
            end
            row:SetWidth(menuContent:GetWidth())
            row:SetPoint("TOPLEFT", menuContent, "TOPLEFT", 0, -(idx - 1) * 22)
            row.text:SetText(item.label)
            row:SetScript("OnClick", function()
                ChatTabsStylerDB[dbKey] = item.value
                UpdateText()
                menu:Hide()
                activeDropdownMenu = nil
                ns.StyleAllTabs()
                ns.RefreshOptionsUI()
            end)
            row:Show()
        end
    end

    btn:SetScript("OnClick", function()
        if menu:IsShown() then
            menu:Hide()
            activeDropdownMenu = nil
        else
            CloseActiveDropdown()
            RebuildMenu()
            menu:Show()
            activeDropdownMenu = menu
        end
    end)

    table.insert(controlsToRefresh, UpdateText)
    return holder
end

function ns.RefreshOptionsUI()
    for _, refreshFn in ipairs(controlsToRefresh) do
        refreshFn()
    end
end

function ns.CreateOptionsPanel()
    if ns.optionsPanel then
        return
    end

    local panel = CreateFrame("Frame", "ChatTabsStylerOptionsPanel")
    panel.name = L.ADDON_NAME
    ns.optionsPanel = panel

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(L.ADDON_NAME)

    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    subtitle:SetText(L.SUBTITLE)

    local tabBar = CreateFrame("Frame", nil, panel)
    tabBar:SetPoint("TOPLEFT", subtitle, "BOTTOMLEFT", 0, -10)
    tabBar:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -16, -54)
    tabBar:SetHeight(26)

    local tabBarLine = panel:CreateTexture(nil, "ARTWORK")
    tabBarLine:SetColorTexture(0.75, 0.58, 0.22, 0.55)
    tabBarLine:SetHeight(1)
    tabBarLine:SetPoint("TOPLEFT", tabBar, "BOTTOMLEFT", 0, -1)
    tabBarLine:SetPoint("TOPRIGHT", tabBar, "BOTTOMRIGHT", 0, -1)

    local scrollFrame = CreateFrame("ScrollFrame", "ChatTabsStylerOptionsScrollFrame", panel, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", tabBar, "BOTTOMLEFT", 0, -10)
    scrollFrame:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -32, 16)

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(560, 520)
    scrollFrame:SetScrollChild(content)

    local pages = {}
    local tabButtons = {}
    local pageHeights = { 460, 320, 420, 260 }
    local activeTabIndex = 1

    local function SelectTab(idx)
        CloseActiveDropdown()
        activeTabIndex = idx
        for i, p in ipairs(pages) do
            if i == idx then
                p:Show()
            else
                p:Hide()
            end
        end
        for i, tb in ipairs(tabButtons) do
            if i == idx then
                tb.accent:Show()
                tb:SetBackdropColor(0.20, 0.15, 0.10, 0.98)
                tb:SetBackdropBorderColor(0.95, 0.76, 0.24, 1.0)
                tb.label:SetTextColor(1.0, 0.88, 0.35)
                tb:SetHeight(28)
            else
                tb.accent:Hide()
                tb:SetBackdropColor(0.08, 0.07, 0.06, 0.85)
                tb:SetBackdropBorderColor(0.45, 0.38, 0.26, 0.85)
                tb.label:SetTextColor(0.76, 0.68, 0.54)
                tb:SetHeight(24)
            end
        end
        scrollFrame:SetVerticalScroll(0)
        content:SetHeight(pageHeights[idx] or 420)
    end

    local tabDefs = {
        L.TAB_PRESETS_LOOK,
        L.TAB_SPACING,
        L.TAB_FONT_COLORS,
        L.TAB_BEHAVIOR,
    }
    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    local tx = 0
    for i, labelText in ipairs(tabDefs) do
        local tb = CreateFrame("Button", nil, tabBar, template)
        tb:SetBackdrop({
            bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 10,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        tb.label = tb:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        tb.label:SetPoint("CENTER", tb, "CENTER", 0, 0)
        tb.label:SetText(labelText)
        local tw = tb.label:GetStringWidth() or 80
        tb:SetSize(math.max(106, tw + 28), 26)
        tb:SetPoint("BOTTOMLEFT", tabBar, "BOTTOMLEFT", tx, -1)
        tx = tx + tb:GetWidth() + 4

        tb.accent = tb:CreateTexture(nil, "OVERLAY")
        tb.accent:SetColorTexture(1.0, 0.82, 0.0, 0.95)
        tb.accent:SetHeight(2)
        tb.accent:SetPoint("BOTTOMLEFT", tb, "BOTTOMLEFT", 4, 2)
        tb.accent:SetPoint("BOTTOMRIGHT", tb, "BOTTOMRIGHT", -4, 2)

        tb:SetScript("OnEnter", function(self)
            if activeTabIndex ~= i then
                self:SetBackdropBorderColor(0.82, 0.65, 0.25, 0.95)
                self.label:SetTextColor(1.0, 0.94, 0.72)
            end
        end)
        tb:SetScript("OnLeave", function(self)
            if activeTabIndex ~= i then
                self:SetBackdropBorderColor(0.45, 0.38, 0.26, 0.85)
                self.label:SetTextColor(0.76, 0.68, 0.54)
            end
        end)
        tb:SetScript("OnClick", function()
            SelectTab(i)
        end)
        tabButtons[i] = tb

        local page = CreateFrame("Frame", nil, content)
        page:SetAllPoints(content)
        page:Hide()
        pages[i] = page
    end

    -- =========================================================================
    -- TAB 1: Presets & Look
    -- =========================================================================
    local p1 = pages[1]
    local y = -4

    CreateSectionHeader(p1, L.SECTION_PRESETS, 0, y)
    y = y - 28

    local presetDefs = {
        { key = "MODERN_FLAT", label = L.PRESET_MODERN_FLAT },
        { key = "MINIMAL", label = L.PRESET_MINIMAL },
        { key = "GLASS", label = L.PRESET_GLASS },
        { key = "CLASS", label = L.PRESET_CLASS },
        { key = "SHADOW", label = L.PRESET_SHADOW },
    }
    local px = 0
    for _, p in ipairs(presetDefs) do
        local b = CreateDynamicButton(p1, p.label, function()
            ns.ApplyPreset(p.key)
            ns.RefreshOptionsUI()
        end)
        if px + b:GetWidth() > 540 then
            px = 0
            y = y - 30
        end
        b:SetPoint("TOPLEFT", p1, "TOPLEFT", px, y)
        px = px + b:GetWidth() + 8
    end
    local builtInEndX = px
    local builtInEndY = y

    local customGridButtons = {}
    local belowPresets = CreateFrame("Frame", nil, p1)
    belowPresets:SetSize(560, 320)
    local belowPresetsHeight = 0

    local function LayoutCustomPresetGrid(names, onSelect)
        for _, cb in ipairs(customGridButtons) do
            cb:Hide()
        end
        local cx = builtInEndX
        local cy = builtInEndY
        for idx, pname in ipairs(names) do
            local cb = customGridButtons[idx]
            if not cb then
                cb = CreateDynamicButton(p1, pname, function() end)
                customGridButtons[idx] = cb
            else
                cb:SetText(pname)
                local tw = cb:GetFontString():GetStringWidth() or 60
                cb:SetSize(math.max(88, tw + 24), 24)
            end
            cb:SetScript("OnClick", function()
                onSelect(pname)
            end)
            if cx + cb:GetWidth() > 540 then
                cx = 0
                cy = cy - 30
            end
            cb:ClearAllPoints()
            cb:SetPoint("TOPLEFT", p1, "TOPLEFT", cx, cy)
            cb:Show()
            cx = cx + cb:GetWidth() + 8
        end
        local gridBottomY = cy - 34
        belowPresets:ClearAllPoints()
        belowPresets:SetPoint("TOPLEFT", p1, "TOPLEFT", 0, gridBottomY)
        pageHeights[1] = math.abs(gridBottomY) + belowPresetsHeight + 20
        if activeTabIndex == 1 then
            content:SetHeight(pageHeights[1])
        end
    end

    y = 0

    -- Custom Presets: Name input + Save/Update + Delete
    local nameLabel = belowPresets:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    nameLabel:SetPoint("TOPLEFT", belowPresets, "TOPLEFT", 0, y)
    nameLabel:SetText(L.CUSTOM_PRESET_NAME)

    local presetInput = CreateFrame("EditBox", nil, belowPresets, "InputBoxTemplate")
    presetInput:SetSize(180, 22)
    presetInput:SetPoint("TOPLEFT", nameLabel, "BOTTOMLEFT", 6, -4)
    presetInput:SetAutoFocus(false)
    presetInput:SetMaxLetters(40)

    local saveBtn = CreateDynamicButton(belowPresets, L.SAVE_UPDATE_PRESET, function()
        local name = presetInput:GetText()
        if ns.SaveCustomPreset(name) then
            presetInput:ClearFocus()
            ns.RefreshOptionsUI()
        end
    end)
    saveBtn:SetPoint("LEFT", presetInput, "RIGHT", 8, 0)

    presetInput:SetScript("OnEnterPressed", function(self)
        if ns.SaveCustomPreset(self:GetText()) then
            self:ClearFocus()
            ns.RefreshOptionsUI()
        end
    end)

    local function RefreshCustomPresetUI()
        local presets = ChatTabsStylerDB and ChatTabsStylerDB.customPresets or {}
        local names = {}
        for k in pairs(presets) do
            table.insert(names, k)
        end
        table.sort(names)

        local selected = ChatTabsStylerDB and ChatTabsStylerDB.selectedCustomPreset
        if selected and presets[selected] and not presetInput:HasFocus() then
            presetInput:SetText(selected)
        end

        LayoutCustomPresetGrid(names, function(pname)
            ns.ApplyCustomPreset(pname)
            presetInput:SetText(pname)
            ns.RefreshOptionsUI()
        end)
    end

    local deleteBtn = CreateDynamicButton(belowPresets, L.DELETE_PRESET, function()
        local target = (ChatTabsStylerDB and ChatTabsStylerDB.selectedCustomPreset) or strtrim(presetInput:GetText() or "")
        if target ~= "" then
            ns.DeleteCustomPreset(target)
            presetInput:SetText("")
            RefreshCustomPresetUI()
        end
    end)
    deleteBtn:SetPoint("LEFT", saveBtn, "RIGHT", 8, 0)

    table.insert(controlsToRefresh, RefreshCustomPresetUI)

    y = y - 52

    -- Appearance
    CreateSectionHeader(belowPresets, L.SECTION_APPEARANCE, 0, y)
    y = y - 26
    local cbUseCustom = CreateCheckbox(belowPresets, L.USE_CUSTOM_STYLE, "useCustomStyle", 0, y)
    local cbShowBorder = CreateCheckbox(belowPresets, L.SHOW_BORDER, "showBorder", 250, y)
    y = y - 28
    local cbShowBg = CreateCheckbox(belowPresets, L.SHOW_BACKGROUND, "showBackground", 0, y)
    local cbTabShadow = CreateCheckbox(belowPresets, L.SHOW_TAB_SHADOW, "tabShadow", 250, y)
    y = y - 34

    CreateDropdown(belowPresets, L.CORNER_STYLE, "cornerStyle", {
        { value = "SHARP", label = L.SHAPE_SHARP },
        { value = "SOFT", label = L.SHAPE_SOFT },
    }, 0, y)
    local slBorderSize = CreateSlider(belowPresets, L.BORDER_SIZE, "borderSize", 1, 4, 1, false, 250, y - 14)
    y = y - 58

    -- Indicator
    CreateSectionHeader(belowPresets, L.SECTION_INDICATOR, 0, y)
    y = y - 26
    CreateDropdown(belowPresets, L.INDICATOR_STYLE, "indicatorStyle", {
        { value = "BOTTOM", label = L.INDICATOR_BOTTOM },
        { value = "TOP", label = L.INDICATOR_TOP },
        { value = "NONE", label = L.INDICATOR_NONE },
    }, 0, y)
    local slIndicatorHeight = CreateSlider(belowPresets, L.INDICATOR_HEIGHT, "indicatorHeight", 1, 6, 1, false, 250, y - 14)
    y = y - 54
    local cbUseClassAccent = CreateCheckbox(belowPresets, L.USE_CLASS_ACCENT, "useClassAccent", 0, y)
    y = y - 30

    belowPresetsHeight = math.abs(y) + 16
    belowPresets:SetHeight(belowPresetsHeight)

    -- =========================================================================
    -- TAB 2: Spacing & Size
    -- =========================================================================
    local p2 = pages[2]
    local y2 = -4

    CreateSectionHeader(p2, L.SECTION_SPACING, 0, y2)
    y2 = y2 - 34
    local slTabHeight = CreateSlider(p2, L.TAB_HEIGHT, "tabHeight", 16, 40, 1, false, 0, y2)
    local slTabMinWidth = CreateSlider(p2, L.TAB_MIN_WIDTH, "tabMinWidth", 24, 140, 2, false, 250, y2)
    y2 = y2 - 48
    local slTabSpacing = CreateSlider(p2, L.TAB_SPACING, "tabSpacing", -4, 20, 1, false, 0, y2)
    local slTextOffsetY = CreateSlider(p2, L.TEXT_OFFSET_Y, "textOffsetY", -8, 8, 1, false, 250, y2)
    y2 = y2 - 48
    local slPadLeft = CreateSlider(p2, L.PADDING_LEFT, "paddingLeft", 0, 30, 1, false, 0, y2)
    local slPadRight = CreateSlider(p2, L.PADDING_RIGHT, "paddingRight", 0, 30, 1, false, 250, y2)
    y2 = y2 - 48
    local slMarginTop = CreateSlider(p2, L.MARGIN_TOP, "marginTop", 0, 12, 1, false, 0, y2)
    local slMarginBottom = CreateSlider(p2, L.MARGIN_BOTTOM, "marginBottom", 0, 12, 1, false, 250, y2)
    y2 = y2 - 48
    local slMarginLeft = CreateSlider(p2, L.MARGIN_LEFT, "marginLeft", 0, 12, 1, false, 0, y2)
    local slMarginRight = CreateSlider(p2, L.MARGIN_RIGHT, "marginRight", 0, 12, 1, false, 250, y2)
    y2 = y2 - 40
    pageHeights[2] = math.abs(y2) + 20

    -- =========================================================================
    -- TAB 3: Font & Colors
    -- =========================================================================
    local p3 = pages[3]
    local y3 = -4

    CreateSectionHeader(p3, L.SECTION_FONT, 0, y3)
    y3 = y3 - 26
    CreateDropdown(p3, L.FONT_FACE, "fontKey", function()
        local items = {}
        for _, f in ipairs(ns.GetAvailableFonts()) do
            table.insert(items, { value = f.key, label = f.name })
        end
        return items
    end, 0, y3)
    CreateDropdown(p3, L.FONT_OUTLINE, "fontOutline", {
        { value = "", label = L.OUTLINE_NONE },
        { value = "OUTLINE", label = L.OUTLINE_THIN },
        { value = "THICKOUTLINE", label = L.OUTLINE_THICK },
    }, 250, y3)
    y3 = y3 - 58

    CreateSlider(p3, L.FONT_SIZE, "fontSize", 8, 22, 1, false, 0, y3 - 10)
    CreateCheckbox(p3, L.FONT_SHADOW, "fontShadow", 250, y3 - 6)
    y3 = y3 - 48

    local alignLabel = p3:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    alignLabel:SetPoint("TOPLEFT", p3, "TOPLEFT", 0, y3)
    alignLabel:SetText(L.TEXT_ALIGN)

    local alignButtons = {}
    local alignDefs = {
        { value = "LEFT", label = L.ALIGN_LEFT },
        { value = "CENTER", label = L.ALIGN_CENTER },
        { value = "RIGHT", label = L.ALIGN_RIGHT },
    }
    local function RefreshAlignButtons()
        local current = (ChatTabsStylerDB and ChatTabsStylerDB.textAlign) or "CENTER"
        for _, item in ipairs(alignButtons) do
            if item.value == current then
                item.btn:Disable()
            else
                item.btn:Enable()
            end
        end
    end

    local ax = 0
    for _, ad in ipairs(alignDefs) do
        local ab = CreateDynamicButton(p3, ad.label, function()
            ChatTabsStylerDB.textAlign = ad.value
            RefreshAlignButtons()
            ns.StyleAllTabs()
        end)
        ab:SetPoint("TOPLEFT", alignLabel, "BOTTOMLEFT", ax, -4)
        ax = ax + ab:GetWidth() + 6
        table.insert(alignButtons, { value = ad.value, btn = ab })
    end
    table.insert(controlsToRefresh, RefreshAlignButtons)

    y3 = y3 - 50

    CreateSectionHeader(p3, L.SECTION_COLORS, 0, y3)
    y3 = y3 - 28
    local swActiveBg = CreateColorSwatch(p3, L.COLOR_ACTIVE_BG, "activeBgColor", 0, y3)
    local swActiveText = CreateColorSwatch(p3, L.COLOR_ACTIVE_TEXT, "activeTextColor", 250, y3)
    y3 = y3 - 28
    local swInactiveBg = CreateColorSwatch(p3, L.COLOR_INACTIVE_BG, "inactiveBgColor", 0, y3)
    local swInactiveText = CreateColorSwatch(p3, L.COLOR_INACTIVE_TEXT, "inactiveTextColor", 250, y3)
    y3 = y3 - 28
    local swHoverBg = CreateColorSwatch(p3, L.COLOR_HOVER_BG, "hoverBgColor", 0, y3)
    local swHoverText = CreateColorSwatch(p3, L.COLOR_HOVER_TEXT, "hoverTextColor", 250, y3)
    y3 = y3 - 28
    local swActiveBorder = CreateColorSwatch(p3, L.COLOR_ACTIVE_BORDER, "activeBorderColor", 0, y3)
    local swIndicator = CreateColorSwatch(p3, L.COLOR_INDICATOR, "indicatorColor", 250, y3)
    y3 = y3 - 28
    local swInactiveBorder = CreateColorSwatch(p3, L.COLOR_INACTIVE_BORDER, "inactiveBorderColor", 0, y3)
    local cbUseClassText = CreateCheckbox(p3, L.USE_CLASS_TEXT, "useClassText", 250, y3)
    y3 = y3 - 34
    pageHeights[3] = math.abs(y3) + 20

    -- =========================================================================
    -- TAB 4: Behavior & Fade
    -- =========================================================================
    local p4 = pages[4]
    local y4 = -4

    local slActiveAlpha, slInactiveAlpha, cbHoverOnly, cbHideGlow, slFadeDelay, cbChatFade, slChatFadeTime

    CreateSectionHeader(p4, L.SECTION_BEHAVIOR, 0, y4)
    y4 = y4 - 34
    slActiveAlpha = CreateSlider(p4, L.ACTIVE_ALPHA, "activeAlpha", 0.1, 1.0, 0.05, true, 0, y4)
    slInactiveAlpha = CreateSlider(p4, L.INACTIVE_ALPHA, "inactiveAlpha", 0.0, 1.0, 0.05, true, 250, y4)
    y4 = y4 - 48
    cbHoverOnly = CreateCheckbox(p4, L.HOVER_ONLY, "hoverOnly", 0, y4, function()
        ns.UpdateHoverWatcher()
    end)
    cbHideGlow = CreateCheckbox(p4, L.HIDE_GLOW, "hideGlow", 250, y4)
    y4 = y4 - 34
    slFadeDelay = CreateSlider(p4, L.FADE_OUT_DELAY, "fadeOutDelay", 0.0, 10.0, 0.5, false, 0, y4 - 10)
    cbChatFade = CreateCheckbox(p4, L.CHAT_FADE_ENABLED, "chatFadeEnabled", 250, y4 - 4, function()
        ns.ApplyChatFadeSettings()
    end)
    y4 = y4 - 54
    slChatFadeTime = CreateSlider(p4, L.CHAT_FADE_TIME, "chatFadeTime", 5, 300, 5, false, 0, y4, function()
        ns.ApplyChatFadeSettings()
    end)
    y4 = y4 - 34
    pageHeights[4] = math.abs(y4) + 20

    table.insert(controlsToRefresh, function()
        local db = ChatTabsStylerDB
        if not db then return end
        local custom = db.useCustomStyle ~= false
        local borderOn = custom and (db.showBorder == true)
        local bgOn = custom and (db.showBackground ~= false)
        local indOn = custom and (db.indicatorStyle ~= "NONE")

        cbUseCustom:SetControlEnabled(true)

        cbShowBorder:SetControlEnabled(custom)
        cbShowBg:SetControlEnabled(custom)
        cbTabShadow:SetControlEnabled(custom)
        slBorderSize:SetControlEnabled(borderOn)

        slTabHeight:SetControlEnabled(custom)
        slTabMinWidth:SetControlEnabled(custom)
        slTabSpacing:SetControlEnabled(custom)
        slTextOffsetY:SetControlEnabled(custom)
        slPadLeft:SetControlEnabled(custom)
        slPadRight:SetControlEnabled(custom)
        slMarginTop:SetControlEnabled(custom)
        slMarginBottom:SetControlEnabled(custom)
        slMarginLeft:SetControlEnabled(custom)
        slMarginRight:SetControlEnabled(custom)

        slIndicatorHeight:SetControlEnabled(indOn)
        cbUseClassAccent:SetControlEnabled(indOn)
        swIndicator:SetControlEnabled(indOn and not db.useClassAccent)

        swActiveBg:SetControlEnabled(bgOn)
        swInactiveBg:SetControlEnabled(bgOn)
        swHoverBg:SetControlEnabled(bgOn)

        swActiveBorder:SetControlEnabled(borderOn)
        swInactiveBorder:SetControlEnabled(borderOn)

        swActiveText:SetControlEnabled(custom and not db.useClassText)
        swInactiveText:SetControlEnabled(custom)
        swHoverText:SetControlEnabled(custom)
        cbUseClassText:SetControlEnabled(custom)

        slActiveAlpha:SetControlEnabled(true)
        slInactiveAlpha:SetControlEnabled(true)
        cbHoverOnly:SetControlEnabled(true)
        cbHideGlow:SetControlEnabled(true)
        slFadeDelay:SetControlEnabled(db.hoverOnly == true)
        cbChatFade:SetControlEnabled(true)
        slChatFadeTime:SetControlEnabled(db.chatFadeEnabled ~= false)
    end)

    LayoutCustomPresetGrid({}, function() end)
    SelectTab(1)

    panel:SetScript("OnShow", function()
        ns.RefreshOptionsUI()
    end)
    panel:SetScript("OnHide", CloseActiveDropdown)

    -- Register in Blizzard Settings (16001+) with fallback to legacy InterfaceOptions
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, L.ADDON_NAME)
        Settings.RegisterAddOnCategory(category)
        ns.settingsCategory = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end

    ns.AttachChatConfigButton()
end

function ns.AttachChatConfigButton()
    if ns.chatConfigBtn then
        return
    end
    if not ChatConfigFrame then
        return
    end

    local parent = ChatConfigChatSettings or ChatConfigFrame
    local btn = CreateDynamicButton(parent, L.OPEN_SETTINGS_BTN, function()
        if HideUIPanel and ChatConfigFrame:IsShown() then
            HideUIPanel(ChatConfigFrame)
        elseif ChatConfigFrame:IsShown() then
            ChatConfigFrame:Hide()
        end
        ns.OpenOptions()
    end)

    btn:SetPoint("TOPRIGHT", ChatConfigFrame, "TOPRIGHT", -18, -30)

    ns.chatConfigBtn = btn
end

function ns.OpenOptions()
    if Settings and Settings.OpenToCategory and ns.settingsCategory then
        Settings.OpenToCategory(ns.settingsCategory:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory and ns.optionsPanel then
        InterfaceOptionsFrame_OpenToCategory(ns.optionsPanel)
        InterfaceOptionsFrame_OpenToCategory(ns.optionsPanel)
    end
end

SLASH_CHATTABSSTYLER1 = "/cts"
SLASH_CHATTABSSTYLER2 = "/chattabsstyler"
SlashCmdList["CHATTABSSTYLER"] = function(msg)
    local cmd = strtrim((msg or ""):lower())
    if cmd == "reset" then
        ns.ResetToDefaults()
        if ns.optionsPanel and ns.optionsPanel:IsShown() then
            ns.RefreshOptionsUI()
        end
    else
        ns.OpenOptions()
    end
end
