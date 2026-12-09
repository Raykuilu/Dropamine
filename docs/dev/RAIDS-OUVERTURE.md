# Raids de Forever : remplir Data/Raids.lua après l'ouverture

Ouverture : 9 décembre 2026, 23:00 UTC. **Rien n'est connu avant** : l'addon ne devine aucun ID. Barrow Deeps et Hyjal Summit
sont vides, Onyxia n'a pas d'encounterID (son `instanceID` 249 et son `npcID` 10184 viennent de Classic Era).

## Ce que l'addon envoie, et ce qu'il faut relever

| Donnée | D'où elle vient | Dans la table |
|---|---|---|
| `encounterID` | événements `ENCOUNTER_END` / `BOSS_KILL` du jeu (l'ID de la rencontre, pas celui de la créature) | `bosses[].encounterID` |
| `instanceID` | 8e retour de `GetInstanceInfo()` | `instanceID` du raid |
| nom du boss | le client (sa langue) | `name` (anglais), `names = { frFR = "…" }` |
| ordre | l'ordre de la rencontre (Codex, guide de raid), **pas** l'ordre des premiers kills | place dans `bosses` |
| butin | Codex : `{ id, nom anglais, emplacement, qualité }` | `bosses[].loot` |

Le site ne reçoit que `rk=encounterID~difficulté~heure~taille~guilde` : le nom et l'instance n'y sont pas.

## Sources, de la plus sûre à la moins sûre
1. **Le jeu** : `/drop boss` affiche les 8 derniers combats (`ENCOUNTER_END #9001 Amethrax · Barrow Deeps (raid 1234)`) ;
   les 20 derniers restent dans les SavedVariables (`hunt.encounters`, fichier `WTF/Account/<compte>/SavedVariables/Dropamine.lua`).
2. **Le serveur** : les encounterID reçus dans `rk` (DEV SERVEUR les envoie au CHEF), à écrire en lignes `boss|`.
3. **Le Codex** : noms anglais, ordre et butin, à écrire en lignes `boss|` et `loot|`.

## Le script
Depuis la racine de l'addon (Lua 5.4) :

```
lua docs/dev/raids_fill.lua --status
lua docs/dev/raids_fill.lua --sv "…/SavedVariables/Dropamine.lua" --dry
lua docs/dev/raids_fill.lua --sv "…/SavedVariables/Dropamine.lua"
lua docs/dev/raids_fill.lua --paste rapport.txt
lua docs/dev/raids_fill.lua --confirm "Barrow Deeps"
```

- `--dry` montre sans écrire. Relancer une commande déjà passée affiche « rien à changer ».
- `--lang frFR` (ou `deDE`…) quand les noms viennent d'un client non anglais. Le boss est alors créé avec le nom du client
  et `needsEN = true` : **il faut son nom anglais** (ligne `boss|`) avant de confirmer.
- Le script réécrit seulement le bloc entre `-- BEGIN RAID-DATA` et `-- END RAID-DATA`. Un champ inconnu dans la table est
  refusé, pas perdu.
- Tant qu'un raid est `provisional`, l'`instanceID` vu en jeu remplace celui de la table. Après confirmation, une différence
  est signalée mais pas appliquée.
- L'ordre d'apparition des kills n'est pas l'ordre de la rencontre : le script l'indique, le corriger avec le champ « rang » de `boss|`.

### Lignes de rapport (`rapport.txt`, `#` pour un commentaire)
```
raid|Barrow Deeps|1234
boss|Barrow Deeps|9001|Amethrax|Améthrax|1            ID (vide si inconnu), nom anglais, nom frFR (ou --lang), rang
loot|Barrow Deeps|9001|30000|Test Helm|Head, Plate|4  boss par encounterID ou nom anglais, objet, nom, emplacement, qualité
loot|Barrow Deeps|Amethrax|30001|Test Ring|Finger|4|log|Horde   options : log (hors équipement), camp (Horde / Alliance)
```
Les lignes de `/drop boss` collées telles quelles sont acceptées (couleurs comprises) : elles donnent l'ID, l'instanceID et le nom.
Un boss d'un autre raid, un raid inconnu ou une ligne illisible est signalé, jamais inventé.

## Confirmer un raid
`--confirm "<raid>"` retire `provisional` si le raid a un `instanceID`, au moins un boss, et pour chaque boss un `encounterID`
et un nom anglais confirmé. Un boss sans butin connu reste permis (le Codex peut être incomplet).

## Vérifier
`lua tests/raids_data.lua` : forme de `Data/Raids.lua` (IDs uniques, objets valides, raids confirmés complets), le script, et la
lecture par l'addon (kill par ID, par nom anglais ou français, ID inconnu). Puis `sh tests/run_all.sh`.
Dans le jeu : `/reload`, un kill dans le raid, `/drop boss` doit afficher « compté : <raid>|<boss> ».

## Publier (3.21.0)
Le butin de Classic Era d'Onyxia est provisoire : le corriger avec les lignes `loot|` du Codex avant de retirer `provisional`.
Pas de publication avant la confirmation des données.
