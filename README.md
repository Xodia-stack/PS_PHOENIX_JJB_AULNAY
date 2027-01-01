# PS Phoenix

<img src="docs/graphic_charter/kit/logos/logo-original.png" alt="Logo PS Phoenix Brazilian Jiu-Jitsu" width="180">

Site du club de jiu-jitsu brésilien PS Phoenix, à Aulnay-sous-Bois ([Instagram](https://www.instagram.com/psphoenix.aulnay/)).

- **Visiteurs** : présentation du club, planning, tarifs, professeurs, blog et demande de cours d'essai
- **Adhérents** : réservation des séances, historique et suivi de la ceinture
- **Administrateurs** : séances, présences, comptes, demandes et articles

| Couche | Technologies | Dossier |
| --- | --- | --- |
| Front | React, TypeScript, Vite | `phoenix-web/` |
| Back | Java, Spring Boot | `phoenix-api/` |
| Base de données | PostgreSQL | `phoenix-db/` |

> **État du projet** : conception terminée, base de données prête. Les dossiers `phoenix-web/` et `phoenix-api/` restent à créer : les commandes sont décrites ci-dessous.

# phoenix-web

- `npm create vite@latest phoenix-web -- --template react-ts`
- vider les fichiers inutiles
- copier `tokens.css`, `composants.css` et `fonts/` depuis [`docs/graphic_charter/kit`](docs/graphic_charter/kit) vers `phoenix-web/src/styles`
- copier `logos/` vers `phoenix-web/src/assets`

## Styles globaux

Trois fichiers CSS, dans `phoenix-web/src/styles`, s'appliquent à tout le site :

| Fichier | Rôle |
| --- | --- |
| `reset.css` | Retire les styles par défaut du navigateur : marges, puces des listes, soulignement des liens, police des champs et des boutons (à écrire) |
| [`tokens.css`](docs/graphic_charter/kit/tokens.css) | Charte graphique : polices, couleurs des deux thèmes, ombres, espacements, arrondis et tailles de texte |
| [`composants.css`](docs/graphic_charter/kit/composants.css) | Styles du bouton, de la ceinture, de la ligne de planning, du champ et de l'en-tête |

Ils sont importés dans `phoenix-web/src/main.tsx`, avant `App`, pour que les styles des composants passent après :

```tsx
import "./styles/reset.css";
import "./styles/tokens.css";
import "./styles/composants.css";
import App from "./App.tsx";
```

L'ordre compte : `composants.css` utilise les variables de `tokens.css`, et les deux passent après `reset.css`.

Dans les composants, utiliser les variables plutôt que des valeurs écrites en dur :

```css
.card {
  padding: var(--space-5);
  border: 1px solid var(--border);
  border-radius: var(--radius-md);
  color: var(--text);
  background-color: var(--surface);
  box-shadow: var(--shadow-sm);
}
```

Le thème sombre s'affiche par défaut. Pour le thème clair, mettre `data-theme="clair"` sur la balise `<html>`.

Les titres et les marges s'adaptent à l'écran :

| Écran | Largeur | Contenu | Marges | `.text-display` | `.text-h1` |
| --- | --- | --- | --- | --- | --- |
| Ordinateur et tablette | plus de 640 px | 1120 px maximum | 24 px minimum | 72 px | 44 px |
| Mobile | 640 px et moins | toute la largeur | 16 px | 44 px | 32 px |

# phoenix-api

- générer le projet sur [start.spring.io](https://start.spring.io) : Maven, Java 21 ou plus récent, format Jar, artifact `phoenix-api`
- dépendances : Spring Web, Spring Data JPA, Spring Security, Validation, PostgreSQL Driver, Spring Boot DevTools
- décompresser à la racine du projet, pour obtenir le dossier `phoenix-api/`
- remplir `phoenix-api/src/main/resources/application.properties` et le fichier `phoenix-api/.env`

```properties
spring.config.import=optional:file:.env[.properties]
server.port=${API_PORT:8080}
spring.datasource.url=jdbc:postgresql://${DB_HOST:localhost}:${DB_PORT:5432}/${DB_DATABASE}
spring.datasource.username=${DB_USER}
spring.datasource.password=${DB_PASSWORD}
spring.jpa.hibernate.ddl-auto=none
```

`ddl-auto=none` : les tables viennent de `phoenix-db/schema.sql`, Hibernate ne doit pas les modifier.

Le fichier `phoenix-api/.env` contient le mot de passe de la base : l'ajouter à `.gitignore` et ne versionner que `.env.sample`.

Dès que Spring Security est installé, toutes les routes demandent une connexion. Les routes publiques, comme le planning, sont à ouvrir une par une.

# phoenix-db

## MCD

<img width="1520" height="1183" alt="MCD_JJB" src="https://github.com/user-attachments/assets/0ed60117-5e2a-4289-ab37-658a7c82491f" />


| Association | Entité A | Card. | Entité B | Card. |
| --- | --- | --- | --- | --- |
| OBTENIR (`obtained_on`) | USER | 0,N | BELT | 0,N |
| DEMANDER | USER | 0,N | PASSWORD_RESET | 1,1 |
| DÉTENIR | COACH | 1,1 | BELT | 0,N |
| ASSURER | COACH | 0,N | COURSE | 1,1 |
| ANIMER | COACH | 0,N | SESSION | 1,1 |
| PLANIFIER | COURSE | 0,N | SESSION | 0,1 |
| RÉSERVER (`booked_at`, `attended`) | USER | 0,N | SESSION | 0,N |
| RÉDIGER | USER | 0,N | ARTICLE | 0,1 |
| CLASSER | ARTICLE | 1,1 | CATEGORY | 0,N |
| ÉCRIRE | USER | 0,N | COMMENT | 1,1 |
| CONCERNER | COMMENT | 1,1 | ARTICLE | 0,N |

`PLAN`, `TRIAL_REQUEST` et `CONTACT_MESSAGE` sont des entités indépendantes : les tarifs sont seulement affichés, et les deux formulaires ne demandent pas de compte.

`COURSE` est l'horaire type de la semaine, affiché aux visiteurs. `SESSION` est la séance datée qu'un adhérent réserve.

Schéma modifiable sur [excalidraw.com](https://excalidraw.com) : [`docs/mcd-ps-phoenix.excalidraw`](docs/mcd-ps-phoenix.excalidraw)

## MLD

<img width="1548" height="1054" alt="MLD_JJB" src="https://github.com/user-attachments/assets/a69cb254-093e-4a69-8f32-fa50a83e458a" />

Clé primaire : `id`, sauf dans `user_belts` et `bookings`, où elle est composée des deux clés étrangères. Clé étrangère : `#`.

- **users** (`id`, first_name, last_name, email, password_hash, role, status, weight_class, created_at)
- **password_reset_tokens** (`id`, token_hash, expires_at, used_at, `#user_id` → users)
- **belts** (`id`, name, color, rank_order)
- **user_belts** (`#user_id` → users, `#belt_id` → belts, obtained_on)
- **coaches** (`id`, first_name, last_name, specialty, bio, photo_url, is_visible, `#belt_id` → belts)
- **courses** (`id`, weekday, start_time, end_time, level, capacity, is_active, `#coach_id` → coaches)
- **sessions** (`id`, starts_at, ends_at, level, capacity, status, `#course_id` → courses, `#coach_id` → coaches)
- **bookings** (`#user_id` → users, `#session_id` → sessions, booked_at, attended)
- **categories** (`id`, name, slug)
- **articles** (`id`, title, slug, content, image_url, status, published_at, created_at, `#category_id` → categories, `#author_id` → users)
- **comments** (`id`, content, created_at, updated_at, `#article_id` → articles, `#user_id` → users)
- **plans** (`id`, name, price, duration_months, description, is_active, display_order)
- **trial_requests** (`id`, name, email, desired_date, message, status, created_at)
- **contact_messages** (`id`, name, email, message, is_read, created_at)

Schéma modifiable : [`docs/mld-ps-phoenix.excalidraw`](docs/mld-ps-phoenix.excalidraw)

### Contraintes

- `users.email` est unique, sans tenir compte des majuscules
- `sessions.course_id` et `articles.author_id` peuvent être `NULL` (cardinalité 0,1) ; les autres clés étrangères sont obligatoires
- `bookings` : le couple (`user_id`, `session_id`) est la clé primaire, un adhérent ne réserve qu'une fois la même séance
- `role` : `MEMBER` ou `ADMIN`
- `level` : `ALL`, `BEGINNER` ou `ADVANCED`

# MPD - PS Phoenix (PostgreSQL)

Modèle Physique de Données : 14 tables, avec types PostgreSQL, clés et contraintes.

| Script | Contenu |
| --- | --- |
| [`phoenix-db/schema.sql`](phoenix-db/schema.sql) | Tables, contraintes, index, les 5 ceintures et les 4 catégories du blog |
| [`phoenix-db/seed.sql`](phoenix-db/seed.sql) | Données de test, pour le développement uniquement |

```mermaid
erDiagram
    belts ||--o{ user_belts : "belt_id"
    users ||--o{ user_belts : "user_id"
    users ||--o{ password_reset_tokens : "user_id"
    belts ||--o{ coaches : "belt_id"
    coaches ||--o{ courses : "coach_id"
    coaches ||--o{ sessions : "coach_id"
    courses |o--o{ sessions : "course_id"
    users ||--o{ bookings : "user_id"
    sessions ||--o{ bookings : "session_id"
    categories ||--o{ articles : "category_id"
    users |o--o{ articles : "author_id"
    articles ||--o{ comments : "article_id"
    users ||--o{ comments : "user_id"

    users {
        BIGINT id PK
        VARCHAR(80) first_name "NOT NULL"
        VARCHAR(80) last_name "NOT NULL"
        VARCHAR(254) email "NOT NULL, unique, sans tenir compte des majuscules"
        VARCHAR(255) password_hash "NOT NULL, hash BCrypt"
        VARCHAR(10) role "NOT NULL, MEMBER ou ADMIN"
        VARCHAR(10) status "NOT NULL, PENDING, ACTIVE ou DISABLED"
        VARCHAR(30) weight_class
        TIMESTAMPTZ created_at "NOT NULL"
    }
    password_reset_tokens {
        BIGINT id PK
        BIGINT user_id FK "NOT NULL, ON DELETE CASCADE"
        VARCHAR(255) token_hash UK "NOT NULL, unique"
        TIMESTAMPTZ expires_at "NOT NULL"
        TIMESTAMPTZ used_at "NULL = pas encore utilisé"
    }
    belts {
        BIGINT id PK
        VARCHAR(30) name UK "NOT NULL, unique"
        VARCHAR(20) color UK "NOT NULL, unique, suffixe du token CSS"
        SMALLINT rank_order UK "NOT NULL, unique, > 0"
    }
    user_belts {
        BIGINT user_id PK, FK "ON DELETE CASCADE"
        BIGINT belt_id PK, FK "ON DELETE RESTRICT"
        DATE obtained_on "NOT NULL"
    }
    coaches {
        BIGINT id PK
        BIGINT belt_id FK "NOT NULL, ON DELETE RESTRICT"
        VARCHAR(80) first_name "NOT NULL"
        VARCHAR(80) last_name "NOT NULL"
        VARCHAR(120) specialty
        TEXT bio
        VARCHAR(500) photo_url
        BOOLEAN is_visible "NOT NULL"
    }
    courses {
        BIGINT id PK
        BIGINT coach_id FK "NOT NULL, ON DELETE RESTRICT"
        SMALLINT weekday "NOT NULL, 1 = lundi, 7 = dimanche"
        TIME start_time "NOT NULL"
        TIME end_time "NOT NULL, > start_time"
        VARCHAR(12) level "NOT NULL, ALL, BEGINNER ou ADVANCED"
        SMALLINT capacity "NOT NULL, > 0"
        BOOLEAN is_active "NOT NULL"
    }
    sessions {
        BIGINT id PK
        BIGINT course_id FK "ON DELETE SET NULL, NULL = séance ponctuelle"
        BIGINT coach_id FK "NOT NULL, ON DELETE RESTRICT"
        TIMESTAMPTZ starts_at "NOT NULL"
        TIMESTAMPTZ ends_at "NOT NULL, > starts_at"
        VARCHAR(12) level "NOT NULL, ALL, BEGINNER ou ADVANCED"
        SMALLINT capacity "NOT NULL, > 0"
        VARCHAR(10) status "NOT NULL, SCHEDULED ou CANCELLED"
    }
    bookings {
        BIGINT user_id PK, FK "ON DELETE CASCADE"
        BIGINT session_id PK, FK "ON DELETE CASCADE"
        TIMESTAMPTZ booked_at "NOT NULL"
        BOOLEAN attended "NULL = pas encore pointé"
    }
    categories {
        BIGINT id PK
        VARCHAR(60) name UK "NOT NULL, unique"
        VARCHAR(60) slug UK "NOT NULL, unique"
    }
    articles {
        BIGINT id PK
        BIGINT category_id FK "NOT NULL, ON DELETE RESTRICT"
        BIGINT author_id FK "ON DELETE SET NULL"
        VARCHAR(160) title "NOT NULL"
        VARCHAR(180) slug UK "NOT NULL, unique"
        TEXT content "NOT NULL"
        VARCHAR(500) image_url
        VARCHAR(10) status "NOT NULL, DRAFT ou PUBLISHED"
        TIMESTAMPTZ published_at "obligatoire si PUBLISHED"
        TIMESTAMPTZ created_at "NOT NULL"
    }
    comments {
        BIGINT id PK
        BIGINT article_id FK "NOT NULL, ON DELETE CASCADE"
        BIGINT user_id FK "NOT NULL, ON DELETE CASCADE"
        TEXT content "NOT NULL"
        TIMESTAMPTZ created_at "NOT NULL"
        TIMESTAMPTZ updated_at
    }
    plans {
        BIGINT id PK
        VARCHAR(80) name UK "NOT NULL, unique"
        NUMERIC price "(8,2), NOT NULL, >= 0"
        SMALLINT duration_months "NOT NULL, > 0"
        TEXT description
        BOOLEAN is_active "NOT NULL"
        SMALLINT display_order "NOT NULL"
    }
    trial_requests {
        BIGINT id PK
        VARCHAR(160) name "NOT NULL"
        VARCHAR(254) email "NOT NULL"
        DATE desired_date "NOT NULL"
        TEXT message
        VARCHAR(10) status "NOT NULL, NEW ou PROCESSED"
        TIMESTAMPTZ created_at "NOT NULL"
    }
    contact_messages {
        BIGINT id PK
        VARCHAR(160) name "NOT NULL"
        VARCHAR(254) email "NOT NULL"
        TEXT message "NOT NULL"
        BOOLEAN is_read "NOT NULL"
        TIMESTAMPTZ created_at "NOT NULL"
    }
```

## Contraintes principales

| Contrainte | Table | Rôle |
|---|---|---|
| `UNIQUE (lower(email))` | users | Un seul compte par adresse email |
| `PRIMARY KEY (user_id, session_id)` | bookings | Impossible de réserver deux fois la même séance |
| `PRIMARY KEY (user_id, belt_id)` | user_belts | Une ceinture ne s'obtient qu'une fois |
| `UNIQUE (course_id, starts_at)` | sessions | Un cours n'a pas deux séances au même moment |
| `CHECK (role IN ('MEMBER', 'ADMIN'))` | users | Rôles autorisés |
| `CHECK (status IN ('PENDING', 'ACTIVE', 'DISABLED'))` | users | Un compte attend la validation du club |
| `CHECK (capacity > 0)` | courses, sessions | Une séance a au moins une place |
| `CHECK (ends_at > starts_at)` | sessions | La fin est après le début |
| `CHECK (status = 'DRAFT' OR published_at IS NOT NULL)` | articles | Un article publié a une date |

La base ne vérifie pas qu'une séance est complète. C'est à l'API de le faire, dans une transaction qui verrouille la séance (`SELECT ... FOR UPDATE`).

## Règles de suppression (ON DELETE)

| Règle | Clés étrangères | Effet quand on supprime la ligne parent |
|---|---|---|
| `CASCADE` | bookings, comments, password_reset_tokens, user_belts.user_id | Les lignes liées sont supprimées avec |
| `SET NULL` | sessions.course_id, articles.author_id | La séance reste sans cours type, l'article reste sans auteur |
| `RESTRICT` | coaches.belt_id, user_belts.belt_id, courses.coach_id, sessions.coach_id, articles.category_id | La suppression est refusée tant qu'il reste des lignes liées |

## Choix de types

- `BIGINT GENERATED BY DEFAULT AS IDENTITY` : identifiant généré automatiquement, compatible avec `GenerationType.IDENTITY` de JPA.
- `TIMESTAMPTZ` pour les dates avec heure : une séance garde la bonne heure en été comme en hiver.
- `NUMERIC(8,2)` pour les prix : montant exact, sans erreur d'arrondi.
- `VARCHAR(n)` quand une longueur maximale a du sens (nom, email), `TEXT` pour les contenus longs (article, bio, message).
- `password_hash` : seul le hash BCrypt est stocké, jamais le mot de passe en clair.

# Conception

## User stories

38 user stories, classées par priorité (MoSCoW) :

| Priorité | Nombre |
| --- | --- |
| Must have | 16 |
| Should have | 15 |
| Could have | 6 |
| Won't have | 1 |

## Zoning

Organisation des grandes zones de chaque page : [`docs/zoning`](docs/zoning), avec 21 écrans en desktop et 24 en mobile.

| Accueil | Réserver |
| --- | --- |
| <img src="docs/zoning/desktop/01-accueil.png" alt="Zoning de l'accueil" width="400"> | <img src="docs/zoning/desktop/13-reserver.png" alt="Zoning de la page Réserver" width="400"> |

## Wireframes

Structure détaillée des pages, sans les couleurs ni les visuels : [`docs/wireframe`](docs/wireframe), avec les mêmes écrans.

| Accueil | Réserver |
| --- | --- |
| <img src="docs/wireframe/desktop/01-accueil.png" alt="Wireframe de l'accueil" width="400"> | <img src="docs/wireframe/desktop/13-reserver.png" alt="Wireframe de la page Réserver" width="400"> |

| Accueil mobile | Réserver mobile | Présences mobile |
| --- | --- | --- |
| <img src="docs/wireframe/mobile/02-accueil.png" alt="Wireframe mobile de l'accueil" width="220"> | <img src="docs/wireframe/mobile/15-reserver.png" alt="Wireframe mobile de la page Réserver" width="220"> | <img src="docs/wireframe/mobile/20-admin-inscrits-d-une-seance.png" alt="Wireframe mobile de la feuille de présence" width="220"> |

## Charte graphique

Construite à partir du logo du club : [`docs/graphic_charter`](docs/graphic_charter)

<img src="docs/graphic_charter/03-composants-theme-sombre.png" alt="Composants en thème sombre" width="600">

| Élément | Valeur | Utilisation |
| --- | --- | --- |
| Or | `#f2b22a` | Bouton principal, page active, logo |
| Noir | `#121418` | Fond du thème sombre, texte du thème clair, texte sur l'or |
| Gris carte | `#1b1e24` | Cartes et champs en thème sombre |
| Blanc cassé | `#f4f5f6` | Texte du thème sombre, fond du thème clair |
| Or foncé | `#7d5200` | Liens en thème clair |
| Archivo Expanded | 700, 800, 900 | Titres et heures du planning |
| Archivo | 400, 600 | Textes et boutons |

Les règles d'usage sont dans [`CHARTE.md`](docs/graphic_charter/kit/CHARTE.md), et les couleurs, tailles et espacements dans [`tokens.css`](docs/graphic_charter/kit/tokens.css).

# Structure du projet

```
ps-phoenix/
├── docs/           MCD, MLD, zoning, wireframes et charte graphique
├── phoenix-api/    API Java et Spring Boot (à créer)
├── phoenix-db/     scripts SQL : tables et données de test
├── phoenix-web/    site React, Vite et TypeScript (à créer)
└── readme.md
```

# Installation

## Prérequis

- Node.js et npm
- Java 17 ou plus récent (JDK)
- PostgreSQL 14 ou plus récent (scripts testés avec la version 16)
- Git

## 1. Récupérer le projet

```bash
git clone <url-du-depot> ps-phoenix
cd ps-phoenix
```

## 2. Créer la base de données

Se connecter avec l'administrateur PostgreSQL :

```bash
psql -U postgres
```

Puis créer l'utilisateur et la base (`\password` demande le mot de passe à choisir) :

```sql
CREATE ROLE ps_phoenix_user WITH LOGIN;
\password ps_phoenix_user
CREATE DATABASE ps_phoenix OWNER ps_phoenix_user;
\q
```

Sous Windows, définir l'encodage pour éviter les problèmes d'accents :

- PowerShell : `$env:PGCLIENTENCODING = "UTF8"`
- Git Bash : `export PGCLIENTENCODING=UTF8`

Créer les tables, puis insérer les données de test, depuis la racine du projet :

```bash
psql -U ps_phoenix_user -d ps_phoenix -v ON_ERROR_STOP=1 -f phoenix-db/schema.sql
psql -U ps_phoenix_user -d ps_phoenix -v ON_ERROR_STOP=1 -f phoenix-db/seed.sql
```

> `schema.sql` supprime puis recrée toutes les tables : le relancer efface les données existantes.

> `seed.sql` crée un compte administrateur dont le mot de passe est écrit dans le fichier : ne jamais le lancer en production.

## 3. Lancer l'API

Une fois le dossier `phoenix-api/` créé, copier `.env.sample` vers `.env`, puis renseigner `DB_PASSWORD` :

| Variable | Valeur en local |
| --- | --- |
| `API_PORT` | `8080` |
| `DB_HOST` | `localhost` |
| `DB_PORT` | `5432` |
| `DB_DATABASE` | `ps_phoenix` |
| `DB_USER` | `ps_phoenix_user` |
| `DB_PASSWORD` | mot de passe choisi à l'étape 2 |

```bash
cd phoenix-api
./mvnw spring-boot:run
```

Sous PowerShell : `.\mvnw spring-boot:run`

L'API répond sur http://localhost:8080.

## 4. Lancer le site

Une fois le dossier `phoenix-web/` créé, dans un second terminal, depuis la racine du projet :

```bash
cd phoenix-web
npm install
```

Copier `.env.sample` vers `.env` :

| Variable | Valeur en local |
| --- | --- |
| `VITE_API_URL` | `http://localhost:8080` |

```bash
npm run dev
```

Le site est accessible sur http://localhost:5173.
