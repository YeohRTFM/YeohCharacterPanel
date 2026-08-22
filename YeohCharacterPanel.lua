-- Liste des emplacements d'équipement à scanner
local slots = {
    "HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "WristSlot",
    "HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot",
    "Trinket0Slot", "Trinket1Slot", "MainHandSlot", "SecondaryHandSlot"
}

-- Fonction principale de mise à jour des niveaux d'objet
local function UpdateItemLevels()
    -- Ne rien exécuter si la fiche de personnage n'est pas ouverte
    if not CharacterFrame or not CharacterFrame:IsShown() then return end

    for _, slotName in ipairs(slots) do
        local slotID, _ = GetInventorySlotInfo(slotName)
        local slotFrame = _G["Character" .. slotName]

        if slotFrame then
            -- Création du composant texte si pas encore créé
            if not slotFrame.ItemLevelText then
                slotFrame.ItemLevelText = slotFrame:CreateFontString(nil, "OVERLAY")
                -- Police standard avec contour (OUTLINE) pour une lisibilité maximale
                slotFrame.ItemLevelText:SetFont("Fonts\\FRIZQT__.TTF", 12, "OUTLINE")
                -- Positionnement : bas à droite avec un décalage léger de 2 pixels
                slotFrame.ItemLevelText:SetPoint("BOTTOMRIGHT", slotFrame, "BOTTOMRIGHT", -2, 2)
            end

            -- Récupération de l'objet équipé
            local itemLink = GetInventoryItemLink("player", slotID)
            if itemLink then
                local currentItemLevel = C_Item.GetDetailedItemLevelInfo(itemLink)
                local _, _, quality = C_Item.GetItemInfo(itemLink)

                if currentItemLevel and quality then
                    -- Récupération des couleurs RVB associées à la rareté (Vert, Bleu, Épique, Légendaire...)
                    local r, g, b = C_Item.GetItemQualityColor(quality)
                    slotFrame.ItemLevelText:SetText(currentItemLevel)
                    slotFrame.ItemLevelText:SetTextColor(r, g, b)
                    slotFrame.ItemLevelText:Show()
                else
                    slotFrame.ItemLevelText:Hide()
                end
            else
                -- Cache le texte si le slot est vide
                slotFrame.ItemLevelText:Hide()
            end
        end
    end
end

-- Création du gestionnaire d'événements
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", UpdateItemLevels)

-- Hook pour recalculer à chaque ouverture de la fiche de personnage (C)
if CharacterFrame then
    CharacterFrame:HookScript("OnShow", UpdateItemLevels)
end
