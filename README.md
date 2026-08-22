# YeohCharacterPanel

**YeohCharacterPanel** est un addon ultra-léger pour World of Warcraft (Retail) qui améliore l'interface standard du personnage (`C`) en y affichant le niveau d'objet (ilvl) et la rareté sur chaque emplacement d'équipement.

---

## 🌟 Fonctionnalités

- **Affichage dynamique de l'ilvl :** Affiche le niveau précis de chaque objet directement sur l'icône de l'emplacement.
- **Coloration par rareté :** Applique la couleur officielle associée à la qualité de l'objet (Inhabituel, Rare, Épique, Légendaire, etc.).
- **Intégration transparente :** S'aligne parfaitement sur l'interface de base de World of Warcraft.
- **Zéro impact d'optimisation :** Aucun framework lourd (Pas d'Ace3, pas de LibStub). L'addon ne s'exécute que lors des événements nécessaires (ouverture de la fiche, changement d'équipement).

---

## 💻 Installation

1. Téléchargez la dernière version ou clonez ce projet.
2. Placez le dossier `YeohCharacterPanel` dans votre répertoire d'addons :
   ```text
   World of Warcraft\_retail_\Interface\AddOns\

---

### 🛠️ Documentation Technique & Guide de Maintenabilité

#### 1. Analyse du code actuel
Votre script d'origine est **propre et efficace**. Il applique les bonnes pratiques fondamentales :
- **Optimisation événementielle :** Utilisation des événements `PLAYER_EQUIPMENT_CHANGED` et `PLAYER_ENTERING_WORLD` associés à un hook `OnShow` sur la fiche de personnage (`CharacterFrame`).
- **Création paresseuse (*Lazy Instantiation*) :** Les composants texte `FontString` ne sont créés qu'une seule fois par emplacement au moment du besoin.

#### 2. Points d'attention pour les futures mises à jour WoW
- **Requêtes d'informations asynchrones (`GET_ITEM_INFO_RECEIVED`) :** Lors de la première connexion ou après un changement d'équipement, les données de l'objet peuvent ne pas être chargées dans le cache client local. Si `C_Item.GetItemInfo` renvoie `nil`, le niveau ne s'affiche pas. Écouter l'événement `GET_ITEM_INFO_RECEIVED` permet de résoudre ce souci.
- **Modularité des configurations :** Déporter les valeurs fixes (taille de police, décalage X/Y, type d'ancrage) dans une table de configuration `CONFIG` rend la maintenance ou la personnalisation visuelle beaucoup plus simple.

---

### 🚀 Code Lua Révisé & Amélioré (`YeohCharacterPanel.lua`)

Voici une version nettoyée et restructurée de votre fichier Lua. Elle introduit une table de configuration, l'événement de gestion du cache serveur, ainsi qu'un namespace propre :

```lua
-- Namespace local de l'addon
local addonName, ns = ...

-- Table de configuration centralisée pour faciliter la maintenance visuelle
local CONFIG = {
    FONT_PATH = "Fonts\\FRIZQT__.TTF",
    FONT_SIZE = 12,
    FONT_FLAG = "OUTLINE",
    OFFSET_X = -2,
    OFFSET_Y = 2,
    POINT = "BOTTOMRIGHT",
}

-- Liste des emplacements d'équipement à scanner
local SLOTS = {
    "HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "WristSlot",
    "HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot",
    "Trinket0Slot", "Trinket1Slot", "MainHandSlot", "SecondaryHandSlot"
}

--- Récupère ou crée le composant FontString d'un slot d'équipement
-- @param slotFrame table Le frame de l'emplacement (ex: CharacterHeadSlot)
-- @return table Le FontString d'affichage du niveau d'objet
local function GetOrCreateItemLevelText(slotFrame)
    if not slotFrame.ItemLevelText then
        slotFrame.ItemLevelText = slotFrame:CreateFontString(nil, "OVERLAY")
        slotFrame.ItemLevelText:SetFont(CONFIG.FONT_PATH, CONFIG.FONT_SIZE, CONFIG.FONT_FLAG)
        slotFrame.ItemLevelText:SetPoint(CONFIG.POINT, slotFrame, CONFIG.POINT, CONFIG.OFFSET_X, CONFIG.OFFSET_Y)
    end
    return slotFrame.ItemLevelText
end

--- Fonction principale de mise à jour des niveaux d'objet
local function UpdateItemLevels()
    -- Ne rien exécuter si la fiche de personnage n'est pas ouverte
    if not CharacterFrame or not CharacterFrame:IsShown() then return end

    for _, slotName in ipairs(SLOTS) do
        local slotID = GetInventorySlotInfo(slotName)
        local slotFrame = _G["Character" .. slotName]

        if slotFrame then
            local fontString = GetOrCreateItemLevelText(slotFrame)
            local itemLink = GetInventoryItemLink("player", slotID)

            if itemLink then
                local currentItemLevel = C_Item.GetDetailedItemLevelInfo(itemLink)
                local _, _, quality = C_Item.GetItemInfo(itemLink)

                if currentItemLevel and quality then
                    local r, g, b = C_Item.GetItemQualityColor(quality)
                    fontString:SetText(currentItemLevel)
                    fontString:SetTextColor(r, g, b)
                    fontString:Show()
                else
                    fontString:Hide()
                end
            else
                fontString:Hide()
            end
        end
    end
end

-- Enregistrement des événements réseau et interface
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("GET_ITEM_INFO_RECEIVED") -- Rafraîchit dès que le serveur renvoie les infos d'un objet
frame:SetScript("OnEvent", UpdateItemLevels)

-- Hook pour recalculer à chaque ouverture de la fiche de personnage (C)
if CharacterFrame then
    CharacterFrame:HookScript("OnShow", UpdateItemLevels)
end
