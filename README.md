# Note 1 — Conception logicielle : Atelier Phénix

Dossier à remettre (6 fichiers) :

| Fichier | Contenu |
|---|---|
| `use_cases.puml` | Diagramme de cas d'utilisation (PlantUML) |
| `activity.puml` | Diagramme d'activité « Réparer l'appareil » (PlantUML) |
| `repair_shop.mcd` | MCD Merise (syntaxe Mocodo) |
| `mld.png` | Schéma relationnel : PK soulignées, FK préfixées par `#` |
| `schema.sql` | MPD SQLite |
| `README.md` | Ce mode d'emploi |

Conventions : identifiants anglais ; entités en `UPPERCASE` ; attributs UML en `lowerCamelCase` ; tables et colonnes en `snake_case`. Les libellés affichés peuvent être en français.

## Accès au projet via le GitHub suivant :
https://github.com/telio-desmet/note1_conception.git

## Comment vérifier le dossier

1. **Diagrammes UML** — coller le contenu des `.puml` dans <https://plantuml.com> ou utiliser un PlantUML local :
   ```bash
   plantuml use_cases.puml activity.puml
   ```
   Les deux sources compilent sans erreur.

2. **MCD** — avec Mocodo (<https://mocodo.net> ou `pip install mocodo`) :
   ```bash
   python -m mocodo --input repair_shop.mcd --transform mld sql
   ```
   Le MLD généré correspond exactement aux tables de `mld.png` et de `schema.sql`.

3. **MPD SQLite** — le script doit se charger sans erreur :
   ```bash
   sqlite3 test.db < schema.sql
   sqlite3 test.db "PRAGMA foreign_key_check;"
   ```
   Variante Python si `sqlite3` n'est pas installé en ligne de commande :
   ```bash
   python -c "import sqlite3; c=sqlite3.connect(':memory:'); c.executescript(open('schema.sql', encoding='utf-8').read()); print('OK')"
   ```

4. **MLD** — ouvrir `mld.png` et vérifier : clés primaires soulignées, clés étrangères précédées de `#`, table d'association `USES`.

## Justifications demandées

### Cas d'utilisation

- `<<include>>` : `DiagnoseDevice -> IssueQuote` (règle 5 : le diagnostic produit un devis) ; `IssueQuote -> NotifyQuote` et `RepairDevice -> NotifyDevice` (règle 10 : SMS quand le devis / l'appareil est prêt). Le cas inclus est **toujours** exécuté.
- `<<extend>>` : `OrderPart -> RepairDevice` si le stock est insuffisant (règle 8) ; `ReturnDevice -> AnswerQuote` si le devis est refusé et `ReturnDevice -> RepairDevice` si la réparation est impossible (règle 6). Le cas extension n'est exécuté que sous condition.
- Généralisation : `NotifyQuote` et `NotifyDevice` spécialisent `NotifySms` (règle 10 : deux variantes de la même notification SMS).
- Acteurs primaires : Client, Réceptionniste, Chef d'atelier, Technicien. Acteurs secondaires : Passerelle SMS, Fournisseur. La frontière du système est le rectangle `Atelier Phénix`.

### Cardinalités du MCD

| Association | Cardinalités | Règle |
|---|---|---|
| `OWNS` | Client `1,N` — Appareil `1,1` | R1 |
| `CONCERNS` | Appareil `1,N` — Ticket `1,1` | R2 |
| `HANDLES` | Ticket `0,1` — Technicien `0,N` | R3 |
| `USES` | Ticket `0,N` — Pièce `0,N`, attribut `quantity` | R7 |
| `SUPPLIES` | Fournisseur `1,N` — Pièce `1,1` | R9 |

### Contraintes du MPD (commentaires dans `schema.sql`)

`NOT NULL`, `UNIQUE` et `CHECK` sont tirés des règles 1, 4, 5, 6, 7, 8 et 9 (notamment : stock ≥ 0, forfait à 19 €, statuts autorisés, réparation uniquement après acceptation du devis).

### Activité

Décisions : devis accepté (R5), stock suffisant (R8), réparation possible (R6). Boucle sur les pièces (R7). Partitions : Technicien (R3), Stock de l'atelier (R8), Fournisseur (R9).
