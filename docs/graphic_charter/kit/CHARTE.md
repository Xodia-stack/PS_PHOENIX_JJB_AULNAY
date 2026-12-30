# PS Phoenix

Charte du site du club de jiu-jitsu brésilien PS Phoenix, à Aulnay-sous-Bois. Tout part du logo : un phénix fait de flammes, or sur noir. Le noir et l’or sont relevés sur l’image fournie. Le reste (gris, polices, composants) est une proposition construite autour.

## Les principes

1. **L’or désigne.** Il signale l’action principale et la page active. S’il est partout, il ne signale plus rien : un seul bouton or par écran.
2. **Le noir du logo est le fond par défaut.** Le thème clair sert aux pages longues à lire et à l’espace d’administration.
3. **Le planning avant le discours.** Un visiteur cherche quand, où et combien. Ces réponses passent avant l’histoire du club.

## Logo

- Sur fond sombre : `logo-or.svg`. Sur fond clair : `logo-noir.svg`. L’or sur blanc n’atteint que 1,9:1, il ne se lit pas.
- En dessous de 120px de large, utiliser l’emblème seul (`embleme-or.svg`).
- Dans l’en-tête du site : `logo-entete-or.svg`. Dans une bannière : `logo-horizontal-or.svg`. Le nom y garde les lettres du logo : ne jamais le retaper dans une autre police.
- Marge libre autour du logo : `space-5` au minimum.
- Ne pas l’incliner, le déformer, lui ajouter une ombre ou un dégradé, ni le poser sur une photo sans aplat noir.

## Couleurs

| Rôle | Token | Sombre | Clair |
| --- | --- | --- | --- |
| Fond | `bg` | #121418 | #f4f5f6 |
| Carte | `surface` | #1b1e24 | #ffffff |
| Texte | `text` | #f4f5f6 | #121418 |
| Or, en aplat | `brand` | #f2b22a | #f2b22a |
| Or, en texte | `brand-text` | #f2b22a | #7d5200 |

- Sur l’or, le texte est toujours noir (`on-brand`).
- Les couleurs `belt-*` montrent un grade, rien d’autre. Pas de bouton bleu parce que la ceinture bleue existe.
- `success` et `error` accompagnent toujours un mot.

## Typographie

- **Archivo Expanded**, de 700 à 900, pour les titres et les heures du planning. Elle est large et épaisse, proche des lettres du logo sans en être une copie.
- **Archivo**, de 400 à 700, pour tout le reste.
- Titres en minuscules avec une majuscule initiale. Les capitales sont réservées au nom du club.
- Les deux polices sont libres (licence OFL) et fournies en `.woff2` : à héberger dans le projet, sans appel à Google Fonts.

## Formes et mise en page

- Coins presque droits (`radius-md`), séparations par un trait de 1px.
- Trois ombres, selon la hauteur : `shadow-sm` au repos (cartes, bouton principal), `shadow-md` au survol et sous l’en-tête, `shadow-lg` pour les menus et fenêtres. Rien sur les champs, les boutons secondaires, les cours annulés ni le logo.
- En thème sombre, une ombre se voit peu : c’est le fond plus clair (`surface`, puis `surface-raised`) qui donne d’abord le relief.
- Largeur maximale du contenu : 1120px. Marge latérale : `space-4` sur mobile, `space-5` au-delà.
- Le seul dessin de la marque est le phénix du logo. Pas de motif décoratif inventé à côté.
- Animations : 150 à 200 ms, sur la couleur uniquement. Aucune si `prefers-reduced-motion` est actif.

## Photos

- Vraies photos du club : entraînements, passages de grade, compétitions. Pas de banque d’images.
- Cadrer sur les prises et les visages, lumière naturelle de la salle, couleurs non retouchées.
- Accord écrit des personnes visibles, et des parents pour les mineurs.

## Icônes

Icônes au trait de 2px, comme [Lucide](https://lucide.dev), en 20 ou 24px, dans la couleur du texte voisin. Toujours avec un libellé, sauf fermer et menu, qui prennent un `aria-label`.

## Ton

On tutoie, on parle simplement, on explique les mots du tatami.

| À écrire | À éviter |
| --- | --- |
| Ton premier cours est un essai. Viens avec un short et un t-shirt. | Rejoins l’élite et dépasse tes limites ! |
| Avec kimono (gi) | Gi |
| Ce cours est complet. Le suivant est jeudi. | Erreur : capacité maximale atteinte |

Le tutoiement et les exemples restent à valider avec le club.

## À confirmer avec le club

- Le logo en version vectorielle officielle. Les SVG d’ici sont tracés d’après une image de 379 × 510 px.
- Les règles d’usage du nom et du logo, si le club dépend du réseau PS Phoenix.
- Les horaires, tarifs, adresse et professeurs. Ceux des aperçus sont des exemples.
