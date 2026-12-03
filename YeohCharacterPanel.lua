-- Liste des emplacements d'équipement à scanner
local slots = {
    "HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "WristSlot",
    "HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot",
    "Trinket0Slot", "Trinket1Slot", "MainHandSlot", "SecondaryHandSlot"
}

-- Extrait les composantes RGB quelle que soit la signature retournée par l'API
local function GetQualityRGB(quality)
    if not quality then
        return 1, 1, 1
    end

    if C_Item and C_Item.GetItemQualityColor then
        local color = C_Item.GetItemQualityColor(quality)
        if type(color) == "table" then
            if color.GetRGB then
                return color:GetRGB()
            elseif color.r and color.g and color.b then
                return color.r, color.g, color.b
            end
        elseif type(color) == "number" then
            -- Cas où l'API retourne directement r, g, b, hex
            local r, g, b = C_Item.GetItemQualityColor(quality)
            if r and g and b then
                return r, g, b
            end
        end
    end

    if GetItemQualityColor then
        local r, g, b = GetItemQualityColor(quality)
        if r and g and b then
            return r, g, b
        end
    end

    return 1, 1, 1
end

-- Récupère le niveau d'objet détaillé de manière compatible
local function GetDetailedIlvl(itemLink)
    if C_Item and C_Item.GetDetailedItemLevelInfo then
        return C_Item.GetDetailedItemLevelInfo(itemLink)
    elseif GetDetailedItemLevelInfo then
        return GetDetailedItemLevelInfo(itemLink)
    end
    return nil
end

-- Récupère la rareté de l'objet de manière compatible
local function GetItemRarity(itemLink)
    if C_Item and C_Item.GetItemQualityByID then
        local quality = C_Item.GetItemQualityByID(itemLink)
        if quality then
            return quality
        end
    end

    if C_Item and C_Item.GetItemInfo then
        local _, _, quality = C_Item.GetItemInfo(itemLink)
        return quality
    elseif GetItemInfo then
        local _, _, quality = GetItemInfo(itemLink)
        return quality
    end

    return nil
end

-- Fonction principale de mise à jour des niveaux d'objet
local function UpdateItemLevels()
    if not CharacterFrame or not CharacterFrame:IsShown() then
        return
    end

    local needsRetry = false

    for _, slotName in ipairs(slots) do
        local slotID = GetInventorySlotInfo(slotName)
        local slotFrame = slotID and _G["Character" .. slotName]

        if slotFrame then
            local itemLink = GetInventoryItemLink("player", slotID)

            if itemLink then
                if not slotFrame.ItemLevelText then
                    slotFrame.ItemLevelText = slotFrame:CreateFontString(nil, "OVERLAY")
                    slotFrame.ItemLevelText:SetFont("Fonts\\FRIZQT__.TTF", 12, "OUTLINE")
                    slotFrame.ItemLevelText:SetPoint("BOTTOMRIGHT", slotFrame, "BOTTOMRIGHT", -2, 2)
                end

                local currentItemLevel = GetDetailedIlvl(itemLink)
                local quality = GetItemRarity(itemLink)

                if not currentItemLevel or not quality then
                    needsRetry = true
                    if C_Item and C_Item.RequestLoadItemDataByID then
                        local itemID = C_Item.GetItemInfoInstant and C_Item.GetItemInfoInstant(itemLink)
                        if itemID then
                            C_Item.RequestLoadItemDataByID(itemID)
                        end
                    end
                end

                if currentItemLevel then
                    local r, g, b = GetQualityRGB(quality)
                    slotFrame.ItemLevelText:SetText(currentItemLevel)
                    slotFrame.ItemLevelText:SetTextColor(r, g, b)
                    slotFrame.ItemLevelText:Show()
                else
                    slotFrame.ItemLevelText:Hide()
                end
            elseif slotFrame.ItemLevelText then
                slotFrame.ItemLevelText:Hide()
            end
        end
    end

    return needsRetry
end

-- Branche le hook OnShow dès que CharacterFrame est disponible
local isCharacterHooked = false
local function HookCharacterFrame()
    if not isCharacterHooked and CharacterFrame then
        CharacterFrame:HookScript("OnShow", UpdateItemLevels)
        isCharacterHooked = true
    end
end

-- Gestionnaire d'événements
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
frame:RegisterEvent("GET_ITEM_INFO_RECEIVED")

frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == "Blizzard_CharacterUI" or arg1 == "YeohCharacterPanel" then
            HookCharacterFrame()
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        HookCharacterFrame()
        UpdateItemLevels()
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        UpdateItemLevels()
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        if CharacterFrame and CharacterFrame:IsShown() then
            UpdateItemLevels()
        end
    end
end)

HookCharacterFrame()
