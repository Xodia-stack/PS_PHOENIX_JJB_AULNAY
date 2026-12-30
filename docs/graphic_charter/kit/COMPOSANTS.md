# Composants

Classes de `composants.css`, avec leur HTML.

## Button

Bouton d’action, principal (`psp-btn`) ou secondaire (`psp-btn psp-btn--secondary`).

- Un seul bouton principal par écran ou par carte.
- Le libellé dit ce qui se passe : « Réserver un cours », pas « Valider ».
- Hauteur minimale 48px, confortable au pouce.
- Texte en `on-brand` sur `brand` : jamais de blanc sur l’or.

Props React conseillées : `variant: "primary" | "secondary"`, `disabled`, `onClick`, `children`.

```html
<div class="r"><button class="psp-btn">Réserver un cours</button><button class="psp-btn is-hover">Au survol</button><button class="psp-btn is-focus">Au clavier</button><button class="psp-btn psp-btn--secondary">Voir le planning</button><button class="psp-btn" disabled>Cours complet</button></div>
```

## Belt

Grade d’un adhérent ou d’un professeur : la ceinture et son nom écrit.

- Le nom de la couleur est toujours affiché : la couleur seule ne suffit pas.
- Barre noire au bout de la ceinture, rouge pour la ceinture noire. Les barrettes (degrés) ne sont pas affichées.
- Grades adultes, dans l’ordre : blanche, bleue, violette, marron, noire.
- Le club n’accueille pas encore d’enfants : les ceintures grise, jaune, orange et verte (moins de 16 ans) seront à ajouter si une section enfants ouvre.

Props React conseillées : `grade`.

```html
<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:18px 24px"><span class="psp-belt" style="--belt:var(--belt-white)"><span class="psp-belt__band"><span class="psp-belt__bar"></span></span>Blanche</span><span class="psp-belt" style="--belt:var(--belt-blue)"><span class="psp-belt__band"><span class="psp-belt__bar"></span></span>Bleue</span><span class="psp-belt" style="--belt:var(--belt-purple)"><span class="psp-belt__band"><span class="psp-belt__bar"></span></span>Violette</span><span class="psp-belt" style="--belt:var(--belt-brown)"><span class="psp-belt__band"><span class="psp-belt__bar"></span></span>Marron</span><span class="psp-belt psp-belt--black" style="--belt:var(--belt-black)"><span class="psp-belt__band"><span class="psp-belt__bar"></span></span>Noire</span></div>
```

## SessionRow

Une ligne du planning : heure, nom du cours, places restantes et état.

- L’heure passe en premier, c’est ce qu’on cherche.
- Les états s’écrivent en toutes lettres : « Réservé », « Complet », « Annulé ».
- Sous 640px, la ligne passe sur une colonne.
- Les horaires de l’aperçu sont des exemples, pas ceux du club.

Props React conseillées : `startTime`, `duration`, `title`, `seatsLeft`, `status`.

```html
<div style="display:grid;gap:12px">
<article class="psp-session"><div class="psp-session__time">19:00<small>1 h 30</small></div><div><h3 class="psp-session__name">Débutants adultes</h3><p class="psp-session__meta">6 places restantes</p></div><button class="psp-btn">Réserver</button></article>
<article class="psp-session"><div class="psp-session__time">20:30<small>1 h 30</small></div><div><h3 class="psp-session__name">Tous niveaux</h3><p class="psp-session__meta">2 places restantes</p></div><span class="psp-session__state psp-session__state--ok">Réservé</span></article>
<article class="psp-session is-off"><div class="psp-session__time">17:30<small>1 h</small></div><div><h3 class="psp-session__name">Compétition</h3><p class="psp-session__meta">Professeur absent</p></div><span class="psp-session__state psp-session__state--off">Annulé</span></article></div>
```

## Field

Champ de formulaire avec libellé visible, aide et message d’erreur.

- Le libellé reste au-dessus du champ. Pas de placeholder à la place.
- L’erreur dit comment corriger. Relier le message au champ avec `aria-describedby` et mettre `aria-invalid="true"`.

Props React conseillées : `label`, `name`, `type`, `hint`, `error`.

```html
<div style="display:grid;grid-template-columns:1fr 1fr;gap:24px"><div class="psp-field"><label for="a">Prénom</label><input id="a" value="Camille" autocomplete="off"><small>Tel qu’il apparaîtra sur ta licence.</small></div><div class="psp-field is-error"><label for="b">Adresse e-mail</label><input id="b" value="camille@exemple" aria-invalid="true" aria-describedby="e" autocomplete="off"><small id="e">Il manque la fin de l’adresse, par exemple .fr</small></div></div>
```

## SiteHeader

En-tête du site : emblème, nom, navigation et une action.

- L’en-tête reste noir dans les deux thèmes, pour garder l’or du logo sur son fond d’origine.
- La page active porte un trait or de 2px et `aria-current="page"`.
- Sous 640px, la navigation passe dans un menu à construire ; l’action reste visible.
- Les rubriques affichées sont une proposition.

```html
<header class="psp-header"><a class="psp-header__brand" href="#"><img src="logos/logo-entete-or.svg" alt="PS Phoenix, accueil"></a><nav class="psp-nav"><a href="#" aria-current="page">Accueil</a><a href="#">Planning</a><a href="#">Professeurs</a><a href="#">Contact</a></nav><button class="psp-btn">Cours d’essai</button></header>
```
