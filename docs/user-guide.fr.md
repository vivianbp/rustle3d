<!--
Traduction française de user-guide.md (la source fait foi), publiée sur
app.rustle3d.com. Elle suit le guide anglais dans le même commit ; après
l'avoir mise à jour : ./scripts/guide-hash.sh --write (check.sh échoue tant
que source-sha256 n'est pas le hash du guide anglais).
source-sha256: 649dc8858beacf43
-->

# Guide d’utilisation de Rustle3D

Rustle3D est une application de bureau libre et gratuite pour faire des
vêtements : dessinez le patron en 2D, cousez les pièces entre elles et
regardez le vêtement tomber sur un corps en 3D, avec une simulation de tissu
en temps réel. Elle fonctionne sous macOS, Windows et Linux, et un agent IA
peut aussi la piloter.

## Premiers pas

### Installation
Téléchargez le paquet pour votre système sur app.rustle3d.com :

- **macOS** (un seul téléchargement pour les Mac Intel et Apple silicon,
  macOS 12 ou plus récent) : ouvrez le fichier `.dmg` et faites glisser
  **Rustle3D** sur **Applications**.
- **Windows** (10 ou 11, x64 ; Windows sur Arm le fait aussi tourner) :
  lancez l’installateur `-setup.exe`. Il installe Rustle3D pour vous seul
  (sans droits d’administrateur), l’ajoute au menu Démarrer et, si vous
  cochez la case, au bureau. Désinstallez-le depuis Paramètres >
  Applications.
- **Linux** (x64, avec GTK 3) : l’`.AppImage` est l’application en un
  seul fichier : rendez-la exécutable (dans ses Propriétés, ou `chmod +x`)
  et ouvrez-la. Un gestionnaire d’AppImage comme Gear Lever l’ajoute à vos
  applications et la met à jour. Ou décompressez le `.tar.gz` et rangez le
  dossier où vous voulez.

Vous préférez ne rien installer ? macOS et Windows ont aussi un `.zip`
portable (`-macos-universal.zip`, `-windows-x64.zip`) : décompressez-le
n’importe où, une clé USB aussi, et ouvrez Rustle3D depuis là. Pour le
retirer, supprimez le dossier. Vos projets et réglages restent dans votre
dossier utilisateur dans les deux cas, comme avec l’application installée.

Chaque paquet contient l’application, `r3d` (l’outil en ligne de commande,
pour les scripts et les agents IA), les licences et un README. Sur macOS,
ils sont dans l’application : `/Applications/Rustle3D.app/Contents/MacOS/r3d` ;
sur Windows, dans le dossier où Rustle3D est installé (ou décompressé).

Les paquets ne sont pas encore signés : votre système vous demande donc de
confirmer le premier lancement.

- **macOS** : ouvrez Rustle3D depuis Applications. macOS indique qu’il ne
  peut pas vérifier l’application : cliquez **OK** (pas Placer dans la
  corbeille). Ouvrez **Réglages Système > Confidentialité et sécurité**,
  descendez jusqu’au message sur Rustle3D, cliquez **Ouvrir quand même**
  et confirmez avec votre mot de passe. Sur macOS 14 ou plus ancien, un
  clic droit sur l’application, **Ouvrir**, puis **Ouvrir** à nouveau, fait
  la même chose. Si macOS indique que l’application est endommagée, lancez
  `xattr -dr com.apple.quarantine /Applications/Rustle3D.app` dans le
  Terminal, puis ouvrez-la.
- **Windows** : si Windows indique qu’il a protégé votre ordinateur quand
  vous lancez l’installateur (ou `rustle3d.exe` depuis le dossier
  portable), cliquez **Informations complémentaires**, puis **Exécuter
  quand même**.
- **Linux** : lancez `./rustle3d` dans le dossier.

Vous ne le faites qu’une fois. Chaque téléchargement a une somme de
contrôle dans `SHA256SUMS.txt`, sur la page de la version, pour vérifier
que le fichier est arrivé intact.

### L’écran d’accueil
- **Que voulez-vous créer ?** Choisissez un modèle : T-shirt, chemise
  (boutonnée devant, manches longues à poignets boutonnés et col officier),
  pantalon (avec une braguette à fermeture éclair), sweat à capuche (en
  jersey, une capuche, froncé aux poignets et en bas), jogging (en jersey,
  une taille élastique et des chevilles élastiques, sans braguette), legging
  (en jersey, coupé plus petit que les jambes pour s’étirer dessus : son
  aisance est négative), jean
  (en denim, cinq poches, un empiècement dos, une braguette et une ceinture
  à passants), short (arrêté une main au-dessus du genou), robe, jupe
  droite, jupe trapèze, jupe cercle (deux demi-cercles sur une ceinture),
  sac cabas (le plus simple pour commencer) ou
  coussin, ou un projet vierge. Les modèles sont tracés aux mesures du
  corps. Pour une chemise, la longueur de manche comprend le poignet ; un
  pantalon, un jogging, un legging, un jean et un short se mesurent de la taille à
  l’ourlet.
- **Un nouveau projet** ouvre une fenêtre : son nom ; pour un projet vierge
  ou un sac cabas, s’il s’agit d’un **Vêtement** (porté, drapé sur un
  corps) ou d’un **Objet** (sans corps : un sac, un coussin, un accessoire ;
  voir Les objets) ; puis le corps, ou le rembourrage de l’objet ; et pour
  un modèle, ses mesures, calculées pour le corps à mesure que vous le
  changez.
- **Choisir le corps** : qui il habille (**Femme**, **Homme**, **Fille**,
  **Garçon**, **Bébé**, ou l’un de **Mes corps** enregistrés), la
  **Taille** (ou l’âge), une **Silhouette** qui garde le tour de poitrine
  de la taille et déplace la taille et les hanches (**Standard** comme le
  barème, **Sablier**, **Poire**, **Droite**, **Ronde**, **Triangle
  inversé** ; un enfant est **Mince**, **Standard** ou **Fort**), puis la
  stature, le tour de poitrine, de taille et de hanches, déjà remplis et
  modifiables. Quand les mesures saisies donnent une autre taille, la
  fenêtre dit laquelle. Un nouveau projet part d’un 38 femme.
- **Tailles et unités de votre région** : le petit bouton **EU ▾** à côté
  de la taille écrit les tailles en **EU** (38), **US** (6), **UK** (10)
  ou **S·M·L** (M) ; le menu des tailles montre les autres noms en gris.
  Le sélecteur **cm | in** après les mesures les affiche en centimètres
  ou en pouces. La première fois, les deux suivent la région de votre
  ordinateur (tailles US et pouces aux États-Unis) ; une fois que vous les
  changez, Rustle3D retient votre choix partout. Les équivalences entre
  systèmes sont approximatives, comme sur les tableaux de tailles des
  boutiques. Toutes les longueurs de l’application suivent le sélecteur :
  les cotes du patron, l’inspecteur, les fenêtres de la barre d’actions,
  le mètre ruban, le placement (sa laize en pouces, le tissu à acheter en
  yards) et le projecteur (un carré de calibrage de 8 in). Une longueur
  affichée arrondie en pouces reste exacte tant que vous n’en saisissez
  pas une nouvelle. Les fichiers exportés (dossier technique, DXF, SVG,
  PDF) restent en centimètres et en millimètres.
- Les projets **Récents** s’affichent avec une miniature ; **Tous les
  projets** liste les autres. Vous pouvez aussi ouvrir un projet n’importe
  où sur le disque, ou ouvrir le dossier des projets.
- Le bouton **⋯** sur la carte d’un projet permet de le renommer, de
  l’exporter en fichier projet Rustle3D, `.r3dz` (pour l’envoyer à quelqu’un
  ou en garder une copie) ou de le supprimer. La suppression demande d’abord confirmation :
  cochez la case indiquant que vous comprenez, puis **Supprimer**. Le
  dossier du projet est supprimé définitivement, pas placé dans la
  corbeille.
- **Importer un projet…** ajoute un projet qu’on vous a envoyé sous forme
  de fichier .r3dz, et l’ouvre. Un projet exporté en .zip par une version
  plus ancienne est accepté aussi.
- Des liens vers app.rustle3d.com pour les nouvelles et les mises à jour, et
  **Soutenir Rustle3D** pour faire un don.

### Mises à jour
Au plus une fois par jour, au démarrage, l’application demande à
app.rustle3d.com si une nouvelle version est sortie. Si oui, une carte le dit
sur l’écran d’accueil (jamais pendant que vous travaillez sur un projet) :
**Télécharger** ouvre la page de téléchargement ; installez la nouvelle
version par-dessus celle-ci, vos projets sont conservés. **Ignorer cette
version** masque la carte jusqu’à la version suivante. L’application ne
télécharge et n’installe jamais rien d’elle-même.

La demande indique seulement quelle version de Rustle3D la fait et sur quel
système (macOS, Windows ou Linux) : ni nom, ni projet, ni identifiant.
**Rechercher les mises à jour** en bas de l’écran d’accueil ouvre une
petite fenêtre : désactivez (ou réactivez) **Rechercher les mises à jour
une fois par jour**, ou cliquez **Vérifier maintenant** pour demander tout
de suite, même si la recherche quotidienne est désactivée ; elle indique
si vous avez la dernière version, et propose le téléchargement sinon.
Hors ligne, rien ne se passe.

### Un logiciel libre, et le soutenir
Rustle3D est libre et open source, sous licence GNU GPL (version 3 ou
ultérieure). Vous pouvez l’utiliser pour tout, y compris un travail
rémunéré, et ce que vous créez avec (patrons, vêtements, images) vous
appartient. Les dons aident à couvrir ses frais (hébergement, matériel de
test, temps de développement) ; rien n’est réservé aux donateurs.

Après un certain temps d’utilisation, l’écran d’accueil affiche parfois une
petite carte qui demande votre soutien : au plus une fois tous les trois
mois, et jamais pendant que vous travaillez sur un projet. **Pas
maintenant** la masque jusque-là ; **Ne plus afficher** la masque
définitivement. Le lien **Soutenir Rustle3D** en bas de l’écran d’accueil
reste dans les deux cas.

### Apprendre
**Apprendre** (en haut à droite) ouvre de courts guides pratiques.
**Montrer** désigne la partie de l’écran où cela se passe ; cela ne modifie
jamais votre projet. Une visite guidée s’affiche au premier lancement.

### Langue
Anglais, français, espagnol, italien ou chinois (simplifié), avec le
bouton de langue de la barre du haut. Les nombres suivent la langue (une
virgule décimale en français, en espagnol et en italien) ; un champ
accepte la virgule comme le point. Le chinois s’affiche avec une police
fournie avec l’application : une pièce nommée en chinois s’affiche dans
toutes les langues.

## Le corps
**Corps › Paramètres du corps…** ouvre les réglages du corps, ses mesures
d’abord : choisissez une taille (modèles femme ou homme, bébé, fille et
garçon) ou saisissez la stature, le tour de poitrine, le tour de taille et
le tour de hanches. Pour un corps de femme, **Bonnet** règle la taille de
la poitrine, de AA à G (lettres européennes : le tour de poitrine dépasse
le tour sous-poitrine de 11 cm pour AA, puis de 2 cm de plus à chaque
lettre : 13 pour A, 15 pour B, 17 pour C…) ; il affiche le bonnet du corps
tant que vous n’en choisissez pas (un B pour les tailles du barème), et
dessous l’écart entre tour de poitrine et tour sous-poitrine.
**Appliquer** ajuste le corps et ferme le panneau. **Apparence**, sous le
modèle, résume l’allure du corps (sa peau et sa coiffure) et ouvre un
volet à droite du panneau, refermé par le même bouton ou sa croix. Là,
**Peau** montre le corps en mannequin gris (par défaut) ou dans l’une de
cinq teintes de peau, de claire à foncée, avec une peau réaliste (lèvres,
joues rosées), des yeux, des sourcils et des cils, et un léger sourire :
cliquez sur une pastille et la vue 3D, les photos, le dossier technique et
les exports 3D l’affichent ; la forme du corps ne change pas. Sur un
corps adulte, **Visage** propose douze visages, tous avec le même léger
sourire, chacun en image sur la tête du corps lui-même : cliquez-en un
pour le donner au corps. **Visage 1** est celui du corps. Le visage ne
change que la tête, de quelques millimètres : les mesures restent les
mêmes, et le tombé rencontre la nouvelle tête (une capuche). Un enfant
garde son propre visage. Avec une
teinte de peau, **Cheveux** propose six couleurs, du noir au gris, puis
aucune coiffure et 42 coiffures en quatre groupes, **Courts**, **Carrés**,
**Longs** et **Attachés**, chacune en image sur la tête du corps
lui-même, dans la couleur choisie : cliquez-en une pour la lui mettre. Les
sourcils prennent la couleur aussi. Sur le mannequin gris, les cheveux et
les sous-vêtements attendent une teinte de peau. Les
cheveux ne sont pas simulés : une capuche les traverse. Avec une teinte de
peau, le corps porte aussi des **Sous-vêtements** : par défaut un
soutien-gorge et un slip pour une femme ou une fille à partir de 11 ans,
un boxer pour un homme, un slip pour un enfant plus jeune, en anthracite.
**Haut** (Soutien-gorge ou Aucun) et **Bas** (Slip, Boxer ou Aucun) en
choisissent d’autres, six pastilles la couleur, et l’interrupteur les
masque ou les affiche ; le bouton cintre en haut à droite de la vue 3D
fait de même en un clic. Les sous-vêtements sont peints sur la peau : ils
ne changent rien au drapé, et les photos, le dossier technique et les
exports 3D les montrent comme la vue 3D. Un corps importé prend la teinte
comme une couleur unie, sans visage, cheveux ni sous-vêtements.
Enregistrez vos propres modèles. Le vêtement
se drape sur le nouveau corps : changer le corps (ou la taille affichée,
voir Les tailles) pendant que le vêtement tombe relance le tombé autour de
lui. Sous les mesures, le panneau indique la taille qu’elles donnent dans
le barème (**Taille la plus proche : 40 (Femme)**), dans votre système de
tailles ; le sélecteur **cm | in** affiche les mesures en centimètres ou
en pouces. L’avatar prend vos mesures au centimètre près, jusqu’au 54 femme ou au
60 homme ; au-delà, ses bras toucheraient son corps, et il reste plus petit
que demandé (un 56 femme d’environ 5 cm).

### Mettre l'avatar en pose
L'avatar peut se tenir dans une pose au lieu de la pose de repos : un
genou plié à fond, une jambe levée, le dos penché, les bras baissés. La
pose est enregistrée avec le projet. Il n'y a pas encore de panneau pour
elle : un agent IA ou un script la règle avec `avatar.set_pose` (angles
des articulations en radians, ou une pose prête : `standing`,
`arms_down`, `knee_bent_left`, `knee_bent_right`, `sitting`) et remet le
corps au repos avec `avatar.reset_pose`. Un angle au-delà de ce qu'un
corps peut faire est refusé, avec sa plage.

Le vêtement est placé et coupé sur le corps debout comme toujours ;
quand vous le drapez, il se ferme d'abord sur le corps debout, puis
l'avatar prend la pose en deux secondes et le tissu suit les membres.
Laissez le drapé tourner quelques secondes de plus pour qu'il se pose.
La vue 3D, les photos et les exports montrent le corps en pose. Un
mouvement (Marche…) choisi pour un drapé part du corps debout, pas de la
pose. Un corps importé prend la pose avec son squelette, comme quand il
bouge. La pose assise ne dessine pas de chaise : le tissu sous l'assise
tombe comme il le ferait dans le vide.

### Les enfants
Choisissez **Enfant** en haut du panneau Corps et saisissez l’**Âge** de
l’enfant en années (de 0 à 18), puis **Fille** ou **Garçon**. L’avatar
prend les proportions d’un enfant de cet âge (une tête plus grosse, des
jambes plus courtes), puis votre stature, votre tour de poitrine, de
taille et de hanches. Les modèles donnent les tailles courantes : bébés
de 3, 6, 12, 18 et 24 mois, filles et garçons de 2, 3, 4, 5, 6, 8, 10, 12
et 14 ans. Les modèles de vêtements sont tracés et placés sur le corps de
l’enfant : les hauts partent de son cou, les pantalons montent jusqu’à son
entrejambe. Un enfant de plus de 14 ans ressemble à mi-chemin entre un
enfant et un adulte.

Les modèles faits pour les enfants (sous **Bébés et enfants** dans la
bibliothèque, et sur l’écran d’accueil) :
- **Body bébé** : en jersey, manches courtes, fermé sous l’entrejambe
  (cousu : les boutons-pression ne sont pas encore disponibles), avec ses
  tours de cuisse.
- **Pyjama** : un haut à manches longues froncées aux poignets et un bas
  ample à taille élastique, ajoutés comme deux vêtements, le haut sur le
  bas. **Haut de pyjama** et **Bas de pyjama** en ajoutent un seul.
- **Ensemble de jogging** : un jogging et un **sweat** porté par-dessus,
  deux vêtements aussi. Le sweat (le sweat à capuche sans sa capuche) est
  aussi sous Hauts.

Les tailles d’un ensemble sont celles de son haut ; le bas prend la même
taille et les mêmes hanches, et sa propre longueur. Chaque vêtement d’un
ensemble se modifie, se colore et se gradue séparément.

### Plus de mesures
Sous **Plus de mesures**, dans le même panneau, il y en a seize autres, en
trois groupes : **Torse** (tour de cou, carrure dos, longueur d’épaule,
tour sous-poitrine, longueur taille dos et devant, hauteur de taille, hauteur de hanches,
montant), **Bras** (longueur de bras, tour de bras, tour de poignet) et
**Jambes** (entrejambe, tour de cuisse, tour de genou, tour de cheville).
Chacune a une petite figure qui montre où passe le mètre. Vous n’êtes jamais
obligé de les remplir : tant que vous ne saisissez pas la vôtre, chacune est
estimée d’après la stature, le tour de poitrine, le tour de taille et le
tour de hanches (affichée en gris, marquée « estimée »). Saisissez une
valeur et appuyez sur Entrée (ou quittez le champ) pour utiliser la vôtre ;
la flèche circulaire ramène l’estimation. Changer de modèle de corps ou les
quatre mesures garde celles que vous avez saisies.

L’avatar prend votre tour de cou, votre carrure dos, votre longueur de
bras, votre tour de bras, votre longueur taille dos, votre hauteur de
hanches, votre entrejambe et votre tour de cuisse, et le tour
sous-poitrine d’une femme (sa poitrine grossit ou diminue pour que le tour
de poitrine reste celui que vous avez saisi ; le buste sous elle ne
descend pas sous le tour de taille : avec 73 cm de tour de taille, un tour
de poitrine de 90 cm prend au plus un bonnet D, et demander plus laisse la
poitrine telle qu’elle est pour un D). Les autres (tour de
poignet, de genou, de cheville, longueur taille devant, hauteur de taille,
montant) dimensionnent les patrons mais ne changent pas le corps 3D. Quand
l’avatar ne peut pas atteindre une valeur que vous avez saisie, la ligne
indique ce qu’il mesure. Les modèles s’en servent : la manche de la chemise
mesure votre longueur de bras moins 2 cm (poignet compris), celle du
T-shirt 40 % de celle-ci, et les deux encolures suivent votre tour de cou.

### Votre propre corps : un scan ou un personnage
**Corps › Importer un corps…** drape sur un corps à vous : le scan 3D d’un
client, un personnage créé dans un autre logiciel. Choisissez un fichier
OBJ, glTF, GLB, PLY ou STL (un glTF doit garder ses données dans un seul
fichier : enregistrez-le en GLB s’il est accompagné d’un .bin ; PLY et STL
sont les formats de la plupart des scanners corporels). Vous devez avoir le
droit de l’utiliser ; il est copié dans le dossier `avatars` du projet et
n’en sort jamais.

Un corps dans un autre format, comme FBX, s’ouvre dans Blender (gratuit) :
utilisez **File › Import** pour son format, puis **File › Export › glTF
2.0** et choisissez **glTF Binary (.glb)**. Laissez **Skinning** coché si
le corps a un squelette.

Rustle3D déduit les unités (mètres, centimètres, millimètres ou pouces,
d’après une stature plausible), le sens du haut et la direction dans
laquelle le corps regarde (ses orteils pointent vers l’avant), le pose sur
le sol et affiche la fenêtre **Vérifier le corps**. Elle liste ce qui peut
poser problème au drapé :
- des trous dans la surface (un scan ouvert sous les pieds ou au cou), des
  arêtes partagées par plus de deux triangles, des parties détachées : le
  corps se drape quand même, les trous sont refermés pour le tissu au
  mieux ;
- une stature qui ne paraît pas humaine, un corps couché ou tourné vers
  l’arrière : corrigez-y les **Unités**, l’**Axe vertical** ou la
  **Rotation** ;
- des triangles tournés vers l’intérieur, qui sont retournés pour vous.
Le bouton Corps affiche un point tant que quelque chose mérite un coup d’œil.

Les **points de placement** indiquent au drapé où se trouvent la poitrine,
la taille, les hanches et l’entrejambe, ainsi que les épaules, les coudes,
les poignets, les cuisses et les tibias : les manches s’enroulent autour
des bras grâce à eux, les jambes de pantalon autour des jambes. Ils sont
placés pour vous sur les corps debout, bras le long du corps ou en pose A.
**Corps › Afficher les points de placement** les dessine dans la vue 3D ;
faites-en glisser un pour le déplacer (dans le plan qui vous fait face), ou
saisissez sa position dans la fenêtre Vérifier le corps. Un point hors du
corps s’affiche en rouge. Déplacer le point de la poitrine, de la taille ou
des hanches mesure de nouveau le corps à cet endroit : ces mesures
dimensionnent les modèles. **Replacer** remet chaque point là où Rustle3D
le placerait.

**Corps › Revenir au corps intégré** revient au corps intégré, avec les
mesures prises sur le vôtre.

Un corps importé bouge comme le corps intégré : **Mouvement** le fait
marcher, se tourner, lever les bras, attendre ou jouer un mouvement
capturé. Il se tient comme dans son fichier jusqu’au début du mouvement,
puis le rejoint en une seconde. Si le fichier a un squelette (un
personnage de jeu), le corps bouge avec lui ; sinon Rustle3D place un
squelette d’après les points de placement (la fenêtre Vérifier le corps
indique lequel). Sur un corps debout en pose T, placez d’abord les points
des épaules, des coudes et des poignets sur les bras levés : le squelette
les suit, et un coude qui plie au mauvais endroit veut dire que son point
est mal placé.

## Le patron (2D)

La vue de gauche est le plan de travail du patron : glissez un endroit vide
pour vous déplacer, molette ou pincement pour zoomer.
En bas à gauche, **Voir toutes les pièces** ramène tout le patron à l’écran,
et **Ranger les pièces** les dispose côte à côte en rangées, sans
chevauchement, au plus serré dans la forme choisie : un carré, la forme de
la fenêtre ou celle d’une page A4, en portrait ou en paysage. Ranger ne fait
que mettre de l’ordre sur le plan : le vêtement tombe de la même façon, et
**Annuler** remet les pièces en place. Le bouton **#** à côté écrit le
numéro de chaque couture, dans sa couleur, près de ses deux côtés (le même
numéro sur les deux), et les masque à nouveau.
La barre d’outils est sur sa
gauche, en quatre sections séparées par un trait : dessin, mesure, couture
et fournitures. Un bouton avec un petit coin ouvre un menu d’outils
apparentés (le dernier utilisé reste sur le bouton).

| Outil | Touche | Ce qu’il fait |
|---|---|---|
| Sélection | V | Cliquez une pièce, un coin, un bord, un cran ou une ligne de construction (⌘-clic ou ⇧-clic en ajoute d’autres, ou en retire un) ; glissez une pièce pour la déplacer ; glissez un coin ou un bord pour déformer la pièce ; une pièce sélectionnée a un cadre : glissez l’un de ses coins pour mettre la pièce à l’échelle, la poignée ronde au-dessus pour la faire pivoter (⇧ tourne par pas de 15°, ou met à l’échelle dans les deux sens à la fois) ; un bord courbe choisi, ou un coin entre deux courbes, montre ses poignées : glissez-les pour infléchir la courbe (un point lisse garde ses deux poignées alignées) |
| Formes → Rectangle | R | Ajoute une pièce rectangulaire ; comme toutes les formes, elle arrive sélectionnée, avec l’outil Sélection actif |
| Formes → Ellipse | E | Ajoute un cercle ou une ellipse de la largeur et de la hauteur saisies |
| Formes → Jupe soleil | | Ajoute les pièces d’une jupe soleil complète, demi ou quart, d’après le tour de taille et la longueur de jupe |
| Ligne | P | Cliquez les coins d’une nouvelle pièce ; glissez depuis le dernier coin pour un arc qui prolonge le bord précédent ; cliquez le premier coin ou appuyez sur Entrée pour fermer ; Échap annule |
| Courbe | C | Cliquez pour un coin, glissez pour un point lisse ; cliquez le premier point ou appuyez sur Entrée pour fermer. Ligne et Courbe complètent le même contour : passez de l’une à l’autre pendant le tracé |
| Modifier les courbes → Courber | B | Cliquez un bord, puis glissez ses deux poignées pour le courber |
| Modifier les courbes → Redresser | L | Cliquez un bord courbe pour le rendre droit |
| Modifier les courbes → Ajouter un point | A | Cliquez un bord pour y ajouter un point (la courbe garde sa forme) |
| Modifier les courbes → Arc | | Cliquez un bord, saisissez de combien il se bombe : il devient un arc de cercle |
| Couper | K | Cliquez (ou glissez, pour une courbe) une ligne à travers une pièce, de l’extérieur à l’extérieur, puis Entrée : la pièce devient deux pièces cousues le long de la ligne |
| Trou | | Sélectionnez une pièce, cliquez les coins d’un trou à l’intérieur, Entrée : le trou est découpé dans le tissu |
| Dessiner | D | Glissez sur une pièce, dans le patron ou sur le vêtement en 3D : la ligne arrive sur le patron |
| Ligne de construction | G | Cliquez deux points : une ligne qui traverse le plan de travail, comme repère de tracé (jamais coupée ni cousue) ; cliquez-la et appuyez sur Suppr pour la retirer |
| Cote | T | Cliquez un bord, deux coins ou deux bords, puis là où va la cote ; tapez sa valeur (ou une formule) directement à cet endroit |
| Cran | N | Cliquez le bord où placer le cran |
| Pinces et plis → Pince | | Cliquez le bord où va la pince, saisissez sa largeur et sa longueur : elle est tracée, pliée et cousue |
| Pinces et plis → Pli | | Cliquez le bord où commence le pli, saisissez sa profondeur (et sur quelle longueur il est piqué), plat ou creux : il est plié et cousu |
| Coudre | S | Cliquez un bord ou une ligne, puis celui ou celle auquel le coudre ; glissez le long de l’un d’eux pour n’en coudre qu’une partie ; ⌘-cliquez plusieurs bords à la suite pour les coudre comme un seul côté |

**Agrandir une vue** : le bouton en haut à droite du plan de travail ou de
la vue 3D (ou **M** avec le pointeur dessus) donne à cette vue la place des
deux ; le même bouton, ou M à nouveau, ramène les deux vues. Tant que la vue
3D est masquée, un tombé en cours se met en pause et reprend quand la vue
revient (un tombé que vous avez mis en pause vous-même reste en pause) ;
lancer le tombé (Espace) ramène la vue 3D. Le plan de travail garde son
zoom.

Autres touches : **⌘Z** annuler, **⇧⌘Z** rétablir (aussi Ctrl+Y sous
Windows et Linux), **Retour arrière/Suppr** supprime la sélection (un seul
coin choisi : ce point ; une ligne de construction choisie : cette ligne ;
pendant un tracé : le dernier point posé), **Échap** annule un tracé.

**Magnétisme** : pendant que vous tracez (Ligne, Courbe, Couper, Trou,
Ligne de construction) ou faites glisser un coin, le point se cale sur ce
qui est près du pointeur : un coin, un point du contour en cours, le milieu
d’un bord, le croisement de deux lignes, un bord, une ligne de
construction, un axe de symétrie. Une petite étiquette indique sur quoi il
s’est calé.

**S’aligner** : passez le pointeur sur un coin (de n’importe quelle pièce,
ou du contour en cours), puis éloignez-vous : quand vous êtes à sa hauteur
ou juste au-dessus ou en dessous, une ligne pointillée le relie au pointeur
et le point se cale sur cette ligne. Le premier et le dernier point du
contour comptent aussi. À la hauteur d’un coin et juste sous un autre, le
point se cale au croisement des deux pointillés : le quatrième coin d’un
rectangle. Avec Ligne et Courbe, le nouveau bord se cale aussi d’équerre
avec le bord précédent (un petit carré dans l’angle) ou parallèle à un
autre bord droit du contour (deux traits sur chacun).

**Longueur et angle** : le bord en cours de tracé affiche sa longueur et
son angle (0° vers la droite, 90° vers le haut) au-dessus du pointeur.
Appuyez sur **Tab** pour les taper : Entrée place le point suivant, Tab
passe d’un champ à l’autre, Échap les ferme.

**Fermer** : dès que le contour peut se fermer, amener le pointeur sur son
premier point montre la pièce remplie et affiche Fermer ; un clic à cet
endroit crée la pièce. Ce que le tracé montrait est conservé : un bord
tracé horizontal reste horizontal, un bord tracé vertical reste vertical,
les bords d’équerre et parallèles le restent, et les points lisses restent
lisses quand vous faites glisser un coin plus tard. De petits signes les
montrent sur la pièce ; retirez-en un des contraintes de la pièce dans
l’inspecteur pour le libérer.

**Déplacer, faire pivoter et mettre à l’échelle une pièce** : avec
Sélection, faites glisser la pièce (loin de ses coins et de ses bords) pour
la déplacer ; sa place sur le patron ne change ni l’endroit où elle pend
sur l’avatar, ni la façon dont elle tombe. Une pièce sélectionnée montre un cadre : faites glisser l’un
de ses coins pour mettre la pièce à l’échelle (le coin opposé reste en
place ; maintenez ⇧ pour garder ses proportions), ou la poignée ronde
au-dessus pour la faire pivoter autour de son milieu (maintenez ⇧ pour des
pas de 15°). Pour une valeur exacte, **Pivoter** et **Échelle** dans la
barre d’actions (la pièce sélectionnée, rien de choisi dessus) demandent un
angle ou des pourcentages en largeur et en hauteur ; **Symétrique** y
ajoute une copie symétrique qui suit la pièce, et **Supprimer** la
supprime. Les lignes, épingles, boutons, trous et le droit-fil suivent la
pièce, et chaque modification est une étape que vous pouvez annuler. Une
copie symétrique liée pivote et se met à l’échelle avec sa source, mais se
déplace seule : déplacer une pièce n’en déplace jamais une autre, et une
copie déplacée emporte ses boutons et ses boutonnières. Une
pièce dont les cotes ou les contraintes ne pourraient pas suivre (un bord
horizontal tourné de 30°, une cote à formule lors d’une mise à l’échelle)
le signale : retirez-les d’abord.

**Nommer une pièce** : sélectionnez-la ; dans l’inspecteur, cliquez le
crayon à côté de son nom (ou double-cliquez sur le nom), tapez le nouveau
nom et appuyez sur Entrée. Échap garde l’ancien nom. Renommer est une étape
que vous pouvez annuler.

**Demi-pièces** : avec Ligne ou Courbe, activez **Demi-pièce** (en haut
à gauche du plan de travail) et tracez la moitié d’une pièce symétrique, en
finissant là où vous avez commencé, sur la ligne médiane : le bord qui la
ferme est l’axe, et l’autre moitié apparaît, en miroir. Modifiez la moitié
que vous avez tracée ; l’autre suit (points, courbes, crans) et l’axe est
dessiné en trait mixte. Coutures et crans peuvent aller sur l’une ou
l’autre moitié. Une pièce existante peut être dépliée de la même façon sur
l’un de ses bords droits (**Déplier ici** dans la fiche du bord), et
**Séparer les moitiés** dans l’inspecteur rend les deux moitiés de nouveau
ordinaires.

**Étapes longues** : ouvrir un projet, ajouter un modèle, choisir des
tailles, changer les mesures du corps, importer, exporter et lancer le
tombé peuvent prendre quelques secondes (ajuster le corps à de nouvelles
mesures prend à lui seul environ deux secondes). L’application reste
réactive : une carte indique ce qu’elle fait, avec une barre montrant les
tailles en cours de tracé quand elle sait combien de temps cela prendra.
**Arrêter** sur la carte annule un modèle ou une gamme de tailles ; rien
n’est modifié. Quand la vue 3D a besoin d’un corps aux nouvelles mesures,
elle continue d’afficher l’ancien, avec « Ajustement du corps… » en bas,
jusqu’à ce que le nouveau soit prêt.

**Copier et coller** : **⌘C** copie les pièces sélectionnées, **⌘V** les
colle, dans le même projet ou dans un autre (ouvrez-le depuis l’écran
d’accueil et collez). Les pièces viennent avec ce qui leur appartient : les
coutures entre elles, leurs crans, lignes internes, épingles, élastiques,
surpiqûres, entoilages, matelassages, boutons, fermetures éclair, cotes,
leur gradation (quand le projet a les mêmes tailles) et les liens de
symétrie entre elles. Les pièces collées arrivent à droite des autres et sont
sélectionnées. Collées dans un autre projet, elles gardent leur place
autour du corps, prêtes à draper ; collées à côté de leurs originaux, elles
restent hors du corps jusqu’à ce que vous les placiez dans l’inspecteur,
pour ne pas commencer à l’intérieur de ceux-ci.

**Annuler et l’historique** : survolez la flèche annuler ou rétablir pour
voir ce qu’elle annulera ou rétablira (« Annuler Déplacer le point »). Un
geste entier est une seule étape : le glissement d’un coin, d’un bord ou
d’une poignée de courbe, une pièce déplacée autour du corps, un modèle
ajouté. Annuler sélectionne les pièces qui ont changé, pour que vous voyiez
ce qui est revenu. Le bouton horloge à côté des flèches liste chaque étape
depuis l’ouverture du projet, la plus récente en premier : cliquez-en une
pour revenir juste après elle (les étapes suivantes restent listées, en
grisé, jusqu’à ce que vous changiez autre chose) ; cliquez **Ouverture**
pour revenir au début.

### Mesurer et fixer les dimensions
- Cliquez un bord : l’inspecteur affiche sa **longueur**. Saisissez-en une
  nouvelle (ou glissez le curseur) ; le bord cousu en face suit, pour que la
  couture reste juste. **Mettre l’autre côté à cette longueur** égalise
  les deux côtés d’une couture.
- Cliquez un coin, puis **⌘-clic** sur un autre : l’inspecteur affiche la
  distance entre eux. Saisissez une nouvelle distance : le second coin se
  déplace le long de la ligne.
- Un bord courbe peut redevenir droit avec **Redresser** dans sa fiche, ou
  devenir un arc de cercle avec **Arc**.

### Contraintes et cotes
Les contraintes gardent une pièce comme vous la voulez pendant que vous
changez le reste. Choisissez ce qu’il faut contraindre sur le plan de
travail avec Sélection : des coins, des bords, des crans ou des lignes de
construction, sur une pièce ou plusieurs ; ⌘-clic (ou ⇧-clic) en ajoute
un, ou le retire. La **barre d’actions**, la rangée au-dessus du patron et
du vêtement, indique ce qui est choisi (**Aucune sélection** en grisé quand
rien ne l’est) et propose ce qui convient, chaque bouton nommé sous son
icône (survolez-le pour voir ce qu’il fait) :
- une pièce seule (rien de choisi dessus) : **Pivoter**, **Échelle**,
  **Symétrique** ; **Joindre**, **Découper** (voir plus bas) ;
  **Supprimer** ;
- plusieurs pièces : **Supprimer** ;
- un coin : **Fixe** (il reste en place pendant que le reste s’ajuste),
  **Lisse** (pas d’angle à cet endroit : les courbes y passent sans
  cassure) ou **Coin**, **Retirer le point** ;
- deux coins : **Largeur** (en travers), **Hauteur** (de haut en bas),
  **Distance** (en ligne droite), **Joints** (au même endroit, pour des
  coins de deux pièces) ;
- un bord : **Longueur**, **Horizontale**, **Verticale** ;
- deux bords : **Angle**, **Même longueur**, **Parallèles**, **D’équerre** ;
- trois bords ou plus : **Même longueur** ou **Parallèles**, tous comme le
  premier choisi ;
- un coin et un bord : **Sur l’arête** ;
- un cran : sa distance **Depuis le début** ou **Depuis la fin** de son
  bord (il la garde quand le bord change), **Supprimer le cran** ;
- une ligne de construction : **À l’horizontale**, **À la verticale**
  (tournée autour de sa première extrémité), **Supprimer la ligne** ;
- un coin et une ligne de construction : **Distance à la ligne**, **Sur la
  ligne**. Les lignes de construction sont le cadre à partir duquel vous
  tracez : déplacez une ligne et les coins posés dessus, ou à une distance
  d’elle, suivent. Déplacer une pièce n’emporte que les lignes utilisées
  par ses seuls coins.

Une cote (largeur, hauteur, distance, longueur, angle, distance d’un cran,
distance à une ligne) garde la valeur qu’a le dessin, et son champ de
valeur s’ouvre aussitôt sur le plan de travail : tapez la valeur (ou une
formule) et appuyez sur Entrée, ou Échap pour la garder.

Avec **Cote** (T), vous posez une cote directement sur le patron : cliquez
un bord (sa longueur), un coin puis un autre coin (la distance entre eux)
ou deux bords (l’angle entre eux), puis cliquez là où va la cote. Entre
deux coins, la tirer au-dessus ou en dessous d’eux donne une **largeur**,
à côté une **hauteur**, entre les deux la distance en ligne droite ; la
valeur suit le pointeur. Un champ s’ouvre là où vous avez cliqué : tapez la
valeur (ou une formule) et appuyez sur Entrée, ou Échap pour garder la
valeur actuelle.

Les contraintes et les cotes de chaque pièce sont dessinées sur le plan de
travail (celles de la pièce sélectionnée plus vives). Faites glisser
l’étiquette d’une cote pour la déplacer (seule l’étiquette bouge) ;
cliquez-la pour taper une nouvelle valeur. Les contraintes de la pièce
sélectionnée sont listées sous **Contraintes** dans l’inspecteur, une cote
sous son nom si elle en a un. Saisissez une nouvelle valeur pour une distance, une longueur
ou un angle : la pièce est redessinée pour que cette valeur et toutes les
autres contraintes soient respectées, en bougeant le moins possible ;
l’autre moitié d’une demi-pièce suit. Faites glisser un coin : il reste là
où vous le lâchez et ce qui lui est contraint suit. Si les contraintes ne
peuvent pas toutes être respectées, la modification est refusée et rien ne
bouge ; une contrainte non respectée s’affiche en rouge. L’inspecteur
indique aussi de combien de façons la pièce peut encore bouger (la déplacer
ou la tourner d’un bloc compte, sauf si un coin est fixe), et avertit quand
certaines contraintes en répètent d’autres.

### Pinces, plis, trous, joindre des pièces
- **Pince** (groupe Pinces et plis, avec les outils de couture) : cliquez le bord où va la pince et saisissez
  sa largeur au bord et sa longueur. Elle est tracée, pliée et cousue en
  une seule étape : quand le vêtement tombe, la pince se ferme.
- **Pli** : cliquez le bord où il commence, saisissez sa profondeur et
  choisissez plat (une pliure) ou creux (deux pliures opposées). Un pli plat
  prend deux fois sa profondeur le long du bord. Avec « Piqué sur », les
  pliures sont aussi cousues sur cette longueur dans la pièce. Des crans
  marquent les lignes de pliure.
- **Trou** (avec les outils de dessin) : sélectionnez une pièce, puis cliquez les coins du trou à
  l’intérieur et appuyez sur Entrée. Il n’y a pas de tissu dans un trou ;
  ses bords peuvent être cousus (une parementure) comme les autres.
- **Joindre ou découper** : avec une pièce sélectionnée, **Joindre** ou
  **Découper** dans la barre d’actions liste les autres pièces : choisissez-en
  une. **Joindre** fait une
  seule pièce des deux (elles doivent se chevaucher), **Découper** découpe
  l’autre pièce dans celle-ci (une encoche dans son bord, ou un trou quand
  elle est à l’intérieur). L’autre pièce disparaît. Une pièce cousue, en
  miroir ou symétrique doit d’abord être décousue ou déliée.
- **Embu** : la fiche d’une couture (cliquez un bord cousu) a un réglage
  **Embu** : de combien un côté est censé être plus long, résorbé par embu
  (une tête de manche). Seule une différence au-delà de l’embu est
  signalée.
- Les coutures sur une partie d’un bord, sur plusieurs bords à la suite
  (les côtés et le fond d’une poche) ou sur une ligne interne (une poche
  plaquée sur sa ligne de placement, une nervure) se font avec **Coudre** :
  voir La couture ci-dessous.

### Formules : des patrons sur mesure
Une distance, une longueur ou un angle peut suivre le corps : tapez une
formule à la place de sa valeur (ou cliquez **ƒ** à côté), comme
`waist / 4 + 10 mm` ou `hips / 4 + ease`. Les formules utilisent les
mesures du corps (`height`, `bust`, `waist`, `hips`, et les autres par
leur nom : `neck`, `shoulder_width`, `shoulder_length`, `underbust`,
`back_waist_length`, `front_waist_length`, `waist_height`, `hip_height`,
`crotch_depth`, `arm_length`, `upper_arm`, `wrist`, `inside_leg`, `thigh`,
`knee`, `ankle`), des nombres avec leur unité (`mm`, `cm`, `in`), `+ − * /`, des parenthèses, `min` et `max`, et
vos propres **variables** (sans rien sélectionner : la section
**Variables** de l’inspecteur ; **+** en ajoute une, comme `ease = 2 cm`,
cliquez-en une pour la modifier). Une longueur demande une unité :
`waist / 4 + 10` est refusé, `waist / 4 + 10 mm` est accepté ; le message
dit ce qui ne va pas.

Une cote peut avoir un **nom** (le bouton étiquette à côté d’elle dans la
liste de l’inspecteur) : les formules l’utilisent alors comme une
variable, sa formule si elle en a une, sinon sa valeur. Nommez la longueur
de l’emmanchure `armhole` et donnez à la longueur de la tête de manche la
formule `armhole + 1.5 cm` : la tête de manche suit quand l’emmanchure
change. Renommer une cote modifie les formules qui l’utilisent.

Quand vous changez les mesures du corps ou une variable, chaque pièce à
formules est redessinée en conséquence. Avec des **tailles**, chaque taille
est tracée avec ses propres mesures : les coins que les formules déplacent
sont gradés par elles (et ne peuvent pas être gradés à la main) ; le reste
garde ses règles de gradation. Videz la formule pour garder la valeur telle
quelle.

### Un patron coupé sur votre corps
Pour des leggings, une combinaison moulante ou des manches en latex,
les pièces peuvent être coupées sur le corps de l’avatar lui-même au
lieu d’être dessinées à partir de mesures. Demandez à un assistant (ou
à un script) `pattern.from_body` : il aplatit la surface du corps en
pièces qui épousent exactement ce corps, les coud, les place autour de
lui et leur donne un jersey, prêtes pour **Simuler**.

- **Ce qu’il coupe** : `legs` (de la cheville à la taille), `torso`
  (jusqu’aux aisselles ; avec les jambes, ce sont les mêmes pièces qui
  montent) et `arms` (une manche chacune, du poignet à l’aisselle).
  Les trois par défaut. Les jambes et le buste font un devant et un dos
  pour chaque côté, cousus aux côtés, aux entrejambes et au milieu devant
  et dos ; une manche se ferme sous le bras. Les manches ne sont pas
  cousues au buste (il n’y a pas encore d’emmanchure), et il n’y a ni
  col, ni pieds, ni mains.
- **Plus serré que le corps** : `reduction_circumference_pct` et
  `reduction_length_pct` (0 à 30, 10 chacun sauf avis contraire)
  rendent les pièces plus petites que le corps, autour et dans la
  longueur, pour qu’un tissu extensible serre. Pour un jersey, 10 est un
  bon début ; un latex ou un tissu très extensible en demande plus.
- **Combien ça déforme** : un corps n’est pas plat, donc chaque pièce est
  un peu étirée ou comprimée. `pattern.from_body_preview` indique, sans
  rien ajouter, la taille de chaque pièce, son écart aux longueurs et aux
  aires réelles du corps, et les deux longueurs de chaque couture.
- Par défaut le patron est coupé sur le corps debout, jambes droites :
  pliez le genou ensuite et le tissu suit, comme des leggings. Avec
  `from_pose: true` il est coupé sur le corps tel que la pose le tient
  (un genou plié) : le devant du genou est coupé plus long, l’arrière plus
  court. Le drapé d’un genou entièrement plié (2,4 rad) n’est pas encore
  bon : le tissu reste au-dessus du genou et se froisse à la cheville.

### Couper une pièce
Avec **Couper** (K), tracez une ligne à travers une pièce, en partant et en
finissant à l’extérieur, puis appuyez sur Entrée. Vous obtenez deux pièces,
cousues ensemble le long de la coupe, la nouvelle légèrement décalée. Les
crans, les lignes et les épingles suivent la pièce sur laquelle ils sont ;
une couture traversée par la coupe est partagée en deux, et les coutures
posées sur une partie du bord (une capuche cousue à chaque moitié d’une
encolure) suivent leur moitié. Un élastique ou une surpiqûre le long d’un
bord coupé est gardé sur les deux moitiés. Les deux pièces
commencent le tombé là où était la pièce entière. Une pièce qui a une copie
miroir liée doit d’abord être déliée.

## La couture
- Avec **Coudre** (S), choisissez un côté, puis le côté auquel le coudre.
  Le bord ou la ligne sous le pointeur s’allume. Un côté est :
  - un bord ou une ligne interne : cliquez-le ;
  - une partie de l’un d’eux : glissez le long, de là où la couture
    commence à là où elle finit (les extrémités s’accrochent aux coins, aux
    crans et aux extrémités des autres coutures) ;
  - plusieurs bords à la suite (les côtés et le fond d’une poche) :
    ⌘-cliquez chacun d’eux, dans n’importe quel ordre, puis cliquez le
    dernier ou appuyez sur Entrée.

  Échap recommence. Des flèches assorties sur les deux côtés montrent
  comment ils se joignent ; une différence de longueur est signalée en
  rouge. Si la couture paraît vrillée, inversez-la dans la fiche du bord.
  Un bord cousu au même bord de sa copie symétrique (un milieu devant ou
  dos) s’y joint extrémité contre extrémité correspondante.
- **Froncée** : dans la fiche d’un bord, une couture peut être froncée : le
  côté le plus long est froncé régulièrement sur le plus court (une jupe sur
  une ceinture, une tête de manche). Le rapport est affiché (par exemple
  2 : 1).

## Boutons et fermetures éclair
- **Bouton** (dans le menu **Fournitures** de la barre d’outils) : cliquez
  là où va le bouton, puis là où il se boutonne, sur la pièce qui croise
  par-dessus : ce point est le bout de la boutonnière où le bouton se loge.
  Le plan de travail dessine le bouton à sa taille (11 mm sauf si vous la
  changez) et la boutonnière comme une fente qui part vers l’intérieur de
  la pièce. Un poignet se boutonne sur lui-même : cliquez les deux points
  sur le poignet.
- **Fermeture éclair** (menu Fournitures) : cliquez un bord près du bas de
  la fermeture, puis le bord sur lequel elle se ferme. La fermeture court
  le long des deux bords ; un bord cousu ne peut pas recevoir de fermeture
  (et un bord à fermeture ne peut pas être cousu). Sur le plan de travail,
  une fermeture est une bande couleur laiton, pleine là où elle est fermée,
  en pointillés là où elle est ouverte.
- Sélectionnez une pièce : sa fiche liste ses boutons, ses boutonnières et
  ses fermetures. Désactivez un bouton pour le déboutonner (ou **Tout
  déboutonner**), faites glisser le curseur **Ouverte** d’une fermeture ou
  saisissez de combien elle est ouverte depuis le haut, et retirez
  une fourniture avec son ×. Cliquez le vêtement dans la vue 3D pour y
  choisir la pièce.
- En 3D, un bouton boutonné maintient les deux pièces ensemble et une
  fermeture se ferme comme une couture jusqu’à son curseur. Boutonnez,
  déboutonnez ou ouvrez une fermeture pendant que le vêtement tombe : elle
  s’ouvre ou se ferme en une fraction de seconde, sans tout recommencer.
  Les boutons apparaissent comme de petits disques sombres sur le tissu,
  une fermeture comme une bande couleur laiton, dans la vue 3D et sur les
  photos.
- Le modèle chemise a un empiècement dans le dos, sa couture surpiquée, et
  son col et ses poignets sont entoilés (voir Détails de montage).
- Le modèle chemise arrive boutonné : boutons sur un devant, boutonnières
  sur l’autre (gauche sur droite sur un corps masculin, droite sur gauche
  sinon), un sur chaque poignet. Le pantalon a une braguette à fermeture
  éclair de 18 cm, fermée.

## Élastique et smocks
- **Élastique** : choisissez un bord d’une pièce, puis **Élastique** dans
  la barre d’actions. Indiquez la longueur de l’élastique au repos, en part
  du bord (75 % sauf si vous la changez : un bord de 40 cm prend un
  élastique de 30 cm), et sa largeur (plus il est large, plus il tire). Le
  patron le montre comme un zigzag vert le long du bord.
- **Smocks** : choisissez le bord que suivent les rangs, puis **Smocks** :
  combien de rangs, à quelle distance du bord est le premier, l’écart entre
  les rangs et la longueur de l’élastique au repos. Chaque rang traverse
  toute la pièce, et continue de le faire quand vous remodelez la pièce :
  ses extrémités suivent le contour, et un rang que la pièce n’atteint
  plus disparaît. Retirer l’élastique d’un rang retire aussi sa ligne.
- Sélectionnez une pièce : sa fiche **Détails de montage** liste ses
  élastiques, chacun avec sa longueur au repos et sa largeur. Faites glisser
  **Longueur au repos** pour froncer plus ou moins, et retirez-en un avec
  son ×.
- En 3D, le bord se fronce à la longueur de l’élastique pendant que le
  vêtement tombe, le tissu à côté en petits plis. Sur le corps, un
  élastique plus court que le bras ou la taille qu’il entoure y reste
  tendu, comme un vrai.
- L’élastique garde sa part du bord quand le bord change ou dans une autre
  taille ; le dossier technique liste l’élastique que prend chaque
  vêtement, par largeur, et par taille quand le patron est gradé.

## Entoilage
- Sélectionnez une pièce seule, puis **Entoilage** dans la barre
  d’actions : il est thermocollé sur toute la pièce (un col, un poignet).
  Choisissez plutôt un bord, puis **Entoilage**, pour une bande le long de
  celui-ci, de la largeur que vous indiquez (une parementure, une
  ceinture, une patte de boutonnage). Choisissez léger, moyen ou fort.
- Le patron hachure la partie entoilée. La fiche **Détails de montage** la
  liste avec sa surface ; retirez-la avec son ×. Les agents peuvent aussi
  en thermocoller un à l’intérieur d’une ligne fermée tracée sur la pièce,
  et choisir tissé, non tissé ou maille (qui s’étire en largeur avec le
  tissu).
- En 3D, le tissu entoilé est plus lourd et bien plus raide : une bande
  d’entoilage fort tient debout là où le tissu seul se replie.
- Deux entoilages d’une même pièce ne peuvent pas se chevaucher. La
  nomenclature du dossier technique liste l’entoilage par type et par
  poids, avec sa surface.

## Matelassage
- Sélectionnez une pièce seule, puis **Matelassage** dans la barre
  d’actions : la distance entre les piqûres, l’épaisseur du rembourrage,
  et losanges ou canaux. Les agents peuvent aussi régler l’angle des
  piqûres, le grammage du rembourrage, la longueur de point, la couleur du
  fil, et ne matelasser que l’intérieur d’une ligne fermée tracée sur la
  pièce.
- Le patron montre les piqûres comme des points de couture. En 3D et sur
  les photos, la pièce gonfle entre elles, à plat sur les piqûres et à ses
  bords ; elle est plus lourde, plus épaisse et plus raide, et se plie le
  long de ses piqûres.
- La fiche **Détails de montage** le liste ; retirez-le avec son ×.
- Le dossier technique liste le rembourrage (épaisseur, grammage, surface)
  dans la nomenclature et chaque matelassage dans les notes de montage.

## Surpiqûres
- Choisissez un bord d’une pièce, puis **Surpiqûre** dans la barre
  d’actions : combien de rangs (1 à 3), à quelle distance du bord est le
  premier, l’écart entre les rangs, la longueur de point et le fil (fil à
  coudre, ou le fil à surpiquer, plus épais). Les rangs courent à
  l’intérieur de la pièce et s’arrêtent à son contour.
- Pour surpiquer à côté d’une couture (un empiècement, une épaule),
  choisissez le bord de la pièce sur laquelle les points se voient.
- Le fil est d’une teinte plus foncée que le tissu, sauf si vous choisissez
  sa couleur (les agents peuvent régler n’importe quelle couleur). Le
  patron montre les points à leur longueur, dans la couleur du fil (en
  zoom arrière, là où ils seraient trop petits pour être distingués, comme
  un trait) ; le vêtement 3D, ses images et les photos les montrent sur le
  tissu.
- La fiche **Détails de montage** liste les surpiqûres d’une pièce avec la
  couleur de leur fil ; retirez-en une avec son ×.
- Le tissu sous les points se plie un peu moins, comme un bord surpiqué
  reste plus plat.
- Le dossier technique liste chaque surpiqûre à coudre : pièce, longueur,
  rangs, distance du bord, écart, longueur de point et points par pouce,
  fil et couleur ; et chaque élastique avec sa longueur au repos.

## Le tissu et les vêtements
Quand rien n’est sélectionné, le panneau de droite liste les vêtements du
projet : choisissez le tissu de chacun (coton, denim, jersey, soie, laine,
tulle, organza). Le tulle et l’organza sont transparents : le corps et les
vêtements du dessous se voient au travers, moins là où le tissu se
superpose.
Le panneau d’une pièce sélectionnée montre aussi le tissu de son vêtement ;
le changer là change toutes les pièces de ce vêtement.
Le tissu change la façon dont un vêtement tombe et son aspect ; le tombé
suit. (Une couleur personnalisée peut être réglée par un agent ou en ligne
de commande, `garment.set_color` ; pas encore dans l’application.)

Sous le tissu, **Mesurer mon tissu…** fait tomber le vêtement comme un
échantillon de votre propre tissu. Quelques essais à la maison, chacun
facultatif ; ce que vous laissez vide garde la valeur habituelle du tissu :

- **Grammage** : coupez un rectangle (20 × 20 cm ou plus : une balance de
  cuisine pèse au gramme près) et saisissez sa longueur, sa largeur et sa
  masse.
- **Allongement** dans le droit fil, en travers et dans le biais : coupez
  une bande d’environ 5 cm de large, tracez deux repères à 20 cm l’un de
  l’autre et suspendez-la par le haut ; saisissez la largeur de la bande
  et la distance entre les repères, puis cette distance avec jusqu’à trois
  poids accrochés en bas (quelques centaines de grammes : ce que ressent
  un vêtement). Un tissu chaîne et trame bouge à peine : prenez le poids le
  plus lourd, ou laissez l’essai vide si les repères ne bougent pas.
- **Flexion** dans le droit fil et en travers : posez une bande sur une
  table et poussez-la au-delà du bord ; saisissez de combien elle dépasse
  et de combien sa pointe tombe sous le plateau. Poussez-la jusqu’à ce que
  la pointe tombe d’environ la moitié du dépassement : 3 à 5 cm suffisent
  pour une maille souple, qui sur un long dépassement pend tout droit et
  est refusée.

Chaque champ affiche son unité. **Utiliser** en déduit l’allongement, le
cisaillement et la flexion du tissu (la flexion en refaisant votre essai
de table dans la simulation de l’application) et le tombé suit ; la
fenêtre les affiche quand vous la rouvrez, et la carte du vêtement indique
**Tissu mesuré**. Le grammage pesé devient celui du vêtement sous
**À l’achat**. Une mesure incohérente est signalée avec son essai.
**Oublier** revient aux valeurs habituelles du tissu ; choisir un autre
tissu les garde (le tissu donne alors l’aspect et ce que vous n’avez pas
mesuré). Les agents utilisent `garment.measure_fabric`.

Sous le tissu, **À l’achat** décrit le tissu que vous achetez : son
**Grammage** (grammes par mètre carré ; laissé vide, le grammage habituel
de ce tissu, affiché en gris), sa **Laize** (cm, d’une lisière à l’autre)
et son **Prix / m** (pour un mètre de longueur, dans votre monnaie). Le
grammage est aussi ce que pèse le tissu dans le tombé. En dessous, les
totaux du vêtement : combien de pièces, le tissu qu’elles prennent une fois
coupées (avec leurs valeurs de couture) et ce qu’elles pèsent. Avec une
pièce sélectionnée, sa surface, son périmètre, sa surface coupée et sa
masse sont dans l’inspecteur.

Sous le tissu, **Imprimé** pose un imprimé sur le vêtement : aucun, l’un
des quatre imprimés intégrés, dessinés dans la couleur du vêtement
(**Rayures**, **Vichy**, **Pois**, **Sergé**), ou **votre image** (une
photo ou un scan de tissu en PNG ou JPEG ; elle est copiée dans le dossier
`textures` du projet). L’imprimé suit le droit-fil de chaque pièce, à sa
taille réelle, comme un tissu disposé pour la coupe : les rayures
descendent le long des devants, du dos et des manches, selon la direction
du droit-fil de chaque pièce. Réglez la **Largeur du motif** (cm, la
largeur d’un motif de l’imprimé sur le tissu ; la hauteur suit l’image) et
son **Angle au droit-fil** (tournez-le de 45° pour un effet biais).
L’imprimé s’affiche dans la vue 3D, sur les pièces du patron, sur les
photos et dans les exports 3D. Avec une pièce sélectionnée, **Imprimé sur
cette pièce** le décale en largeur ou en hauteur et le tourne sur cette
pièce seulement : pour centrer un motif sur un devant, ou raccorder des
rayures de part et d’autre d’une couture.

Sous l’imprimé, **Relief** est le grain des fils : la lumière accroche
leurs reliefs quand vous zoomez sur le vêtement en 3D et sur les photos.
Chaque tissu a le sien (**Celui du tissu**, le choix habituel) : une toile
pour le coton, le tulle et l’organza, un sergé avec ses côtes en diagonale pour le denim et la
laine, un satin aux longs fils lisses pour la soie, les mailles en V d’un
tricot pour le jersey, tous dessinés à un nombre de fils réel le long du
droit-fil. Choisissez un autre tissage (**Toile**, **Sergé**, **Satin**,
**Jersey**), rendez le tissu **Lisse**, ou apportez **vos cartes** : une
carte de normales, puis, si vous en avez une, une carte de rugosité,
telles que les fournissent les scans de tissu et les sites de matériaux
3D (prenez la carte de normales « OpenGL » quand il y en a deux). Elles
sont copiées dans le dossier `textures` du projet et prennent d’abord la
largeur du motif de l’imprimé ; réglez-la sous **Largeur du motif**.
**Intensité** rend le relief plus doux ou plus marqué (de 0 à 200 %). De
loin, les fils se fondent dans le brillant du tissu, comme en vrai.

En dessous, **Notes** reçoit du texte libre pour qui coud ou produit le
vêtement (entoilage, repassage, surpiqûres, étiquettes). Il est enregistré
quand vous quittez le champ et imprimé dans le dossier technique.

Un projet peut contenir plusieurs vêtements, par exemple un pantalon et une
chemise. Ajoutez-en un depuis la bibliothèque de patrons (**Depuis la
bibliothèque…**, en haut des vêtements) ou un vierge (**Ajouter un
vêtement**) : il arrive comme un vêtement à part entière, porté par-dessus
les autres. La liste va du corps vers l’extérieur ; les flèches portent un
vêtement sous son voisin ou par-dessus. Cliquez l’en-tête d’un vêtement (son
nom) pour replier sa carte, et à nouveau pour la déplier : les flèches
restent sur l’en-tête. L’œil de l’en-tête cache le vêtement dans la vue
3D, carte repliée ou non, pour voir et atteindre ceux qu’il recouvre (une
surjupe sur la robe d’une robe de bal) : il continue de draper et de
toucher les autres, réapparaît là où il est tombé quand vous recliquez
l’œil, et ne peut plus y être attrapé. Les vêtements cachés reviennent
quand le projet est rouvert, et les photos et les exports les montrent
toujours. Pour déplacer une pièce vers un
autre vêtement, choisissez celui-ci dans le menu **Vêtement** de la pièce.
Supprimer un vêtement supprime aussi ses pièces (annuler les ramène).
Pour voir les autres sans l’un d’eux, sortez-le du drapé (le bouton des
couches sur sa carte) : il reste dans le projet et sur le patron, mais
n’est plus drapé ni affiché sur l’avatar ; le même bouton l’y remet.

Les vêtements tombent dans cet ordre, aussi près l’un de l’autre que leurs
tissus sont épais : un vêtement reste par-dessus ceux qu’il recouvre. Pour
rentrer une chemise dans un pantalon, portez-la dessous (les flèches) ;
portée par-dessus, elle tombe à l’extérieur.

### La bibliothèque de patrons
**Depuis la bibliothèque…**, en haut des vêtements, ou **Bibliothèque** dans
la barre du haut, ouvre la bibliothèque de patrons : les patrons intégrés
par type (hauts, bas, robes et jupes, accessoires, bébés et enfants),
chacun avec une image de ses pièces, et **Mes patrons**, ceux que vous
avez enregistrés. Cliquez sur l’un d’eux pour l’ajouter au projet : il
arrive comme un nouveau vêtement, porté par-dessus les autres, tracé pour
l’avatar (et gradué dans chaque taille d’une gamme de tailles).

**Bibliothèque** sur l’écran d’accueil, à côté de Nouveau, ouvre vos
propres patrons sans projet : renommez-les, exportez-les, supprimez-les
ou importez-en un.

Pour garder un vêtement pour d’autres projets, cliquez sur le bouton
signet de sa carte (**Enregistrer dans la bibliothèque**), donnez-lui un
nom et un type. Tout vient avec lui : pièces, coutures, crans, lignes,
élastiques, surpiqûres, entoilage, matelassage, boutons, fermetures
éclair, cotes et formules, tissu, couleur, imprimé et notes. Ajouté à un
autre projet, un vêtement issu d’un modèle, d’un patron Seamly2D ou
Valentina, ou tracé avec des formules est retracé pour le corps de ce
projet, en gardant les modifications faites à ses pièces ; un vêtement
dessiné à main levée arrive tel quel. Vos patrons sont communs à tous les
projets (ils sont rangés avec vos modèles de corps et vos mouvements) ; le
bouton **⋯** de l’un d’eux le renomme, l’exporte en fichier de patron
Rustle3D (`.r3dp`) pour le partager, ou le supprime (les projets où il a
été ajouté gardent leurs vêtements). **Importer…** ajoute un fichier de
patron qu’on vous a envoyé.

L’onglet **En ligne** liste des patrons du site de Rustle3D, libres
d’utilisation, par genre, avec une image de leurs pièces et leurs tailles.
Cliquez sur l’un d’eux pour l’ajouter au projet : il est d’abord téléchargé
dans **Mes patrons**, si bien que vous pouvez le réutiliser sans connexion,
le renommer ou l’exporter comme les vôtres. Un patron déjà téléchargé
l’indique (**Dans Mes patrons**) ; quand le site en a une version plus
récente, **Mise à jour disponible**, et un clic le télécharge à nouveau sous
le nom que vous lui avez donné. Un patron fait avec une version de Rustle3D
plus récente que la vôtre est grisé jusqu’à la mise à jour de
l’application. Le site n’est interrogé que pendant que l’onglet En ligne
est ouvert, et les demandes ne disent rien de vous ni de votre ordinateur ;
hors connexion, l’onglet le signale et **Réessayer** redemande.

Un vêtement du projet ouvert s’exporte en fichier de patron directement
depuis **Exporter › Patron Rustle3D (.r3dp)…**, sans passer par la
bibliothèque.

Un fichier de patron dit aussi ce qu’est le patron, pour les boutiques de
patrons qui le proposent : son nom et son genre, son tissu et sa couleur,
ses tailles, le métrage à acheter pour chaque taille (d’après son placement,
sur la largeur du tissu) et une image de ses pièces. Une boutique peut
remplir sa fiche à partir de lui ; les fichiers PDF et DXF-AAMA à imprimer
ou à découper s’exportent comme d’habitude (**Exporter**).

## Les tailles
Un patron peut exister dans une gamme de tailles, par exemple du 36 au 52.
Il est tracé dans une seule taille, la **taille de base** ; chaque point
indique comment il bouge d’une taille à l’autre (sa gradation), et les
autres tailles suivent.
- Sans rien sélectionner, **Tailles** › **Ajouter une gamme de tailles**
  dans le panneau de droite : choisissez un barème (femme du 32 au 56 ou
  homme du 44 au 60, tailles européennes ; fille et garçon par âge, de 2 à
  14 ans ; bébé de 3 à 24 mois), la plus petite et la plus grande taille,
  et la taille de base ; le bouton **EU ▾** les écrit dans votre système
  de tailles (US, UK, lettres). La gamme part du barème et de la taille de
  votre avatar : autour d’un 40 pour un corps qui mesure un 40. Chaque
  taille a un corps à ses mesures, construit
  à partir de votre avatar ; dans une gamme pour enfants, chaque taille a
  aussi un an (ou quelques mois) de plus ou de moins.
- Un vêtement lancé depuis un modèle, avant ou après le réglage des
  tailles, est retracé pour le corps de chaque taille, si bien que chaque
  taille va bien ; les modifications faites à ses pièces sont conservées.
  Supprimer une de ses pièces (les poignets d’une chemise, par exemple) ou
  en ajouter une (une poche) ne l’en empêche pas : les pièces ajoutées, et
  une pièce dont le contour a gagné ou perdu des points, restent telles que
  dessinées (gradez ces points vous-même). Les vêtements que vous avez
  dessinés vous-même restent dans une seule taille jusqu’à ce que vous
  gradiez leurs points.
- Sur le plan de travail, chaque pièce montre les contours des autres
  tailles autour d’elle ; **Afficher les tailles sur le plateau** les
  masque ou les affiche.
- **Affichée en 3D** choisit la taille dans laquelle le vêtement est drapé,
  sur un corps aux mesures de cette taille ; le tombé recommence. Le patron
  que vous modifiez reste dans la taille de base.
- Pour grader un point vous-même, cliquez-le sur le plan de travail :
  **Gradation par taille** règle de combien il bouge, en mm, d’une taille à
  la suivante (x vers la droite, y vers le haut). Les courbes, les crans et
  les lignes à l’intérieur de la pièce suivent les points ; une copie
  symétrique suit sa source.
- **Modifier** choisit une autre gamme ou une autre taille de base (les
  gradations sont conservées pour les tailles qui restent) ; le bouton de
  suppression retire les tailles et toutes les gradations.

## Les objets
Un projet peut faire un **objet** plutôt qu’un vêtement porté : un sac, un
coussin, un jouet, un accessoire. Choisissez **Objet** en le créant, ou
**Corps › En faire un objet (sans mannequin)** dans un projet (annuler
rend le corps).
- Un objet n’a pas de corps. En 3D, il flotte sans pesanteur, dans la forme
  que lui donnent ses coutures : un sac reste plat et lisse, un coussin
  carré, au lieu de tomber en plis. La vue 3D cadre l’objet.
- **Rembourrage** (le bouton **Objet** de la barre du haut, ou la fenêtre
  de nouveau projet) : de **Aucun** à **Ferme**. Les parties fermées tout
  autour (un coussin, une peluche) gonflent comme rembourrées ; une partie
  laissée ouverte (un sac) garde la forme de ses coutures.
- **Le porter sur un mannequin**, dans la fenêtre Objet, en refait un
  vêtement, sur le corps standard.
- Les barèmes de tailles ont besoin d’un corps : les tailles d’un objet se
  règlent à la main.

## Le tombé (3D)
- **Simuler** (Espace) drape le vêtement : les coutures se ferment et le
  tissu tombe sur le corps. Appuyez à nouveau pour mettre en pause ; la
  flèche à côté repart du patron.
- Pendant ses premières secondes, le drapé **démêle** le tissu : là où
  une partie du vêtement est passée à travers une autre (des pièces qui
  se traversent pendant que leurs coutures se ferment, un pli qui glisse
  au travers), elle revient de son côté. Si du tissu semble encore pris
  ou froissé, par exemple après l'avoir tiré, **Démêler** (la baguette à
  côté de la flèche) recommence pendant quelques secondes. Un tissu
  froncé ou matelassé peut garder quelques petits croisements.
- Regarder autour : glissez pour tourner, molette ou pincement pour zoomer ;
  touches **1–4** pour les vues de face, de côté, de dos et de trois-quarts.
  Glissez avec le bouton droit (ou celui du milieu) pour faire glisser la
  vue, par exemple jusqu’à un ourlet près des pieds, puis zoomez dessus ;
  sur un pavé tactile, faites glisser deux doigts en tenant **⇧**.
  **Recadrer sur le corps**, en bas à gauche de la vue 3D, ramène tout le
  corps à l’écran.
- **Glissez** le tissu pour le tirer ; **⌥-clic** l’épingle là où il est
  (les épingles sont listées dans l’inspecteur).
- **⇧-glisser** un ourlet sur le vêtement pour l’allonger ou le
  raccourcir ; **⇧-glisser** une couture pour la reprendre ou la relâcher.
  Le patron suit.
- **⌘-glisser** une pièce pour la déplacer autour du corps, ou réglez sa
  place dans l’inspecteur (autour du corps, d’un bras, d’une jambe, ou à
  plat ; angle et hauteur). Une manche placée sur un bras commence le long
  du haut du bras et, après le coude, le long de l’avant-bras, si bien que
  les manches longues tombent aussi. Une manche coupée en plusieurs pièces
  (un devant et un dos) commence comme un seul tube autour du bras, et un
  poignet placé plus bas sur le bras commence juste sous la manche. Une
  pièce de pantalon placée sur une jambe commence autour de cette jambe
  sous l’entrejambe et, au-dessus, autour de ce côté des hanches ; placez
  son haut à la taille. Une jupe soleil ou un volant (une pièce dont le
  haut est un arc) commence sous la forme du cône dans lequel il est coupé,
  son haut à la hauteur de placement ; une jupe soleil complète commence
  en plis souples sous les mains.
- **Disposer autour du corps** place les pièces côte à côte dans l’ordre
  des coutures, à la taille, chacune prenant une place proportionnelle à sa
  largeur.
- **Mouvement** (la silhouette qui marche, à côté de Simuler) fait bouger
  l’avatar pendant que le vêtement tombe : **Marcher** sur place, d’un pas
  tranquille, comme sur un tapis de course (les pieds se déroulent du
  talon à la pointe sans jamais glisser, les hanches montent et
  descendent en douceur, les bras se balancent librement), **Attendre**
  (le poids passe d’une jambe à l’autre, il respire), **Se tourner** d’un
  demi-tour puis revenir, à petits pas, la tête en premier, **Lever les
  bras** bien au-dessus de la tête en V puis les baisser ; **Immobile**
  arrête. Le mouvement commence une
  fois que le vêtement s’est refermé sur le corps (après environ 1,5 s de
  tombé) et se répète ; en choisir un autre ramène d’abord le corps au
  repos. Le tissu suit le corps : regardez une jupe se balancer, ou une
  chemise remonter quand les bras se lèvent. Vous pouvez continuer à
  modifier le patron pendant ce temps, et une photo ou un export 3D montre
  le corps là où il est.
- **Mouvement › Importer un mouvement capturé…** joue un mouvement
  enregistré sur une vraie personne, depuis un fichier BVH (le format
  habituel de capture de mouvement). Le fichier est copié dans le dossier
  `motions` du projet et listé dans le menu sous son nom de fichier. Le
  mouvement est adapté au squelette et à la taille de l’avatar, joué sur
  place (l’avatar ne se déplace pas) et répété : Rustle3D trouve le plus
  long passage qui finit comme il commence, comme un ou deux pas d’une
  marche, et fond la fin dans le début. La plupart des squelettes de
  capture fonctionnent (avec des noms comme Hips, LeftUpLeg, LeftArm,
  LeftForeArm), quel que soit le sens dans lequel le fichier a été écrit ;
  le fichier doit contenir au moins environ 1,5 s de mouvement. Là où les bras de la personne pendaient plus près du corps
  que les hanches de l’avatar ne le permettent, l’avatar écarte les bras
  juste assez pour garder ses mains et ses avant-bras à distance du corps
  (et du tissu qui le couvre).
  Utilisez des fichiers dont la licence vous en permet l’usage.
- Après un import, **Ajouter à la bibliothèque** (dans le message en bas)
  garde le mouvement dans votre **bibliothèque de mouvements**, partagée
  par tous vos projets. Ses mouvements sont aussi listés dans le menu
  Mouvement ; en choisir un le copie dans le projet et le joue.
  **Mouvement › Bibliothèque de mouvements…** la gère : **Ajouter des
  fichiers…** (plusieurs fichiers BVH à la fois), jouer un mouvement sur
  l’avatar, le renommer ou le supprimer. Supprimer un mouvement de la
  bibliothèque ne change rien aux projets qui l’utilisent : ils gardent
  leur copie.
- **Ajustement** (la jauge à côté de Mouvement) colore le vêtement selon
  son ajustement, du violet foncé (ample) au jaune (serré) ; une légende en
  bas à droite donne l’échelle et l’endroit le plus serré :
  - **Allongement** : de combien le tissu est étiré au-delà de son patron,
    de 0 % à 20 % et plus. Un T-shirt en maille indique quelques pour cent,
    davantage sous les bras ; un tissu chaîne et trame s’étire à peine, il
    reste donc sombre sauf là où il tire.
  - **Écart au corps** : à quelle distance le tissu se tient du corps, de
    5 cm et plus jusqu’au contact (jaune).
  - **Couleurs du tissu** montre de nouveau le vêtement tel qu’il est. Les
    couleurs sont choisies pour rester lisibles par les daltoniens et en
    niveaux de gris.
- **Mètre ruban** (avec les outils de mesure). Sa carte a deux modes :
  - **Tour** : cliquez sur le vêtement drapé. Le ruban fait le tour du
    vêtement à cet endroit et y est dessiné : à l’horizontale autour du
    corps, perpendiculaire à la manche sur une manche en biais, comme on
    tiendrait un mètre. La carte donne la hauteur du point, le tour du
    **vêtement** (le long du tissu, plis compris), celui du **corps** à
    l’intérieur (tel qu’un mètre ruban autour du corps le lit),
    l’**aisance** entre les deux et l’**écart** entre le tissu et le corps
    là où vous avez cliqué. Là où le vêtement ne fait pas le tour (un
    devant ouvert, un ourlet), il n’y a pas d’aisance.
  - **Longueur** : cliquez deux points du vêtement, par exemple l’épaule
    et l’ourlet. Le trajet de l’un à l’autre sur le tissu y est dessiné ;
    la carte donne sa longueur **le long du tissu** (plis compris), au
    **mètre tendu** (il enjambe les plis) et **en ligne droite**. Quand le
    tissu ne relie pas les deux points (deux vêtements, une ouverture
    entre les deux), seule la longueur en ligne droite est donnée.

  La mesure est prise au moment du clic : cliquez de nouveau une fois que
  le tombé a bougé. Faites glisser pour tourner la vue ; le × ou un autre
  outil range le mètre.
- Le tombé tourne sur la carte graphique, environ cinq fois plus vite que
  sur le processeur ; la barre d’état indique **GPU** et la durée d’un pas.
  Sans carte graphique utilisable, ou si elle échoue, le tombé continue sur
  le processeur là où il en était (**CPU**). Pour utiliser quand même le
  processeur, lancez l’application avec la variable d’environnement
  `R3D_SOLVER=cpu`.

## Les photos
**Photo** (le bouton appareil photo en haut à droite de la vue 3D) ouvre
la scène photo : un panneau prend la place de l’inspecteur, et la vue 3D
montre la photo telle qu’elle sera, de plus en plus nette en quelques
secondes. Faites glisser dans la vue pour tourner autour du vêtement et
utilisez la molette pour vous approcher ou reculer : la photo suit aussitôt
(un peu floue pendant que vous bougez, nette dès que vous vous arrêtez). Le
tissu reste tel qu’il était à l’ouverture de la scène. Dans le panneau :
- **Éclairage** : **Studio** (une lumière principale, une plus douce de
  l’autre côté et une en contre-jour, sur fond gris clair), **Doux** (de
  grandes lumières douces sur fond blanc, peu d’ombres, comme les photos
  produit d’une boutique) ou **Contrasté** (une seule lumière dure sur fond
  sombre), ou **Lieu** : un vrai lieu éclaire le vêtement et se voit
  derrière lui.
- **Rotation** fait tourner les lumières, ou le lieu, autour du vêtement
  (pour amener une fenêtre ou le soleil où vous voulez) ; **Luminosité**
  les rend plus claires ou plus sombres.
- **Taille du lieu** (avec Lieu) : la distance des murs du lieu au
  vêtement au niveau du sol, de 1 à 100 m. Environ 3 m (la valeur
  habituelle) convient à une pièce ; prenez plus en extérieur. Si le bas
  du lieu paraît étiré ou déchiré, réduisez-la. Les murs ne viennent
  jamais plus près que l’appareil : un très petit lieu se voit quand vous
  vous approchez à la molette.
- **Focale** : de 18 mm (grand-angle : plus du lieu autour, une
  perspective plus marquée) à 200 mm (téléobjectif : moins autour, un rendu
  plus plat), comme sur un appareil photo. Utilisez-la avec la molette pour
  cadrer le vêtement.
- **Réglages par défaut** remet la rotation, la luminosité, la taille du
  lieu et la focale comme au départ (0°, × 1, 3 m, 38 mm).
- **Taille** : comme la vue 3D, 1920 × 1080, 1080 × 1350 (portrait, pour
  les réseaux sociaux), 2048 × 2048 ou 3840 × 2160 (4K). La vue montre la
  photo dans ce format : vous voyez ce qu’elle contiendra.
- **Qualité** : **Rapide** (un premier aperçu en quelques secondes),
  **Bonne** (assez nette pour être montrée, le choix habituel) ou
  **Maximale** (pour l’impression et les gros plans ; plusieurs fois plus
  longue).
- **Avancé** (replié) : échantillons par pixel (plus il y en a, plus
  l’image est propre et lente), rebonds de lumière, et retrait ou non du
  bruit restant.

**Lieu** utilise une image HDR : un panorama de la lumière tout autour
d’un lieu, au format Radiance (`.hdr`, comme en proposent des sites
gratuits tels que Poly Haven). Choisissez l’un des cinq studios photo
intégrés (Ferndale, Kontrast, Neon, Pav, Wooden) ou **Ajouter un .hdr…**
pour apporter le vôtre ; il est copié dans le dossier `environments` du
projet, qui le garde ainsi. Le vêtement se tient sur le sol du lieu, qui
montre son ombre ; les lumières, les fenêtres et les couleurs du lieu
éclairent le tissu et se reflètent dans les tissus brillants. Chaque image
est d’abord ramenée à la même exposition : une scène en plein soleil et
une pièce sombre sortent toutes deux bien éclairées. Le lieu et les
lumières gardent leur position par rapport à votre vue.

**Lancer le rendu** fait la photo à la taille et à la qualité choisies,
cadrée comme la vue la montrait. Elle s’affine pendant le rendu, avec sa
progression en bas de la vue. **Arrêter** garde l’image telle qu’elle
est ; **Enregistrer l’image…** l’enregistre en PNG ; **×** la range et la
scène revient (tout changement dans le panneau aussi). Le **×** en haut du
panneau ferme la scène : la vue 3D retrouve son propre angle. La scène
(l’éclairage, la rotation, la luminosité, la focale, la taille et la place
de l’appareil) est enregistrée avec le projet, pour les photos suivantes et
pour les agents ; Annuler ramène la précédente. La couleur du vêtement sur
la photo est sa vraie couleur sous une lumière neutre.

## L’export
**Exporter** dans la barre du haut range les exports en quatre groupes ;
choisissez-en un, puis où enregistrer.

**Partager le patron** :
- **Patron Rustle3D (.r3dp)…** : un vêtement du projet en fichier de
  patron, à envoyer à quelqu’un qui utilise Rustle3D ou à vendre dans une
  boutique de patrons. Choisissez le vêtement (s’il y en a plusieurs), son
  nom et son genre. Le fichier contient tout le patron, une image de ses
  pièces et ce qu’une boutique lit pour le présenter (voir la bibliothèque
  de patrons plus haut). **Importer…** dans la bibliothèque l’ajoute. Le
  vêtement n’est pas ajouté à votre bibliothèque.

**Imprimer ou découper** :
- **SVG à l’échelle 1** : un seul dessin à taille réelle, pour les
  logiciels de dessin vectoriel et les machines de découpe, les pièces en
  rangées comme sur le PDF d’une page.
- **PDF en pages A4** : pour imprimer chez soi. Chaque page est
  repérée (A1, A2… ligne par ligne) et chevauche ses voisines de 1 cm, avec
  des repères en pointillés pour aligner les pages avant de les scotcher.
  Les pièces sont rangées côte à côte en rangées pour imprimer le moins de
  pages possible (votre patron sur le plan de travail ne bouge pas), et les
  pages blanches autour d’elles sont laissées de côté : un repère qui
  manque (B4, par exemple) est une page sans rien dessus.
- **PDF sur une seule page** : une grande page, pour un traceur ou
  un reprographe, les pièces en rangées sur la largeur d’un rouleau de
  traceur de 36 pouces (91,4 cm).
- **DXF-AAMA (logiciels de patronage)** : le format d’échange de
  l’industrie, lu par les logiciels de patronage, de gradation et de coupe,
  en millimètres : chaque pièce avec ses lignes de coupe et de couture, ses
  crans, son droit-fil, ses lignes internes et son nom.

**Vêtement en 3D** :
- **Pour les logiciels 3D…** : le vêtement tel que le montre la vue 3D,
  pour Blender, Maya, 3ds Max et les autres logiciels 3D. Choisissez le
  format, et laissez **Inclure le corps** activé pour emporter le corps
  (voir ci-dessous).
- **Pour un moteur de jeu (glTF)…** : le vêtement prêt pour Godot,
  Unity, Unreal ou Blender, dans un seul fichier GLB (voir ci-dessous).

**Production** : le placement, le dossier technique et le projecteur
(sections plus bas).

### Logiciels 3D
**Exporter › Pour les logiciels 3D…** propose cinq formats :
- **glTF** : un seul fichier `.glb` avec les pièces, les couleurs,
  l’imprimé et le relief du tissu (une carte de normales et une carte de
  rugosité). Le meilleur choix pour Blender (**File › Import › glTF
  2.0**).
- **USD** : le format ouvert du cinéma et des studios 3D, pour Maya,
  3ds Max, Blender et Unreal, avec les pièces, les couleurs, l’imprimé et
  le relief. Un seul fichier `.usdz` ; à l’enregistrement, choisissez le
  type USDA pour un fichier texte avec ses images à côté, si votre
  logiciel n’ouvre pas le `.usdz`. Le lustre du satin ou du velours n’est
  pas conservé. Il peut aussi exporter le vêtement en mouvement (voir
  ci-dessous).
- **OBJ** : lu presque partout. Les couleurs et l’imprimé sont dans un
  fichier de matériau (`.mtl`) et une image enregistrés à côté :
  gardez-les ensemble. Pas de relief.
- **STL** : des triangles seulement, pour l’impression 3D, sans couleurs
  ni cheveux. Il est en millimètres : dans Blender, importez-le à
  l’échelle 0,001. Le tissu n’a pas d’épaisseur : donnez-lui-en une avant
  d’imprimer.
- **FBX** : pour les logiciels qui ne lisent rien de mieux ; pas de
  relief. Rustle3D
  demande au Blender installé sur votre ordinateur de convertir le
  vêtement, sans ouvrir sa fenêtre ; cela prend quelques secondes. Blender
  est gratuit, sur blender.org. Rustle3D prend le plus récent qu’il trouve
  là où Blender s’installe d’habitude ; pour en utiliser un autre,
  indiquez son programme dans la variable d’environnement
  `RUSTLE3D_BLENDER`.

**Un vêtement en mouvement** : en USD, choisissez un **Mouvement**
(marcher, se tourner, lever les bras, au repos, ou un mouvement capturé sur
une personne que vous avez importé dans le projet), sa durée (de 0,5 à
30 secondes) et 24, 25 ou 30 images par seconde. Rustle3D repart du drapé
affiché, fait bouger le corps et simule le tissu, puis écrit chaque image
dans le fichier : le corps et le vêtement s’animent dans votre logiciel
comme ici. Une barre montre l’avancement et **Arrêter** abandonne ; votre
vue 3D reste telle quelle. Laissez le vêtement se poser sur le corps avant
d’exporter. Comptez environ 12 Mo par seconde pour un t-shirt sur son
corps, davantage pour un vêtement plus grand. Si votre logiciel n’ouvre pas
le `.usdz`, choisissez le type USDC à l’enregistrement : les images sont
alors à côté.

En ligne de commande : `r3d export Mon.r3d --format glb --avatar` (ou
`usd`, `obj`, `stl`, `fbx` ; sans `--avatar`, le vêtement seul), et
`r3d export Mon.r3d --format usd --avatar --motion walk --seconds 4 --fps 24`
pour un vêtement en mouvement.

### Moteurs de jeu
**Exporter › Pour un moteur de jeu (glTF)…** ouvre une fenêtre :
- **Moteur** : Générique, Godot, Unity ou Unreal. Il remplit les autres
  réglages avec ce qui convient à ce moteur, et nomme les éléments à sa
  façon (pour Unreal, des noms en `SK_`, `M_` et `T_`).
- **Niveaux de détail** : des copies plus légères du vêtement pour quand il
  est loin, en pourcentages de ses triangles, par exemple `100, 50, 20`. Le
  premier est toujours 100. Les bords des pièces ne bougent jamais, si bien
  que les coutures restent fermées et que les ourlets gardent leur forme ;
  un niveau peut garder quelques triangles de plus que demandé.
- **Normal map** : la taille de l’image (de 512 à 4096 pixels) dans
  laquelle les plis du vêtement complet sont enregistrés pour chaque niveau
  plus léger, pour qu’ils paraissent encore plissés. **Aucune** les omet.
- **Faces arrière** : **Double face** (le tissu dessiné des deux côtés) ou
  **Épaisseur** (une vraie surface intérieure, un peu en retrait de la
  surface extérieure et jointe à elle le long des bords ; indiquez
  l’épaisseur en mm), pour les moteurs ou les shaders qui masquent les
  faces arrière.
- **Lier au squelette du corps** : le vêtement suit les 24 os du corps,
  avec les mouvements marcher, se tourner, lever les bras et attendre et
  les mouvements capturés du projet en animations, si bien qu’il bouge avec
  un personnage. Un corps importé est lié lui aussi, debout comme dans son
  fichier. **Inclure le corps** ajoute aussi le corps.

Le vêtement est exporté tel que le montre la vue 3D, remis dans la pose
debout du corps quand il est lié au squelette. Chaque vêtement est un
maillage par niveau de détail, nommé `Shirt_LOD0`, `Shirt_LOD1`…, et ses
pièces sont disposées dans une seule image (avec l’imprimé intégré). Le
fichier est en mètres avec Y vers le haut, comme le veut glTF : les moteurs
le convertissent eux-mêmes.
- **Godot 4** : déposez le `.glb` dans le projet et ouvrez-le : le
  squelette, un maillage par niveau (affichez-en un, ou réglez des plages
  de visibilité) et un AnimationPlayer avec `walk`, `turn`, `raise_arms`,
  `idle` et vos mouvements capturés (nommés d’après leurs fichiers).
- **Unity** : installez le paquet glTFast, déposez le `.glb` dans Assets,
  et mettez les maillages `_LOD` dans un LOD Group.
- **Unreal Engine 5** : Import, choisissez le `.glb` : il arrive comme un
  skeletal mesh avec ses animations (en centimètres, Z vers le haut).
- **Blender** : File › Import › glTF 2.0.

En ligne de commande : `r3d export My.r3d --format game --preset godot`
(aussi `--lods 1,0.5,0.2`, `--normal-map 2048`, `--shell`,
`--thickness-mm 1`, `--no-skin`, `--avatar`).

Chaque export du patron montre la ligne de coupe, la ligne de couture (en
pointillés, quand la pièce a une valeur de couture), les crans, les lignes
internes, le droit-fil et le nom de la pièce, plus un **carré de contrôle de
100 mm**. Imprimez à 100 % (« taille réelle », jamais « ajuster à la page »)
et mesurez le carré avant de couper.

Un patron avec des tailles exporte toutes les tailles emboîtées : la taille
de base en entier, les lignes de coupe des autres tailles en couleur,
nommées dans une légende à côté du carré de contrôle ; en DXF-AAMA, chaque
pièce une fois par taille, avec sa taille. Pour exporter une seule taille
ou quelques-unes, utilisez la ligne de commande
(`r3d export My.r3d --format pdf --sizes 44`) ou un agent.

## Le placement : tissu nécessaire et coût
**Exporter** → **Placement : les pièces posées sur le tissu…** dispose les
pièces d’un vêtement sur son tissu comme le fait un atelier de coupe, pour
savoir combien de tissu acheter :
- Choisissez les **tailles à couper** (avec une gamme de tailles ; la
  taille affichée en 3D est choisie d’abord) et la **laize du tissu** (celle
  du vêtement, sinon 150 cm). Chaque pièce est posée une fois par taille,
  avec sa valeur de couture, son droit-fil le long de la lisière (elle peut
  être retournée bout pour bout). Une pièce gauche et une pièce droite (une
  copie symétrique) font deux pièces.
- Le placement est dessiné à l’échelle, chaque taille dans sa couleur, avec
  la **longueur** de tissu qu’il prend, la part du tissu **utilisée** (le
  reste est perdu), la longueur **à acheter** (arrondie au centimètre
  supérieur) et son **coût**, quand le tissu du vêtement a un prix au mètre.
- **Enregistrer en SVG** ou **Enregistrer en PDF** écrit le placement à
  l’échelle 1 (une seule longue page, pour un traceur) : les bords du
  tissu, les lignes, le droit-fil, le nom et la taille de chaque pièce, les
  chiffres et le carré de contrôle de 100 mm.

Le placement est automatique et identique à chaque fois : les pièces sont
posées dans plusieurs ordres et le placement le plus court est gardé. Les
pièces sont
posées sur une grille de 5 mm, elles peuvent donc être à quelques
millimètres les unes des autres ; un placement soigné à la main peut encore
faire gagner un peu. Les tissus à sens (un velours, un imprimé à sens
unique), le tissu plié et la coupe en plusieurs épaisseurs ne sont pas
encore pris en charge. Les agents et les scripts peuvent couper une pièce
plus de fois, par paires ou avec un droit-fil libre (`marker.compute`,
`r3d marker My.r3d --sizes 38,40,42
--width-cm 150 --format pdf`).

## Le dossier technique
**Exporter** → **Dossier technique (PDF)…** écrit le dossier de production
du vêtement, en pages A4 à l’italienne, dans la langue de l’application :
- **Vues** : le vêtement de face et de dos, tel que le montre la vue 3D à
  cet instant (lancez d’abord le tombé pour un vêtement qui tombe bien).
- **Coloris** : la couleur, le tissu et le code couleur de chaque vêtement.
- **Nomenclature** : le tissu de chaque vêtement avec son grammage, sa
  laize et son prix au mètre, le tissu que prend un vêtement (d’après son
  placement dans la taille où le patron est tracé) et son coût ; avec des
  tailles, le tissu par vêtement dans chaque taille ; les fournitures :
  boutons par taille et fermetures éclair par longueur, combien, et les
  pièces sur lesquelles elles vont.
- **Mesures** : avec des tailles, le tableau des tailles (stature, tour de
  poitrine, de taille et de hanches du corps de chaque taille) ; pour
  chaque pièce, sa longueur le long du droit-fil, sa largeur, sa ligne de
  couture, ses surfaces, sa valeur de couture et sa masse ; avec des
  tailles, la longueur et la largeur de chaque pièce dans chaque taille.
- **Patron** : toutes les pièces (toutes les tailles emboîtées, avec leurs
  couleurs) mises à l’échelle de la page ; l’échelle est écrite dessous
  (1:15). Imprimez le patron lui-même depuis **Exporter**, à l’échelle 1.
- **Notes de montage** : chaque couture (ses deux pièces et leurs
  longueurs, l’embu, les fronces) et les notes des vêtements.

Les agents et les scripts l’écrivent aussi (`r3d techpack My.r3d` ; avec
`--views photo`, des photos rapides au lieu de la vue 3D).

## Le projecteur
**Exporter** → **Projecteur : le patron à l’échelle 1…** montre le patron à
taille réelle pour un projecteur suspendu au-dessus de la table de coupe,
pour tracer ou couper sur le tissu sans imprimer. Sélectionnez d’abord les
pièces à projeter (sur le plan de travail) ; sans sélection, toutes les
pièces viennent. Elles viennent dans la taille affichée en 3D, en lignes
blanches sur fond noir.
- Déplacez la fenêtre sur l’écran du projecteur et agrandissez-la.
- **Calibrer** (C) une fois pour la salle : un carré qui devrait faire
  20 cm (8 in) de côté est projeté ; mesurez sa largeur et sa hauteur sur
  la table avec une règle et saisissez-les. Le patron est alors à
  l’échelle 1. Une barre d’échelle de 10 cm (4 in) dans le coin inférieur
  droit permet de le
  vérifier à tout moment.
- Faites glisser, ou utilisez les flèches (1 cm ; avec Maj, 10 cm), pour
  amener sous la lampe la partie du patron que vous coupez ; Origine ramène
  les pièces au centre.
- **Miroir** (M) retourne le patron, pour un projecteur qui passe par un
  miroir ou une pièce coupée sur l’envers ; **Tourner** (R) le tourne d’un
  quart de tour ; **Contraste** (I) passe à des lignes noires sur fond
  blanc.
- Échap le ferme. Le calibrage, le miroir, la rotation et le contraste sont
  mémorisés par l’application (ils appartiennent à la salle, pas au
  projet).

## L’import
**Importer** dans la barre du haut fait entrer un patron dessiné dans un
autre logiciel : un fichier **DXF-AAMA** ou **DXF** simple, un **SVG** ou un
**PDF** (un patron imprimé sur plusieurs pages est réassemblé, à condition
que chaque page montre une partie du même dessin).
- Chaque contour fermé devient une pièce. Un second contour juste à
  l’intérieur, à la même distance tout autour (en général en pointillés),
  est lu comme la ligne de couture, et cette distance comme la valeur de
  couture. Les petits traits en travers du bord deviennent des crans, une
  ligne fléchée le droit-fil, les autres lignes à l’intérieur de la pièce
  des lignes internes, et le plus grand texte dans la pièce son nom. Un
  carré de contrôle est ignoré.
- Les courbes dessinées en une multitude de petits segments droits
  redeviennent des courbes lisses, modifiables avec les outils habituels.
- Les nouvelles pièces apparaissent à droite de celles déjà sur le plan de
  travail. Elles ne sont pas encore cousues : cousez-les avec **Coudre**
  (S). Un seul **⌘Z** annule tout l’import.
- Un message indique combien de pièces sont arrivées, et combien de tracés
  ont été laissés de côté (hors de toute pièce).
- Si le fichier n’indique pas son échelle (certains DXF et SVG), Rustle3D
  demande dans quelle unité il a été dessiné : millimètres, centimètres,
  pouces, points ou pixels. **Garder tel quel** conserve la première
  lecture.
- Une copie du fichier est gardée dans le projet, dans son dossier
  `imports`.

### Seamly2D et Valentina
Les patrons faits dans **Seamly2D** (`.sm2d`) ou **Valentina** (`.val`)
arrivent tracés pour leurs mesures, tels que vous les avez tracés :
- **Importez** le patron : le fichier de mensurations qu’il utilise
  (`.vit`, `.vst`, `.smis` ou `.smms`) vient avec lui s’il est à sa place
  habituelle, à côté du patron ou là où le patron l’indique. Sans fichier
  de mensurations, le patron est tracé pour la stature, le tour de
  poitrine, le tour de taille et le tour de hanches de l’avatar.
- Les pièces gardent leurs courbes, leur valeur de couture, leurs crans,
  leur droit-fil et leurs tracés intérieurs ; une pièce coupée au pli est
  dépliée. Elles forment un vêtement à part, nommé d’après le fichier.
- Quelques outils de tracé ne sont pas encore pris en charge (courbe
  parallèle, courbe graduée, arc elliptique par longueur, pièces
  assemblées) : les pièces qui les utilisent sont laissées de côté, et le
  message le signale.
- Avec des **tailles**, chaque taille est tracée avec ses propres mesures.
- **Retracer pour l’avatar** (sur le vêtement, dans la liste des vêtements
  du panneau de droite) relance le patron avec les mesures de l’avatar.
  Les modifications apportées aux pièces sont conservées.
- **Importer** accepte aussi un fichier de mensurations seul : l’avatar
  prend sa stature, son tour de poitrine, de taille et de hanches, les
  autres mesures deviennent des **variables** pour vos formules, et un
  fichier multitaille définit les tailles.

### GarmentCode
Les patrons de **GarmentCode**, un logiciel de patronage libre, et de son
jeu de patrons de couture (fichiers `…_specification.json`) entrent par
**Importer**, prêts à tomber :
- Chaque panneau devient une pièce, vue de l’extérieur du vêtement, avec
  ses courbes. Les pièces sont placées autour du corps, des bras ou des
  jambes là où le patron les met, et cousues comme il l’indique. Un seul
  **⌘Z** retire tout l’import.
- Elles sont placées pour un corps d’environ 1,72 m. Sur un corps bien
  plus petit ou plus grand, utilisez **Disposer** ou replacez les pièces.
- Le fichier ne donne ni droit-fil (il est mis vertical) ni valeur de
  couture (le centimètre habituel est utilisé).

## Les agents IA
Rustle3D peut être piloté par un agent IA via MCP (Model Context Protocol) :
- **Dans l’application** : le bouton **Agents** ouvre un court guide en
  trois étapes. Activez **Autoriser les agents IA** ; copiez les réglages
  du serveur pour votre agent (un bloc JSON pour la plupart des assistants
  de bureau, ou la ligne de commande pour Claude Code ou Codex ; il désigne
  `r3d` par son chemin complet, l’outil en ligne de commande installé avec
  l’application) et relancez l’agent ; puis demandez-lui de travailler sur
  votre projet. Pour Claude Desktop, et les autres assistants qui
  installent les paquets MCP, choisissez **Claude Desktop** puis
  **Enregistrer rustle3d.mcpb** : ouvrez le fichier (ou déposez-le dans
  Réglages > Extensions de l’assistant) pour installer Rustle3D comme
  extension. Il lance `r3d` depuis le dossier de l’application :
  enregistrez-le à nouveau si vous déplacez l’application. Plusieurs
  agents peuvent être connectés à la fois (la conversation d’un assistant
  et ses sessions de code, par exemple), chacun à son tour sur le projet
  ouvert ; le bouton affiche « Agent connecté » tant qu’un agent est
  attaché. Vous voyez
  chaque modification en direct et pouvez l’annuler : la vue du patron se
  recadre sur toutes les pièces quand l’agent en dessine une hors de vue,
  sauf si vous avez zoomé ou déplacé la vue vous-même (**Voir toutes les
  pièces** relance le suivi). Pendant que l’agent simule un tombé, prend
  une photo ou exporte, une carte au-dessus des vues le dit, avec son
  avancement et, quand l’action peut être interrompue, un bouton
  **Arrêter** ; vous pouvez continuer à travailler, et l’agent est averti
  que son résultat porte sur le patron tel qu’il était. La vue 3D montre le
  tombé de l’agent au fil du calcul, mouvement de l’avatar compris, à la
  place du vôtre, qui s’arrête ; à la fin il reste en place, en pause, et
  **Simuler** repart de là. Modifier le patron, appuyer sur **Simuler** ou
  tirer le tissu vous rend aussitôt la vue 3D, et l’agent termine de son
  côté. Vous pouvez aussi déconnecter les agents depuis le guide : ils restent dehors jusqu’à ce que vous
  désactiviez puis réactiviez **Autoriser les agents IA**. L’agent peut
  être lancé avant l’application : tant qu’elle est fermée ou que les
  agents ne sont pas autorisés, il lui est répondu de vous demander
  d’ouvrir Rustle3D, et il retrouve l’application dès que vous le faites.
- **Sans l’application** : `r3d mcp --project My.r3d` sert un projet sans
  fenêtre. Les tombés faits ainsi (et avec `r3d simulate`) tournent sur le
  processeur, ils donnent donc le même résultat à chaque fois. Un tombé
  peut faire bouger l’avatar : `r3d simulate My.r3d --frames 300 --motion walk`
  (`walk`, `turn`, `raise_arms`, `idle`, ou un fichier `.bvh`, copié dans le
  dossier `motions` du projet) ; les images et les exports montrent alors
  le corps et le vêtement à la dernière image de la simulation.
- Un agent peut regarder son travail : une image du patron, de la vue 3D,
  ou une photo comme celle de l’application (`render_photo`). En ligne de
  commande : `r3d render My.r3d --view photo --out photo.png`, avec
  `--environment neon` (ou un fichier `.hdr` du projet, copié avec
  `r3d environment My.r3d room.hdr`), `--turn`, `--brightness` et
  `--place-size`. Une photo
  prise ainsi reprend la scène photo du projet, réglée dans l’application,
  pour tout ce qu’on ne lui indique pas : l’éclairage, la rotation, la
  luminosité, l’appareil et la taille. Un agent peut aussi régler la scène
  (`photo_set_scene`).
- Un agent peut utiliser la bibliothèque de patrons : `library_list`
  liste les patrons intégrés et les vôtres, `template_apply` et
  `library_add` en ajoutent un, `library_save` enregistre un vêtement ;
  `library_online` liste les patrons du site et `library_download` en
  télécharge un dans la bibliothèque. En ligne de commande, les scripts lancés par `r3d run` atteignent la
  bibliothèque de l’application, ou un autre dossier avec `--library`.
- Un agent peut vérifier l’ajustement : `r3d render My.r3d --view 3d --fit-map
  strain --out fit.png` colore le tombé (ou `gap`), et `r3d fit
  My.r3d` liste l’allongement de chaque pièce, les endroits serrés et
  l’aisance à la poitrine, à la taille et aux hanches (`fit_report`,
  `fit_tape` pour un agent).
- Quand un tombé semble faux, `r3d diagnose My.r3d` (`drape_diagnose` pour
  un agent) dit où et pourquoi : les endroits les plus étirés et froissés,
  du tissu dans le corps ou posé sur un autre tissu, des coutures restées
  ouvertes. On peut lui donner une zone d’une pièce ou du tombé. `r3d
  simulate` dit aussi combien d’arêtes du tissu sont passées à travers le
  tissu du vêtement lui-même (`crossings`, 0 s’il n’y en a aucune).
Tout ce que fait l’application est une commande qu’un agent peut aussi
lancer.

## Les fichiers
Les projets sont enregistrés au fil du travail, dans Documents › Rustle3D.
Ce sont des dossiers de simples fichiers JSON, qui fonctionnent donc avec un
gestionnaire de versions. Renommer un projet renomme aussi son dossier,
quand aucun autre projet ne porte ce nom.
**Versions**, à côté du nom du projet, garde des états du projet auxquels
revenir : avant d’essayer un nouveau col, tapez un nom (« avant le col », ou
rien : la version est désignée par sa date) et cliquez sur **Enregistrer une
version**. La liste montre toutes les versions, la plus récente en premier ;
**Revenir** ramène le projet à l’une d’elles. Le projet tel qu’il est à ce
moment est d’abord gardé comme version, si bien que rien n’est perdu.
Revenir ne s’annule pas avec Annuler (l’historique repart de zéro), mais la
version gardée est à un clic. Les versions contiennent le patron, le corps
et tous les réglages, pas le tombé, qui est recalculé ; elles sont rangées
dans le dossier `versions` du projet en simples fichiers JSON et le suivent
dans un .r3dz.
Un projet exporté en .r3dz contient son dossier (patron, corps, exports), sans le cache que
l’application reconstruit d’elle-même.
Les images d’imprimé que vous ajoutez sont gardées dans le dossier
`textures` du projet ; remplacer un fichier à cet endroit (même nom) change
l’imprimé. Les corps que vous importez sont gardés dans son dossier
`avatars` ; si ce fichier change, importez-le à nouveau (la vérification le
signale).
Les patrons entrent en DXF, SVG, PDF, Seamly2D, Valentina et GarmentCode et sortent en SVG, PDF et
DXF-AAMA ; les vêtements sortent en glTF, USD, OBJ et STL, et en FBX grâce à
Blender ; le placement en SVG ou PDF et le dossier technique en PDF.

## Limites connues
- La vue projecteur remplit la fenêtre de l’application, pas tout l’écran :
  agrandissez la fenêtre sur le projecteur. Elle ne peut pas corriger un
  projecteur qui n’est pas d’équerre avec la table (effet trapèze) : la
  barre d’échelle ne mesure alors plus pareil à l’autre bout. La police du
  PDF du dossier technique n’écrit que les lettres d’Europe occidentale ;
  les autres s’affichent en « ? ».
- Sous Linux, les vues du patron et de la 3D sont moins fluides que sous
  macOS et Windows (leurs images sont copiées par le processeur à chaque
  rafraîchissement). Il en va de même sur un ordinateur à plusieurs cartes
  graphiques quand l’application ne tourne pas sur celle qui affiche la
  fenêtre.
- Sur les corps prédéfinis masculins, une jupe lourde (denim) peut glisser
  des hanches pendant le tombé.
- Sur un bébé de moins de 2 ans, dont les bras reposent contre la
  poitrine, le tissu peut plonger dans l’aisselle. La marche d’un enfant
  est celle d’un adulte, en plus petit.
- Les plis d’un même vêtement restent à environ 2 cm l’un de l’autre dans
  la simulation (les couches de vêtements différents, elles, se touchent) :
  ils paraissent un peu gonflés ; les fronces le long d’un élastique font
  exception.
- Export pour moteur de jeu : les niveaux de détail sont des maillages
  séparés (pas de bascule automatique dans le fichier).
- L’avatar marche sur place (pas le long d’un trajet) et lève les bras en
  V au-dessus de la tête mais pas à la verticale. Un mouvement capturé qui
  se déplace ou tourne est joué sur place, face à l’avant ; ses doigts ne
  sont pas utilisés. Les doigts et les os supplémentaires d’un corps
  importé suivent sa main ou son membre, et ses mains et ses pieds gardent
  la rotation de l’avant-bras et du tibia.
- Un corps importé est le même dans toutes les tailles d’une gamme. Ses
  points de placement sont devinés pour des bras le long du corps ou en
  pose A : en pose T, déplacez les points des épaules, des coudes et des
  poignets. Les glTF compressés (Draco, meshopt) ne peuvent pas être lus ;
  les fichiers de plus de 2 millions de triangles sont refusés, et au-delà
  de 300 000 les vues et le tombé ralentissent.
- Le matelassage est simulé comme une seule couche (tissu, rembourrage et
  doublure ensemble) : ses gonflements sont dessinés sur le vêtement, pas
  simulés, et une pièce matelassée a un maillage plus fin, si bien qu’une
  grande pièce tombe un peu plus lentement. Les trous sont découpés sur leur ligne (pas de valeur de couture à
  l’intérieur), et une pièce en miroir ou symétrique ne peut pas avoir de
  trous.
- Les cartes d’ajustement montrent l’étirement du tissu, pas la force qui
  s’y exerce (un tissu chaîne et trame raide tire plus fort pour le même
  étirement). Le tour du corps est lu à l’intérieur de la boucle du
  vêtement : à l’ourlet d’une manche coupé en biais, il peut ne pas y en
  avoir. Près des aisselles, le mètre en mode Tour peut englober les
  manches ou passer sous les bras : cliquez un peu plus bas pour le tour
  de poitrine.
- Les contraintes s’appliquent aux coins et aux bords du contour, aux
  crans et aux lignes de construction, pas aux lignes internes. Une ligne
  de construction ne bouge jamais pour respecter une contrainte : ce sont
  les coins qui la suivent. La distance d’un cran se mesure le long de son
  bord, pas en ligne droite jusqu’à un coin. L’axe d’une pièce symétrique
  est droit.
- Tailles : les crans gardent leur distance le long du bord dans chaque
  taille, et une gradation se règle par point, pas par bord, dans
  l’application. Les épaules de l’avatar ne s’élargissent pas avec sa
  carrure : la chemise, le T-shirt et la robe élargissent les leurs
  d’environ 0,4 cm par taille. En 52 femme, la chemise s’entrouvre un peu
  sur le devant sous son dernier bouton, au niveau du ventre. Les pièces d’un modèle
  gradées après avoir été disposées gardent leur place sur le plan de
  travail : les plus grandes tailles de pièces voisines peuvent se toucher.
- Boutons et fermetures éclair : une pièce copiée est collée sans ses
  boutons (ni ses élastiques et ses surpiqûres). Les deux pièces qu’un bouton
  maintient peuvent se traverser près du bouton (elles ont le droit de
  reposer l’une sur l’autre à cet endroit). Les agents peuvent poser une
  fermeture éclair sur une partie d’un bord ; dans l’application, l’outil
  Fermeture éclair prend des bords entiers.
- Le même imprimé apparaît des deux côtés du tissu. Les parties
  transparentes d’une image sont affichées telles quelles, pas en
  transparence. Le placement ne raccorde pas encore les rayures ou les
  carreaux entre les pièces.
- Photos : le tissu est une seule couche fine (pas d’épaisseur à
  l’ourlet). Les images HDR en OpenEXR (`.exr`) ne se lisent pas encore :
  convertissez-les en `.hdr`. Un lieu est montré comme une pièce de la
  taille choisie : une image prise dans un long hall ou dehors, près d’un
  mur, paraît un peu courbée quelle que soit la taille. Avec un lieu, le
  sol montre l’ombre mais pas
  la lumière renvoyée par le vêtement, et ce qui se tient sur le sol du lieu
  dans l’image (une chaise, un trépied) paraît aplati sur lui.
- Import : un PDF dont chaque page contient une partie différente du patron
  (et non le même dessin décalé) ne peut pas être réassemblé ; les fichiers
  DXF binaires et les PDF protégés ne peuvent pas être lus. Les règles de
  gradation ne sont pas lues : les pièces arrivent à la taille où elles sont
  dessinées.
