# 🍽️ Pol-eat-heck : Base de données

> Application web de menus à la semaine avec système de réservation, réalisée pour le BDE dans le cadre d'un projet de 4A ISI.

Ce dépôt contient **uniquement la couche base de données** (SQLite) de l'application : le schéma SQL, le script d'initialisation et la documentation associée.

Projet réalisé par @aymericbeluze (Aymeric Beluze), @TezcatDev (Lucas Vignaud) et @Dilou04 (Dylan Primard).

---

## 📑 Sommaire

1. [Contexte](#-contexte)
2. [Dépôts du projet](#-dépôts-du-projet)
3. [Structure du dépôt](#-structure-du-dépôt)
4. [Prérequis](#-prérequis)
5. [Installation et création de la base](#-installation-et-création-de-la-base)
6. [Vue d'ensemble du modèle de données](#-vue-densemble-du-modèle-de-données)
7. [Dictionnaire des tables](#-dictionnaire-des-tables)
8. [Relations et règles de suppression](#-relations-et-règles-de-suppression)
9. [Contraintes d'intégrité](#-contraintes-dintégrité)
10. [Conventions de données](#-conventions-de-données)
11. [Exemples de requêtes](#-exemples-de-requêtes)
12. [Notes et points d'attention](#-notes-et-points-dattention)
13. [Historique et choix techniques](#-historique-et-choix-techniques)
14. [Convention de commits (Gitmoji)](#-convention-de-commits-gitmoji)

---

## 🎯 Contexte

Pol-eat-heck permet aux étudiants de consulter les menus proposés chaque semaine par le BDE et de **réserver** leur commande pour un créneau de retrait donné. Du côté administration, il est possible de gérer les produits, les menus, leurs disponibilités, les fermetures exceptionnelles et les comptes utilisateurs.

La base de données couvre les besoins fonctionnels suivants :

| Besoin | Tables concernées |
|---|---|
| Comptes utilisateurs, rôle administrateur, blocage de compte | `users` |
| Catalogue de produits à l'unité, avec stock | `product` |
| Menus composés de plusieurs produits | `menu`, `menu_product` |
| Disponibilité des menus selon une période et un jour de la semaine | `availability` |
| Périodes de fermeture du service | `closure` |
| Commandes (réservations) et leur contenu | `orders`, `orders_menu`, `orders_product` |

---

## 🔗 Dépôts du projet

| Partie | Technologies | Lien |
|---|---|---|
| **Base de données** (ce dépôt) | SQLite | — |
| Back-end | Python / FastAPI | https://github.com/TezcatDev/4a-isi-projet-back |
| Front-end | HTML / CSS / JS | https://github.com/TezcatDev/4a-isi-projet-front |

📄 L'ensemble des routes de l'API et le schéma de la base sont également décrits dans le Google Docs du projet :
https://docs.google.com/document/d/1JsLK7t1UwnlfNnzxO9Em7D_7orDRNyrTF7EZwsM0-jA/edit?usp=sharing

---

## 📁 Structure du dépôt

```text
TP5/
├── db_creation.sql   # Schéma complet : 9 tables, clés étrangères et contraintes CHECK
├── db_init.py        # Script Python qui exécute db_creation.sql et crée le fichier .db
├── README.md         # Ce fichier
└── .gitignore        # Ignore les fichiers *.db (la base n'est pas versionnée)
```

> La base générée (`*.db`) est volontairement exclue de Git : la base se recrée à volonté avec le script.

---

## ✅ Prérequis

- **Python 3.x** (le module `sqlite3` est inclus dans la bibliothèque standard, aucune dépendance à installer)
- *(Optionnel)* un client SQLite pour inspecter la base : [DB Browser for SQLite](https://sqlitebrowser.org/), l'extension SQLite de VS Code, ou la CLI `sqlite3`

---

## 🚀 Installation et création de la base

1. Cloner le dépôt puis se placer à la racine :

   ```bash
   git clone <url-du-dépôt-DB>
   cd <dossier-du-dépôt>
   ```

2. Lancer le script d'initialisation :

   ```bash
   python .\db_init.py        # Windows (PowerShell)
   python ./db_init.py        # Linux / macOS
   ```

3. Le message `DB créée` s'affiche et le fichier SQLite est généré dans le dossier courant.

### Ce que fait `db_init.py`

```python
connexion = sqlite3.connect("db_pol-eat-heck.db")                     # crée / ouvre le fichier .db
connexion.executescript(open("db_creation.sql", encoding="utf-8").read())  # exécute tout le schéma
connexion.close()
```

⚠️ Le script **ne supprime pas** une base existante : relancé sur un fichier déjà initialisé, il échouera avec l'erreur `table users already exists`. Pour repartir de zéro, supprimer d'abord le fichier `.db`.

---

## 🗺️ Vue d'ensemble du modèle de données

```mermaid
erDiagram
    users ||--o{ closure : "crée (id_admin)"
    users ||--o{ orders : "passe (id_user)"
    menu ||--o{ availability : "est disponible"
    menu ||--o{ menu_product : "contient"
    product ||--o{ menu_product : "compose"
    orders ||--o{ orders_menu : "contient"
    menu ||--o{ orders_menu : "commandé dans"
    orders ||--o{ orders_product : "contient"
    product ||--o{ orders_product : "commandé dans"

    users {
        INTEGER id PK
        TEXT name UK
        TEXT hashed_pw
        INTEGER admin
        INTEGER blocked
    }
    closure {
        INTEGER id PK
        TEXT start_date
        TEXT end_date
        INTEGER id_admin FK
        TEXT reason
    }
    product {
        INTEGER id PK
        TEXT name
        TEXT description
        INTEGER quantity
        INTEGER price
        INTEGER available
    }
    menu {
        INTEGER id PK
        TEXT name
        TEXT description
        INTEGER quantity
        INTEGER price
    }
    availability {
        INTEGER id PK
        INTEGER id_menu FK
        TEXT start_date
        TEXT end_date
        INTEGER weekday
    }
    menu_product {
        INTEGER id_menu PK, FK
        INTEGER id_product PK, FK
        INTEGER quantity
    }
    orders {
        INTEGER id PK
        INTEGER recovered
        TEXT order_date
        TEXT pickup_date
        TEXT recovered_date
        INTEGER id_user FK
        INTEGER price
    }
    orders_menu {
        INTEGER id_order PK, FK
        INTEGER id_menu PK, FK
        INTEGER quantity
        INTEGER price
    }
    orders_product {
        INTEGER id_order PK, FK
        INTEGER id_product PK, FK
        INTEGER quantity
        INTEGER price
    }
```

Le modèle s'organise en trois blocs :

- **Utilisateurs et administration** : `users`, `closure`
- **Catalogue** : `product`, `menu`, `menu_product`, `availability`
- **Commandes** : `orders`, `orders_menu`, `orders_product`

Les tables `menu_product`, `orders_menu` et `orders_product` sont des **tables d'association** (relations *plusieurs-à-plusieurs*) portant elles-mêmes des attributs (quantité, prix).

---

## 📚 Dictionnaire des tables

### `users` : utilisateurs

Comptes de l'application (étudiants et administrateurs du BDE).

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id` | INTEGER | PK, AUTOINCREMENT | Identifiant unique |
| `name` | TEXT | NOT NULL, **UNIQUE** | Nom d'utilisateur (identifiant de connexion) |
| `hashed_pw` | TEXT | NOT NULL | Mot de passe **haché** (jamais en clair) |
| `admin` | INTEGER | NOT NULL, défaut `0`, CHECK ∈ {0, 1} | `1` = administrateur |
| `blocked` | INTEGER | NOT NULL, défaut `0`, CHECK ∈ {0, 1} | `1` = compte bloqué |

### `closure` : fermetures

Périodes pendant lesquelles le service est fermé (vacances, jours fériés, événements…).

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id` | INTEGER | PK, AUTOINCREMENT | Identifiant unique |
| `start_date` | TEXT | NOT NULL | Début de la fermeture |
| `end_date` | TEXT | NOT NULL, CHECK `end_date >= start_date` | Fin de la fermeture |
| `id_admin` | INTEGER | NOT NULL, FK → `users(id)` | Administrateur ayant créé la fermeture |
| `reason` | TEXT | nullable | Motif (facultatif) |

### `product` : produits

Articles vendus à l'unité (boisson, dessert, sandwich…) et éléments constitutifs des menus.

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id` | INTEGER | PK, AUTOINCREMENT | Identifiant unique |
| `name` | TEXT | NOT NULL | Nom du produit |
| `description` | TEXT | nullable | Description |
| `quantity` | INTEGER | NOT NULL, défaut `0`, CHECK `>= 0` | Quantité en stock |
| `price` | INTEGER | NOT NULL, défaut `0`, CHECK `>= 0` | Prix unitaire |
| `available` | INTEGER | NOT NULL, défaut `1`, CHECK ∈ {0, 1} | `1` = proposé à la vente, `0` = masqué |

### `menu` : menus

Formules proposées (par exemple « plat + dessert + boisson »).

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id` | INTEGER | PK, AUTOINCREMENT | Identifiant unique |
| `name` | TEXT | NOT NULL | Nom du menu |
| `description` | TEXT | nullable | Description |
| `quantity` | INTEGER | NOT NULL, défaut `0`, CHECK `>= 0` | Quantité disponible |
| `price` | INTEGER | NOT NULL, défaut `0`, CHECK `>= 0` | Prix du menu |

### `availability` : disponibilités des menus

Indique **quand** un menu peut être commandé : sur une période (`start_date` → `end_date`) et pour un jour de la semaine précis. C'est ce qui permet de construire le « menu à la semaine ».

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id` | INTEGER | PK, AUTOINCREMENT | Identifiant unique |
| `id_menu` | INTEGER | NOT NULL, FK → `menu(id)` | Menu concerné |
| `start_date` | TEXT | NOT NULL | Début de la période de validité |
| `end_date` | TEXT | NOT NULL, CHECK `end_date >= start_date` | Fin de la période de validité |
| `weekday` | INTEGER | NOT NULL, CHECK entre `1` et `7` | Jour de la semaine (1 à 7) |

Un même menu peut avoir **plusieurs lignes** de disponibilité (par exemple lundi et jeudi sur un mois donné).

### `menu_product` : composition des menus

Table d'association *menu ↔ produit* : liste les produits qui composent un menu, avec leur quantité.

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id_menu` | INTEGER | PK (composite), FK → `menu(id)` | Menu |
| `id_product` | INTEGER | PK (composite), FK → `product(id)` | Produit |
| `quantity` | INTEGER | NOT NULL, défaut `1`, CHECK `> 0` | Nombre d'unités du produit dans le menu |

### `orders` : commandes

Une commande = une réservation passée par un utilisateur, à retirer à une date donnée.

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id` | INTEGER | PK, AUTOINCREMENT | Identifiant unique |
| `recovered` | INTEGER | NOT NULL, défaut `0`, CHECK ∈ {0, 1} | `1` = commande retirée |
| `order_date` | TEXT | NOT NULL, défaut `CURRENT_TIMESTAMP` | Date de passation (renseignée automatiquement) |
| `pickup_date` | TEXT | NOT NULL, CHECK `pickup_date >= order_date` | Date de retrait prévue |
| `recovered_date` | TEXT | nullable | Date de retrait effectif (`NULL` tant que non retirée) |
| `id_user` | INTEGER | NOT NULL, FK → `users(id)` | Utilisateur ayant passé la commande |
| `price` | INTEGER | NOT NULL, défaut `0`, CHECK `>= 0` | Prix total de la commande |

### `orders_menu` : menus d'une commande

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id_order` | INTEGER | PK (composite), FK → `orders(id)` | Commande |
| `id_menu` | INTEGER | PK (composite), FK → `menu(id)` | Menu commandé |
| `quantity` | INTEGER | NOT NULL, défaut `1`, CHECK `> 0` | Nombre de menus commandés |
| `price` | INTEGER | NOT NULL, défaut `0`, CHECK `>= 0` | Prix enregistré au moment de la commande |

### `orders_product` : produits à l'unité d'une commande

| Colonne | Type | Contraintes | Description |
|---|---|---|---|
| `id_order` | INTEGER | PK (composite), FK → `orders(id)` | Commande |
| `id_product` | INTEGER | PK (composite), FK → `product(id)` | Produit commandé |
| `quantity` | INTEGER | NOT NULL, défaut `1`, CHECK `> 0` | Nombre d'unités commandées |
| `price` | INTEGER | NOT NULL, défaut `0`, CHECK `>= 0` | Prix enregistré au moment de la commande |

---

## 🔐 Relations et règles de suppression

Le choix entre `CASCADE` et `RESTRICT` suit une logique simple : **ce qui n'a pas de sens sans son parent est supprimé avec lui ; ce qui constitue un historique est protégé.**

| Clé étrangère | Référence | `ON UPDATE` | `ON DELETE` | Raison |
|---|---|---|---|---|
| `closure.id_admin` | `users.id` | CASCADE | **RESTRICT** | On ne peut pas supprimer un admin qui a créé des fermetures |
| `orders.id_user` | `users.id` | CASCADE | **RESTRICT** | On ne peut pas supprimer un utilisateur qui a des commandes (historique conservé) |
| `availability.id_menu` | `menu.id` | CASCADE | **CASCADE** | Supprimer un menu supprime ses disponibilités |
| `menu_product.id_menu` | `menu.id` | CASCADE | **CASCADE** | Supprimer un menu supprime sa composition |
| `menu_product.id_product` | `product.id` | CASCADE | **RESTRICT** | On ne peut pas supprimer un produit utilisé dans un menu |
| `orders_menu.id_order` | `orders.id` | CASCADE | **CASCADE** | Supprimer une commande supprime ses lignes |
| `orders_menu.id_menu` | `menu.id` | CASCADE | **RESTRICT** | On ne peut pas supprimer un menu déjà commandé |
| `orders_product.id_order` | `orders.id` | CASCADE | **CASCADE** | Supprimer une commande supprime ses lignes |
| `orders_product.id_product` | `product.id` | CASCADE | **RESTRICT** | On ne peut pas supprimer un produit déjà commandé |

**Conséquences pratiques :**

- Pour retirer un produit ou un menu du catalogue sans casser l'historique des commandes, on utilise le champ `product.available = 0` (désactivation) plutôt qu'un `DELETE`.
- Pour désactiver un utilisateur, on utilise `users.blocked = 1` plutôt qu'un `DELETE`.

---

## 🛡️ Contraintes d'intégrité

Toutes les contraintes sont nommées (`CONSTRAINT nom ...`), ce qui facilite le débogage : le message d'erreur SQLite indique laquelle a été violée.

| Table | Contrainte | Règle |
|---|---|---|
| `users` | `users_admin` | `admin` vaut 0 ou 1 |
| `users` | `users_blocked` | `blocked` vaut 0 ou 1 |
| `closure` | `closure_dates` | `end_date >= start_date` |
| `product` | `product_quantity` | `quantity >= 0` |
| `product` | `product_price` | `price >= 0` |
| `product` | `product_available` | `available` vaut 0 ou 1 |
| `menu` | `menu_quantity` | `quantity >= 0` |
| `menu` | `menu_price` | `price >= 0` |
| `availability` | `availability_dates` | `end_date >= start_date` |
| `availability` | `availability_weekday` | `weekday` entre 1 et 7 |
| `menu_product` | `menu_product_quantity` | `quantity > 0` |
| `orders` | `orders_price` | `price >= 0` |
| `orders` | `orders_pickup` | `pickup_date >= order_date` |
| `orders` | `orders_recovered` | `recovered` vaut 0 ou 1 |
| `orders_menu` | `orders_menu_quantity` | `quantity > 0` |
| `orders_menu` | `orders_menu_price` | `price >= 0` |
| `orders_product` | `orders_product_quantity` | `quantity > 0` |
| `orders_product` | `orders_product_price` | `price >= 0` |

Les contraintes `UNIQUE` (`users.name`) et les clés primaires composites (`menu_product`, `orders_menu`, `orders_product`) empêchent en plus les doublons : un même produit ne peut apparaître qu'**une seule fois** par menu ou par commande (on joue sur `quantity` pour en commander plusieurs).

---

## 📐 Conventions de données

| Sujet | Convention dans le schéma |
|---|---|
| **Booléens** | SQLite n'a pas de type booléen : on utilise `INTEGER` avec `0` (faux) / `1` (vrai), verrouillé par un `CHECK` |
| **Dates** | Stockées en `TEXT`. Les comparaisons des `CHECK` (`end_date >= start_date`, `pickup_date >= order_date`) sont des comparaisons de chaînes : il faut donc **utiliser un format ISO 8601** (`YYYY-MM-DD` ou `YYYY-MM-DD HH:MM:SS`) pour qu'elles soient correctes |
| **Date de commande** | `order_date` utilise `CURRENT_TIMESTAMP` de SQLite, au format `YYYY-MM-DD HH:MM:SS` en **UTC** |
| **Jours de la semaine** | `weekday` de `1` à `7`. La correspondance exacte (1 = lundi) est à fixer côté back-end et à garder cohérente |
| **Prix** | Stockés en `INTEGER` (pas de flottants, donc pas d'erreurs d'arrondi). L'unité (centimes ou euros entiers) est à définir côté application |
| **Mots de passe** | Seul le hash est stocké (`hashed_pw`). Le hachage est à réaliser côté back-end |
| **Nommage** | Tables et colonnes en anglais, clés étrangères préfixées `id_` |

---

## 🔎 Exemples de requêtes

> Les exemples ci-dessous sont indicatifs et à adapter à l'usage fait côté back-end.

**Lister les produits d'un menu :**

```sql
SELECT m.name AS menu, p.name AS produit, mp.quantity
FROM menu m
JOIN menu_product mp ON mp.id_menu = m.id
JOIN product p       ON p.id = mp.id_product
WHERE m.id = 1;
```

**Menus disponibles un jour donné** (ici le jour de semaine 3, à une date donnée) :

```sql
SELECT m.*
FROM menu m
JOIN availability a ON a.id_menu = m.id
WHERE a.weekday = 3
  AND '2026-12-02' BETWEEN a.start_date AND a.end_date
  AND m.quantity > 0;
```

**Vérifier qu'une date n'est pas dans une période de fermeture :**

```sql
SELECT COUNT(*) AS fermé
FROM closure
WHERE '2026-12-24' BETWEEN start_date AND end_date;
```

**Détail complet d'une commande (menus + produits) :**

```sql
SELECT 'menu' AS type, m.name, om.quantity, om.price
FROM orders_menu om JOIN menu m ON m.id = om.id_menu
WHERE om.id_order = 1
UNION ALL
SELECT 'produit', p.name, op.quantity, op.price
FROM orders_product op JOIN product p ON p.id = op.id_product
WHERE op.id_order = 1;
```

**Commandes à retirer, triées par date de retrait :**

```sql
SELECT o.id, u.name, o.pickup_date, o.price
FROM orders o
JOIN users u ON u.id = o.id_user
WHERE o.recovered = 0
ORDER BY o.pickup_date;
```

**Marquer une commande comme retirée :**

```sql
UPDATE orders
SET recovered = 1, recovered_date = CURRENT_TIMESTAMP
WHERE id = 1;
```

**Désactiver un produit sans casser l'historique :**

```sql
UPDATE product SET available = 0 WHERE id = 1;
```

---

## ⚠️ Notes et points d'attention

1. **`db_init.py`** échoue si les tables existent déjà (voir plus haut). Supprimer le fichier `.db` pour réinitialiser.

2. **Le fichier `.db` n'est pas versionné** (`.gitignore`). Chaque développeur recrée sa propre base locale avec `db_init.py`. La base livrée avec le projet est **vide** : aucune donnée de départ n'est fournie.

3. **Prix « figé » dans les commandes.** Le prix est copié dans `orders_menu` et `orders_product` au moment de la commande : une modification ultérieure du tarif dans `menu` ou `product` ne modifie donc pas les commandes passées. C'est le comportement attendu pour un historique fiable.

4. **Chevauchement des disponibilités.** Le schéma n'empêche pas deux lignes d'`availability` de se chevaucher pour un même menu et un même jour.

---

## 🧭 Historique et choix techniques

- Le projet a d'abord été conçu pour **MySQL**, puis migré vers **SQLite** (commit `🗃️ Changement MySQL -> SQLite`) : SQLite ne demande aucun serveur, la base tient dans un seul fichier, ce qui simplifie le déploiement.
- Les tables ont été créées une par une, chacune avec son commit : `users`, `closure`, `product`, `menu`, `availability`, `menu_product`, `orders`, `orders_menu`, `orders_product`.
- Le script `db_init.py` a ensuite été ajouté pour automatiser la création de la base.

---

## 📝 Convention de commits (Gitmoji)

Les messages de commit commencent par un gitmoji qui indique la nature du changement.

| Emoji | Code | Usage |
|:---:|---|---|
| 🎉 | `:tada:` | Début du projet / premier commit |
| ✨ | `:sparkles:` | Nouvelle fonctionnalité (route, page…) |
| 🐛 | `:bug:` | Correction de bug |
| 🚑️ | `:ambulance:` | Correctif urgent |
| ♻️ | `:recycle:` | Refactorisation (même comportement, code plus propre) |
| 🎨 | `:art:` | Structure ou formatage du code |
| 📝 | `:memo:` | Documentation (README, schémas) |
| 🗃️ | `:card_file_box:` | Base de données (schéma, modèles, migrations) |
| 🔒️ | `:lock:` | Sécurité (auth, hash, permissions) |
| ✅ | `:white_check_mark:` | Ajout ou mise à jour de tests |
| 🔧 | `:wrench:` | Configuration |
| ➕ | `:heavy_plus_sign:` | Ajout d'une dépendance |
| ⬆️ | `:arrow_up:` | Mise à jour d'une dépendance |
| 🔥 | `:fire:` | Suppression de code ou de fichiers |
| 🚚 | `:truck:` | Déplacement ou renommage de fichiers |
| 🙈 | `:see_no_evil:` | Modification du `.gitignore` |
| 💄 | `:lipstick:` | Style / interface (côté front) |
| 🚧 | `:construction:` | Travail en cours |
| 🔀 | `:twisted_rightwards_arrows:` | Fusion de branches |
