# Images du site PS Phoenix

Copier tout le contenu de `public/` dans `phoenix-web/public/`, puis supprimer l'icône fournie par Vite.

## À mettre dans le `<head>` de `phoenix-web/index.html`

```html
<link rel="icon" href="/favicon.ico" sizes="32x32">
<link rel="icon" href="/favicon.svg" type="image/svg+xml">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
<link rel="manifest" href="/site.webmanifest">
<meta name="theme-color" content="#121418">
<meta property="og:title" content="PS Phoenix, jiu-jitsu brésilien à Aulnay-sous-Bois">
<meta property="og:type" content="website">
<meta property="og:image" content="https://ADRESSE-DU-SITE/partage.png">
```

`og:image` demande l'adresse complète du site.

## Dans React

```tsx
<img src="/logos/logo-entete-or.svg" alt="PS Phoenix, accueil" height={44} />
<img src="/ceintures/ceinture-bleue.svg" alt="Ceinture bleue" width={88} height={16} />
```

## Photos à remplacer

Garder le même nom de fichier et le format WebP : le code n'aura pas à changer.

| Fichier | Taille | Page |
| --- | --- | --- |
| `photos/club.webp` | 1200 × 832 px | Accueil |
| `photos/entrainement.webp` | 1200 × 692 px | Le JJB |
| `photos/professeur.webp` | 800 × 560 px | Professeurs, une photo par personne |
| `photos/article.webp` | 1200 × 675 px | Blog, une image par article |
| `photos/plan.webp` | 1200 × 648 px | Accueil et Contact |

Demander l'accord écrit des personnes visibles sur les photos.
