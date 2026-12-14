# Journal des versions

<!--
Comment écrire les notes de version (à partir de la version qui suit la 3.14.1 ; les entrées publiées ne changent pas).
  * Sous le numéro de version : la ligne de titre court qui commence par « > ».
  * Sections, seulement les utiles, dans cet ordre : Corrigé, Nouveau, Changé
    (Fixed, New, Changed dans CHANGELOG.md).
  * Chaque point tient sur une ligne commençant par « - » (dropamine.app ne lit rien d’autre) : une
    phrase en gras sur ce que ça change pour le joueur, puis ce qui se passait et ce qui se passe.
  * Quand un joueur l’a signalé, finir par : Merci à NOM pour le signalement.
  * Pas de jargon technique.
Exemple :
- **Le sac de couchage n’invite plus deux fois le même joueur.** Un nouveau clic sur la macro pouvait réinviter quelqu’un de déjà invité. Chaque joueur n’est maintenant invité qu’une fois. Merci à NOM pour le signalement.
-->

Version française du journal (le journal de référence est CHANGELOG.md, en anglais). Les versions plus anciennes ne sont qu'en anglais.

## 3.22.2

> Les lutins sur le site

### Nouveau
- **Ton nombre de cadeaux de Noël peut apparaître sur dropamine.app.** Si tu coches « Me montrer aux autres », ton nom et ton nombre de cadeaux sont ajoutés à la ligne d’export du site, avec le texte qui le dit. Si tu avais déjà coché avec l’ancien texte, la case repasse à « non » une fois : recoche-la pour donner ton accord à nouveau. Jamais à qui, ni de qui, ni quoi.
- **L’onglet Noël dit qui tu as déjà gâté aujourd’hui.** Une petite ligne « Déjà gâtés aujourd’hui » rappelle qu’ils ne sont pas perdus : ils reviendront demain.

## 3.22.1

> Un peu de fête

### Nouveau
- **L’Illustre Inconnu : un événement de Noël, du 15 décembre au 2 janvier.** Offre une ressource utile à un joueur de ta faction : Dropamine te propose quelqu’un et une idée d’après ses métiers, tu poses l’objet toi-même dans le courrier et tu cliques sur Envoyer. Un nouvel onglet Noël garde ton carnet, et se montrer aux autres joueurs Dropamine est un choix, jamais coché d’avance.

### Corrigé
- **Cliquer sur l’alerte d’une recette n’affiche plus l’avertissement « script personnalisé » du jeu.** Le clic passait par une commande « /run », que le jeu peut signaler. Cette macro est maintenant désactivée par défaut ; tape /drop toast on pour la réactiver.
- **Le choix de la flèche, dans la visite, ne déborde plus.** Avec EZpex et Polestar chargés, cinq aperçus tenaient sur une ligne et dépassaient de la fenêtre. Ils sont maintenant trois par rangée, l’aperçu de Polestar 3D est dessiné, et EZpex ou Polestar n’apparaissent que si l’addon est bien chargé.

### Changé
- **La goutte reste affichée, et cliquable, même quand la barre Niveau total est masquée.** Avant, la masquer faisait disparaître aussi la goutte. Maintenant seuls le nombre et la barre disparaissent : la goutte (ou la flèche) reste seule à sa place, sans fond gris ni cadre, avec son infobulle, son clic et ses états. Si tu avais décoché la barre (c’est le réglage par défaut), tu vas la voir apparaître.

## 3.21.0

> Les premiers raids

### Nouveau
- **L’antre d’Onyxia, Barrow Deeps et le sommet d’Hyjal sont connus de l’addon.** Leurs boss sont listés dans l’ordre de la rencontre et chaque kill est reconnu par le jeu lui-même, quelle que soit la langue de ton client. Avant, un kill de boss de raid n’était jamais compté avec son propre numéro.
- **Les kills de raid comptent dans ta chasse.** Chaque kill de boss est compté pour son raid et un premier kill est fêté, même pour un boss que l’addon ne décrit pas encore (il est compté sous son numéro en attendant).
- **Une flèche 3D, comme celle de Polestar.** Réglages > Affichage > Flèche de guidage propose un nouveau thème, « Polestar 3D », quand Polestar est installé. C’est la flèche pré-calculée de Polestar, lue dans son dossier : rien n’est copié.

### Changé
- Les listes de butin de Barrow Deeps et du sommet d’Hyjal sont encore vides : elles se rempliront au fil des objets confirmés. Celle d’Onyxia est encore celle de Classic et pourra être corrigée

## 3.20.0

> Partage ta chasse

### Nouveau
- **Maj+clic sur un objet chassé pour chercher un groupe.** L’onglet Chasse prépare « LFG donjon, need objet » (noms de donjons toujours en anglais) dans la barre de discussion, avec les objets que tu y chasses. Tu choisis le canal et tu valides : l’addon n’envoie jamais rien tout seul.
- **Montre-le quand l’objet tombe enfin.** L’alerte « objet recherché trouvé » indique Maj+clic pour partager, et prépare une ligne avec l’objet et le nombre d’essais.
- **Un lien dropamine.app, seulement si tu veux.** Un réglage de la section Chasse l’ajoute à ta ligne. Il est décoché par défaut.
- **Icônes sur les créatures : une case par métier.** Cuisine, Secourisme et chaque autre métier de fabrication se cochent à part (Réglages > Métiers). Ce que tu avais coché le reste.

### Corrigé
- Une notification au texte très long (recettes aux noms longs, par exemple) n’affichait que son icône : le texte défile
- Les essais ne montent plus hors instance. Un objet sans source connue comptait chaque fenêtre de butin, partout (des centaines d’« essais » après quelques donjons) : il compte maintenant une fois par sortie, le casque de bagarreur et les bottes d’annonciateur ne comptent que dans leurs donjons, et les chiffres faussés repartent de zéro

## 3.19.0

> Un mode édition comme celui du jeu

### Changé
- **La fenêtre du mode édition ressemble maintenant à celle du jeu.** Elle était longue et avait son propre style. Elle reprend le cadre, les curseurs et les boutons du jeu, avec une seule section ouverte à la fois.
- **La fenêtre du mode édition se place où tu veux.** Elle restait collée au panneau et le suivait. Glisse-la par son titre : elle reste là où tu la laisses.
- **La notification d’exemple a le même calque que le mode édition du jeu.** Elle n’avait qu’un liseré. Un calque bleu « Toasts Dropamine » la couvre, passe au jaune quand on le choisit et déplace les notifications.

### Corrigé
- **Les notifications restent maintenant où tu les glisses.** Les déplacer avec le mode édition du jeu, ou de côté en position libre, pouvait les renvoyer près du panneau, parfois sur la minicarte. Elles gardent leur place après un rechargement et restent à l’écran si la fenêtre ou l’échelle de l’interface change. Merci à XalaMental pour le signalement.
- **Déplacer les notifications montre maintenant un exemple à glisser.** /drop drops move ne montrait qu’une étiquette impossible à attraper. Une notification d’exemple reste à l’écran jusqu’à ce que tu retapes la commande.
- **Un panneau masqué reste masqué.** Le fermer avec /drop ou le bouton de minicarte était oublié : il revenait après un rechargement. Il reste maintenant comme tu l’as laissé.
- **« Paramètres complets » fonctionne maintenant en mode édition.** Le bouton de la fenêtre d’édition du panneau ne faisait rien. Il ouvre maintenant tous les réglages par-dessus.
- **En mode édition, cliquer sur le panneau n’ouvre plus une compétence.** Les clics traversaient jusqu’aux cases et pouvaient ouvrir la boîte d’objectif. Tout le panneau est maintenant couvert, et la fenêtre de réglages reste immobile pendant que tu glisses un curseur.

## 3.18.0

> Crafter’s Journal comme guide de métier

### Nouveau

- **Crafter’s Journal peut maintenant te dire quoi faire ensuite.** Son étape en cours s’affiche dans l’infobulle des cases métier à la place de « Prochain +1 », Alt+clic pose le point sur la carte, et le toast te prévient quand l’étape suivante est un déplacement. Il faut une route commencée dans Crafter’s Journal.
- **Un réglage « Guide de métier » choisit qui te guide.** Automatique (SkillUp s’il est là, sinon Crafter’s Journal), SkillUp, Crafter’s Journal ou Aucun. Un choix dont l’addon est absent est grisé.
- **Une étape de réglage présente le nouveau choix une fois.** Ceux qui ont déjà vu l’étape de la flèche ne voient que cette nouvelle étape ; pour la rejouer : /drop setup news.

### Changé

- **La case « Lien avec SkillUp » est remplacée par le réglage « Guide de métier ».** Si tu l’avais décochée, le guide passe sur Aucun.

## 3.17.2

> Le look EZpex de la flèche apparaît enfin

### Corrigé

- **Le look EZpex apparaît maintenant dans « Thème de la flèche » quand EZpex est installé.** En 3.17.1 la liste était faite avant le chargement d’EZpex : seuls Chevrons, Tuile et Biseau étaient proposés. La liste se met maintenant à jour une fois EZpex chargé.

## 3.17.1

> Un look EZpex pour la flèche

### Nouveau

- **Un quatrième look pour la flèche de guidage : EZpex.** Avec EZpex installé, vous pouvez choisir sa propre flèche dans Options > Affichage > Flèche de guidage, avec ses couleurs (turquoise devant, orange derrière). Elle utilise l'image de flèche d'EZpex : elle n'apparaît donc que si cet addon est chargé.

### Changé

- **La goutte respecte le réglage de flèche d'EZpex.** Si vous décochez « Afficher la flèche de direction » dans EZpex, la goutte n'affiche plus non plus son guidage, au lieu de le suivre quand même. Cette case est décochée par défaut chez EZpex : cochez-la pour voir son guidage dans la goutte.

## 3.17.0

> La goutte devient une flèche de guidage

### Nouveau

- **La goutte indique maintenant le chemin.** Avec EZpex, Zygor, Polestar, RestedXP ou Lodestar chargé, elle suit leur guidage (prochaine étape de quête, ou point posé sur la carte) ; sans eux, elle pointe vers le point posé depuis SkillUp (Alt+clic). La flèche fait la taille d'une case, avec la distance écrite dessus, et passe au vert devant, au jaune sur le côté et au rouge derrière. Elle suit vos virages sans à-coups.
- **Trois looks au choix.** Chevrons (par défaut), tuile dorée ou flèche à biseau, dans Options > Affichage > Flèche de guidage.
- **La visite de démarrage présente la flèche.** Les nouveaux joueurs ont une étape « Flèche de guidage » avec les trois looks ; ceux qui ont déjà fait la visite ne voient que cette étape, une seule fois (Passer ou Valider). `/drop setup news` la remontre.
- **La flèche d'EZpex s'efface, puis revient.** Tant que la goutte vous guide, la flèche de cet addon est rendue transparente pour n'en voir qu'une. Décochez l'option, ou la flèche dans cet addon, et tout redevient normal aussitôt. Si les deux guident en même temps, celui déjà affiché dans la goutte reste, sinon l'ordre est EZpex, Zygor, Polestar, RestedXP, Lodestar. Sans eux, ou avec TomTom ou Shortest Path, rien ne change.

### Changé

- **Le réglage de la flèche GPS est passé dans Affichage.** « Flèche de guidage dans la goutte » n'est plus dans le groupe SkillUp Forever, et l'ancienne petite aiguille est devenue la flèche de la taille d'une case.

## 3.16.5

> Canne à pêche : la dernière arme de mêlée compte toujours

### Corrigé

- **Pêcher avec une canne ne remplace plus ta tuile Mêlée par ta meilleure arme.** Avec une canne à pêche en main, la tuile Mêlée et ton total comptent maintenant la dernière arme de mêlée portée avant la canne, gardée pour chaque personnage même après la déconnexion. Avant, c’était la meilleure compétence de mêlée qui comptait, et le total sautait quand tu sortais la canne. Tant qu’aucune arme n’est mémorisée, rien ne change. Ta ligne d’export porte la même arme, donc dropamine.app affiche la même valeur.

## 3.16.4

> Plus de « z » sur le sablier

### Corrigé

- **Le sablier n’affiche plus un « z » par-dessus quand on décolle d’une auberge ou d’une capitale.** L’icône de repos restait visible sur le sablier du vol. Elle disparaît maintenant dès que la pause de vol commence.

## 3.16.3

> Le nom des raids suit la langue de l’addon

### Corrigé
- **Le nom du raid suit maintenant la langue choisie avec `/drop lang`.** Sur un client français avec Dropamine en anglais, Onyxia's Lair restait en français dans la notification de kill et dans le collection log. Il suit maintenant la langue de l’addon partout.

## 3.16.2

> Tous les butins rares de raid dans ton collection log

### Corrigé
- **Le nom du raid suit maintenant la langue du jeu, et les icônes des objets de raid se remplissent toutes seules.** Onyxia's Lair s’affichait en anglais sur un client français, et certains objets restaient en point d’interrogation tant que tu ne les avais pas vus en jeu. Le nom est traduit, et les icônes manquantes sont demandées puis apparaissent un instant plus tard.

### Nouveau
- **Le butin rare ou mieux reçu en raid entre maintenant tout seul dans ton collection log, même quand il n’est pas encore dans nos listes.** Il apparaît sous « Divers » dans ce raid, et compte dans les totaux envoyés à dropamine.app. Utile dès le premier jour des nouveaux raids, avant que leur butin soit renseigné.

## 3.16.1

> Tes kills et ton butin de raid sur dropamine.app

### Nouveau
- **Tes kills et ton butin de raid peuvent maintenant être envoyés à dropamine.app.** Chaque boss de raid tué est gardé avec sa date et son heure, le nombre de joueurs et ta guilde, de même que le butin rare ou mieux reçu en raid. Ils partent dans ta ligne d’export avec le reste, pour que le site montre les premiers kills de ta guilde. Une nouvelle case « Raids (kills et butin) » dans `/drop hiscores` permet de les laisser de côté. Seuls les kills à partir de cette version sont gardés.

## 3.16.0

> Prêt pour les raids

### Corrigé
- **Dans le Collection log, chaque nom de boss est maintenant collé à ses objets.** Un nom de boss touchait les objets du boss du dessus. Il se place maintenant juste au-dessus des siens.

### Nouveau
- **Le Repaire d’Onyxia est dans ton Collection log, en liste provisoire.** Les raids manquaient au log. Onyxia montre maintenant son butin, avec ou sans Dungeon Journal. La liste vient de Classic Era et peut différer sur Forever : les casques de palier 2 sont laissés de côté, et elle sera corrigée après l’ouverture. Barrow Deeps et le Sommet d’Hyjal suivront quand leur butin sera connu.
- **Les boss de raid tués sont comptés et fêtés.** Une notification salue ton premier kill de chaque boss de raid, puis le 10e, le 25e, le 50e, le 100e et tous les 50 ensuite, y compris en mode calme (notifications réduites). Les kills sont comptés par personnage, à partir de cette version.
- **Ta chasse montre depuis combien de temps tu attends.** Pour un objet de raid chassé et pas encore tombé, la liste donne les morts du boss depuis que tu l’as ajouté, par exemple « Onyxia : 14 kills, toujours pas trouvé ». Les objets déjà chassés commencent à compter avec cette version.
- **Les morts de boss sont comptées plus sûrement.** L’addon devinait un kill d’après le butin affiché dans le chat. Il se fie maintenant à la fin du combat annoncée par le jeu, le butin ne servant plus que de secours. `/drop boss` liste les derniers combats reçus.

## 3.15.0

> Synchronisation avec dropamine.app, sans copier-coller

### Corrigé
- **Une case de la grille compacte ne reste plus figée sur une ancienne valeur.** Avec « Animation vers la case », plusieurs gains d’affilée dans la même notification pouvaient bloquer une compétence et le total jusqu’à la fermeture du panneau. Ils se mettent maintenant toujours à jour.
- **Deux maîtres Expert erronés retirés côté Alliance.** Sylvanna Forestmoon était indiquée pour l’alchimie et Lawrence Schneider pour la couture, mais aucun des deux n’enseigne le rang Expert. Seuls les autres maîtres sont affichés.

### Nouveau
- **Envoie ton personnage sur dropamine.app sans copier-coller.** L’addon garde maintenant ta ligne d’export à chaque déconnexion ou `/reload`. Sur dropamine.app, clique sur « Choisir Dropamine.lua » et prends ce fichier dans `World of Warcraft/_forever_/WTF/Account/<ton compte>/SavedVariables`. Il contient ce que montre `/drop hiscores`, avec les cases que tu as cochées. Coller la ligne marche toujours.

## 3.14.1

> Sac de couchage : invitations tant que tu es couché

### Changements
- Sac de couchage : les invitations automatiques restent ouvertes tant que tu es au repos dans le sac (son aura « Au repos », 2 h au plus), au lieu de 5 minutes. Quand tu te lèves : « Invitations fermées. » Recouche-toi dans le sac et les invitations se rouvrent toutes seules (« Invitations rouvertes. »), sans nouvelle annonce en /dire et sans réinviter personne, même après un /reload.
- `/drop sac test` : essaie l'invitation automatique sans poser le sac (par exemple pendant sa recharge) : 2 minutes comme si tu étais au repos, rien n'est dit en /dire. `/drop sac test stop` l'arrête.
- `/drop sac aura` : dit si l'addon voit l'aura « Au repos » du sac sur toi (vert : vue, jaune : pas sur toi, rouge : illisible sur ce client).

### Correctifs
- Sac de couchage : un joueur déjà invité n'est plus réinvité au clic suivant sur la macro.

## 3.14.0

> Le sac de couchage

### Nouveautés
- Sac de couchage (« Sac de couchage douillet », bonus d'XP partagé en groupe) : `/drop sac`, ou le bouton « Sac » de la fenêtre Progression (affiché seulement si tu as le sac), crée une macro à glisser dans ta barre, avec l'icône du sac et sa recharge. Un clic pose le sac à tes pieds et l'annonce en /dire, en anglais pour tous : « Sleeping bag down, group XP bonus! /w Prénom Nom inv to join · auto-invite by Dropamine ».
- Pendant 5 minutes, qui te chuchote « inv » (ou « invite », « 123 »), aussi par message Battle.net, est invité automatiquement : seulement si tu es seul ou chef, groupe pas plein, jamais en raid, une fois par joueur. Si le jeu exigeait un clic pour inviter, l'addon le détecte et un clic sur la macro invite tous ceux qui attendent.
- Si le cercle de placement s'ouvre quand même, pose le sac puis reclique sur la macro pendant le déroulement : l'annonce part. Rappel à la fin du déroulement si rien n'a été annoncé. `/drop sac ouvrir` ouvre les invitations sans annonce.
- Rappel unique la première fois que le sac est dans tes sacs. Messages traduits dans les 7 langues.

## 3.13.0

> Chasse en groupe et nouvelle fenêtre Progression

### Nouveautés
- Chasse partagée avec le groupe : les addons Dropamine d'un même groupe s'échangent les objets recherchés (numéros seulement, rien hors du groupe). Au jet de groupe, une ligne dans le chat dit qui chasse l'objet, et l'infobulle de l'objet aussi. Réglages > Chasse > « Partager ma chasse avec mon groupe ».
- Semaine JcJ : Dropamine compte tes victoires honorables et l'honneur estimé de chacune (lu dans le message du jeu, dans toutes les langues), remis à zéro à la remise hebdomadaire. `/drop hiscores` a un nouveau groupe « JcJ » qui les envoie, pour le classement « Honneur par victoire » de dropamine.app (élevé = des adversaires à ta taille ou plus forts).
- Onglet Chasse, ajout plus simple : une seule case de recherche en bas ; les résultats s'affichent pendant la frappe, un clic ajoute l'objet et le range sur sa case (Entrée ajoute le premier résultat ou un lien collé). Toute la liste défile à la molette (fini « 7 résultats, précise ta recherche »), aussi quand tu cliques une case. Maj+clic sur un objet n'importe où (sacs, chat, butin, AtlasLoot, le Journal) pendant que l'onglet Chasse est ouvert l'ajoute directement. « Dernier butin », « Favoris du Journal » et « Depuis dropamine.app » sont dans « Importer… » (colle dans la case le code « Copier pour le jeu » du site, avec ou sans /drop, puis Entrée) ; la case « % » et le bouton Ajouter disparaissent (taux lus dans le Journal).
- Fenêtre Progression refaite dans le cadre du jeu (celui des fenêtres Blizzard), quel que soit le thème : 6 onglets avec un en-tête de page (Aperçu, Compétences, Farm, Collection, Succès, Personnages).
- Onglet Farm en trois vues : Maintenant (ta session, « Ce qu'il te manque », tes objectifs de farm), Spots (les meilleures zones) et Efficacité.
- Fenêtre Dropamine.app (`/drop app`) : un seul endroit pour envoyer ta ligne au site et recevoir ses codes (liste de chasse, sorties de groupe), anciens codes compris.
- Visite guidée refaite (`/drop setup`) : cadre du jeu, 8 pages, points de progression cliquables, une page « Récompenses » qui regroupe gains, niveau et paliers, et un récapitulatif final. La page « Les cases » montre un vrai aperçu de chaque thème : le cadre du panneau et des cases habillées comme en jeu.

### Changements
- Trois thèmes, un par intention : `/drop theme dropamine` (défaut : bord bronze épais à losange), `neutre` (fond sombre, bord fin) et `leger` (cases flottantes, sans cadre). Le thème ne change plus que le panneau des cases et les toasts. FlareUI devient Dropamine, Moderne et Classique deviennent Neutre ; les anciens noms restent acceptés.
- Fenêtre Progression : les points par heure ne sont plus affichés (le suivi continue).
- À propos, la visite et les fenêtres Dropamine.app, Options et Progression passent devant le Journal des donjons au lieu de rester dessous (un clic les remet devant).

### Corrections
- Export `/drop hiscores` des druides : le combat farouche envoyé est le bon rang (Forever le donne sur deux lignes, la première pouvait être à 1), et l'export lit les compétences même si le panneau n'a jamais été ouvert.
- Les noms des objets propres à Forever arrivent sur dropamine.app dans la langue de ton client.

## 3.12.1

> Correctifs pour toutes les langues du client

### Corrections
- Clients dans d'autres langues : les messages de montée de compétence et les infobulles reconnaissent le nom de compétence donné par ton client (appris à la dernière lecture des compétences), et « sacs pleins » est reconnu avec le texte du jeu dans toutes les langues.
- Chasse : les objets que le Journal des donjons ne connaît pas (ajoutés depuis dropamine.app, comme le Maillet de Zul'Farrak) prennent leur emplacement dans le jeu et retrouvent leur case. Le donjon à côté du nom de l'objet utilise la place vraiment libre (ou l'aile seule, comme « Cathédrale ») et s'affiche enfin.
- Compétences sur les clients allemand, espagnol, italien, portugais et russe : les métiers et compétences secondaires sont retrouvés par leur ligne de compétence, pas par leur nom français ou anglais, donc leurs cases se remplissent.
- Client du jeu passé dans une autre langue : les cases et le niveau total ne restent plus figés sur les rangs mémorisés sous les anciens noms (« Cuisine » 161 à côté de « Cooking » 198). Les listes de recettes de l'ancienne langue sont oubliées à coup sûr, et un métier relu fusionne les recettes par numéro au lieu de les lister deux fois.
- `/drop recette test` : essai du toast « Nouvelle recette ! » sur une recette déjà connue.
- Toast « Nouvelle recette ! » : un clic ouvre le métier sur cette recette, comme les toasts « recette possible » (avant, il se fermait seulement). Quand la ligne du chat n'a pas de lien vers la recette, la recette est retrouvée par son nom, ou complétée par l'événement du jeu qui suit.

## 3.12.0

> Sept langues

### Nouveautés
- Dropamine parle allemand, espagnol, italien, portugais du Brésil et russe, en plus de l'anglais et du français. « Auto » suit la langue de ton client du jeu ; Réglages > Langue ou `/drop lang de|es|it|pt|ru` en choisit une (l'interface se recharge). Seule la langue utilisée est chargée, les autres ne prennent aucune mémoire. Ces traductions sont nouvelles : signale-nous sur CurseForge ou GitHub un mot qui sonne faux.
- `/drop hiscores` n'envoie plus que des codes pour tes objets recherchés (numéro de l'objet, essais, drops) : dropamine.app affiche le nom officiel de chaque objet dans la langue du visiteur, et aucun nom traduit ne passe par le copier-coller.
- Onglet Chasse : le donjon s'affiche à côté du nom de l'objet (en gris, retiré si la place manque) ; le boss reste à droite.

### Corrections
- Les toasts ne se chevauchent plus quand l'un grandit après son apparition (long nom de recette sur deux lignes, « 2 × » devenu « 5 × ») : la pile est recalculée.
- Recettes lues quand le client du jeu était dans une autre langue : oubliées au changement de langue du client (relues à l'ouverture du métier), au lieu d'afficher les anciens noms ou la même recette deux fois. Le défi du jour affiche le métier dans la langue de l'addon.
- Chasse et carnet de collection : les lignes de butin du chat n'étaient jamais reconnues sur Forever (ses liens d'objets ont une couleur de qualité nommée, |cnIQ4:, au lieu de |cffa335ee). Les boss tués comptent de nouveau, donc les essais de chasse montent à chaque sortie, et les objets reçus dans le chat sont vus.
- Toast « Nouvelle recette ! » : il part aussi sur la ligne du chat du jeu (« Vous avez appris à … un nouvel objet : … »), par exemple après avoir acheté et lu un patron, et une seule fois quand l'événement du jeu arrive en plus. Une erreur pendant sa préparation s'affiche dans le chat au lieu de faire disparaître le toast.

## 3.11.1

> Journal de collection et sorties de groupe

### Nouveautés
- La chasse BiS peut être coupée, pour les complétionnistes qui ne veulent que le carnet de collection : Réglages > Chasse et collection (« Chasse BiS »), la visite guidée, ou `/drop chasse off` / `on`. Coupée : plus d'onglet Chasse, plus d'essais comptés, plus d'alerte « objet recherché » ni de cadre au butin, rien sur la chasse dans `/drop hiscores`. Le carnet de collection continue et ta liste de chasse est gardée.
- Visite guidée : le carnet de collection et la chasse BiS ont chacun leur page, pour ne plus les confondre.
- `/drop hiscores` : tu coches ce que tu partages (temps de jeu, carnet de collection avec la liste des objets obtenus, succès, records, chasse) ; la fenêtre liste ce qui est inclus. dropamine.app montre alors ton carnet objet par objet.
- Liste de chasse depuis dropamine.app : coche des objets suggérés sur ta fiche, copie la commande et colle-la en jeu (`/drop <code>` : tout code du site fonctionne, inutile de retenir la commande). Les doublons sont ignorés et la limite de 20 objets est respectée.
- Sorties de groupe depuis dropamine.app : le bouton « Rappel dans le jeu » donne une commande `/drop <code>` ; Dropamine affiche alors un toast 15 min avant puis à l'heure, avec le `/w` de l'organisateur (clic sur le toast, ou sur le nom dans la ligne du chat, pour lui chuchoter). `/drop sortie` liste tes sorties, `/drop sortie vider` les oublie.
- Rangs de métier : l'infobulle et le toast de rang disent où trouver le maître pour ta faction (par exemple Travail du cuir 150 : Darnassus pour l'Alliance).
- Carnet de collection : clic droit sur l'icône d'un objet pour le marquer obtenu ou non.
- Rappel, une fois par jour au plus : quand ton carnet a de nouveaux objets depuis ton dernier `/drop hiscores`, une ligne dans le chat t'invite à recoller ta ligne sur dropamine.app, pour que ceux qui ont besoin des mêmes donjons te trouvent.

### Corrections
- Essais de chasse : un objet sans boss unique (plusieurs sources, monstres) ne compte que dans un donjon où il tombe, et une seule fois par sortie (des butins dans le même donjon à moins d'une heure d'écart = la même sortie). Les mauvais comptes d'avant (par exemple 54 « essais » sur la Marque de Kern) sont remis à zéro une fois.
- Carnet de collection : un objet vu dans la fenêtre de butin, ou gagné par un autre joueur au jet de groupe, n'est plus marqué comme le tien ; seuls « Vous recevez le butin » ou tes sacs et ton équipement comptent.
- Liste de chasse : les noms d'objets passent dans la langue de ton jeu dès que le jeu connaît l'objet (les objets importés pouvaient rester en anglais).

## 3.11.0

> Tes vraies compétences d’armes dans les Hiscores

### Nouveautés
- `/drop hiscores` : une ligne d'export à coller sur dropamine.app (compétences d'armes, Défense, niveau, métiers, guilde), pour que ton entrée dans les classements utilise tes vraies compétences d'armes au lieu d'une estimation. L'addon n'envoie rien : tu copies et tu colles toi-même.

## 3.10.0

> Paliers de guilde et Hardcore

### Nouveautés
- Paliers de guilde (coupé par défaut) : un message de guilde quand ton niveau total franchit un palier (Progression > Annonces, avec un bouton d'essai).
- Maîtres d'armes : `/drop armes` liste aussi les armes que ta classe peut encore apprendre et où (Hurlevent, Forgefer, Darnassus, Orgrimmar, Les Pitons-du-Tonnerre, Fossoyeuse). Le rappel « arme non apprise » marche avant même ta visite chez un maître d'armes.
- Onglet Hardcore (Avancé > Hardcore), prêt pour le futur mode Hardcore de Forever : quand ta cible est élite, de niveau inconnu (??) ou a 3 niveaux de plus que toi, le cadre du panneau pulse en rouge, un bandeau dit pourquoi (« Élite · niveau ?? ») et la goutte bat en rouge, avec une ligne dans son infobulle. Les cases gardent leurs couleurs. Un son d'alerte joue une fois par cible dangereuse, même avec les sons de l'addon coupés (option « Son d'alerte sur la cible », avec un bouton d'essai). Deux curseurs règlent la taille et la force de la lueur du panneau et du halo de la goutte (0 % coupe chacun ; bouger un curseur montre l'alerte 4 s). Actif seulement sur un personnage Hardcore ; `/drop hc` dit si le Hardcore est officiel, manuel ou simulé (`/drop hc simu` le simule).
- Hardcore non officiel : « Je joue en Hardcore (mode non officiel) » dans l'onglet Hardcore (ou `/drop hc on|off`) active les aides Hardcore pour ce personnage seulement.
- Lien avec SkillUp Forever (seulement si SkillUp Forever est installé, Métiers > SkillUp Forever) :
  - L'infobulle des cases métier affiche l'étape en cours et la suivante de SkillUp, à la place du « Prochain +1 » de Dropamine.
  - Un toast seulement quand l'étape suivante t'envoie quelque part : un maître de recettes, un vendeur ou un donneur de quête. Les rangs de métier gardent le rappel de rang de Dropamine (pas de second toast).
  - Alt+clic sur une case métier pose le point de SkillUp sur la carte pour l'étape.
  - Lu seulement au survol et au plus toutes les 2 s, jamais en combat.
  - Aiguille GPS : tant que ce point est actif (point du jeu, sans TomTom ni Shortest Path), la goutte devient une aiguille qui pointe vers lui : vert devant, jaune sur le côté, rouge derrière, distance dans l'infobulle. À ~10 m : toast « Arrivé » et le point est retiré. Alt+clic sur la goutte pour le retirer. Coupée en donjon, ou avec l'option « Aiguille GPS dans la goutte ».
- Carnet de collection, Métiers : avec SkillUp Forever (facultatif), chaque métier affiche son total exact de recettes et la liste de celles qui te manquent, rangées par rang (Apprenti 1-75, Compagnon 76-150, Expert 151-225, Artisan 226-300 ; clic + / – pour plier, ton rang actuel ouvert par défaut), avec où obtenir chacune (vendeur et zone, quête, butin et chance, butin du monde, maître) et si un autre de tes personnages la connaît déjà (« Patron » quand seuls Questie ou AtlasLoot savent où). La liste de droite a une barre de défilement. Sans lui, la Cuisine et le Secourisme restent complets et les autres métiers suggèrent SkillUp.
- Toast « Nouvelle recette ! » quand ton personnage apprend une recette, avec ta progression dans ce métier quand SkillUp Forever est installé (Progression > Annonces).
- Rangs de Pêche : la quête d'Artisan demande maintenant Pêche 225 (comme la Cuisine et le Secourisme), et le rappel de rang dit où aller : le vieux Heming à Baie-du-Butin pour le livre d'Expert, Nat Pagle au marécage d'Âprefange pour la quête d'Artisan.
- Alias de commandes en anglais : `/drop hunt` (et `add` / `remove`), `/drop summary`, `/drop collapse`, `/drop expand` ; l'aide et le README en anglais utilisent les commandes anglaises.
- Visite guidée : la page des thèmes a aussi une case « Afficher le niveau total », et la dernière page cite les deux compagnons facultatifs, Dungeon Journal et SkillUp Forever.
- Carnet de collection : le même léger surlignage sous la souris partout (catégories, donjons, recettes, lignes Apprenti / Compagnon / Expert) ; les noms de recettes trop longs sont coupés par « … » et donnés en entier, avec leur source, dans l'infobulle.
- Les fenêtres de copie (`/drop debug`, `/drop bug`, export / import de profil) prennent le style des fenêtres du jeu, avec le portrait Dropamine.
- Bouton de la minicarte : quand un autre addon charge déjà LibDataBroker et LibDBIcon (Details, Questie, DBM…), le bouton de Dropamine passe par eux, pour ressembler aux autres boutons et rejoindre les sacs à boutons. Dropamine n'embarque toujours aucune bibliothèque ; sans elles, son propre bouton (même taille et bordure) reste.

### Corrections
- Les sources de recettes se mettent à jour dès que SkillUp Forever a fini de charger ses données.
- Carnet de collection : le bouton « Tri : niveau / % » restait bloqué sur % ; faire glisser la barre de défilement s'arrête quand on relâche la souris, même hors de la barre ; le surlignage au survol va jusqu'à la barre de défilement.
