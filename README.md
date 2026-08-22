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

## 🛠️ Documentation Technique & Guide de Maintenabilité

- **Optimisation événementielle :** Utilisation des événements `PLAYER_EQUIPMENT_CHANGED` et `PLAYER_ENTERING_WORLD` associés à un hook `OnShow` sur la fiche de personnage (`CharacterFrame`).
- **Création paresseuse (*Lazy Instantiation*) :** Les composants texte `FontString` ne sont créés qu'une seule fois par emplacement au moment du besoin.
