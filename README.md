<p align="center">
  <img src="docs/images/banner.jpg" alt="" width="100%">
</p>

<h1 align="center">BottleNeck — Orchestration des flux de données</h1>
<p align="center">Fiabilisation et reporting des ventes d'un marchand de vin, avec Kestra</p>

<p align="center">
  <img src="https://img.shields.io/badge/Kestra-orchestration-6D28D9?logo=kestra&logoColor=white">
  <img src="https://img.shields.io/badge/DuckDB-transformations-FFF000?logo=duckdb&logoColor=black">
  <img src="https://img.shields.io/badge/Python-pandas-3776AB?logo=python&logoColor=white">
  <img src="https://img.shields.io/badge/AWS-S3-232F3E?logo=amazonaws&logoColor=white">
</p>

## Contexte

BottleNeck est un marchand de vins prestigieux. Les données produits sont dispersées entre deux systèmes : l'ERP (prix, stock) et le CMS du site web (ventes, fiches produit), reliés par un fichier de correspondance. La mission : automatiser le nettoyage, la jointure et l'analyse de ces trois sources pour produire un reporting fiable — chiffre d'affaires par produit, chiffre d'affaires total, et la liste des vins premium (prix aberrants au sens statistique).

## Données

<img src="docs/images/flux-extraction.jpg" alt="Vue d'ensemble du flux d'extraction de données" width="100%">

| Fichier | Contenu | Lignes |
| --- | --- | --- |
| `Fichier_erp.xlsx` | `product_id`, `price`, `stock_quantity`, `stock_status`, `onsale_web` | 825 |
| `Fichier_web.xlsx` | `sku`, `total_sales`, `post_title`, `post_type`, dates de publication… | 1513 |
| `fichier_liaison.xlsx` | `product_id` ↔ `id_web` | 825 |

Un vin est jugé **premium** quand le z-score de son prix dépasse 2 (prix significativement au-dessus de la moyenne du catalogue).

## Le flow Kestra

<img src="docs/images/workflow-kestra.jpg" alt="Vue du flow dans l'interface Kestra" width="100%">

Chaque étape est suivie d'un contrôle DuckDB ; en cas d'échec, une alerte est levée et le flow s'arrête proprement plutôt que de propager des données invalides.

<img src="docs/schema.svg" alt="Schéma détaillé : ingestion, nettoyage, jointure, calculs, export" width="100%">

1. **Récupération des fichiers** — en entrée du flow, ou téléchargés depuis AWS S3 si absents
2. **Ingestion** — conversion Excel → Parquet (DuckDB) + test de schéma
3. **Nettoyage** — suppression des doublons et lignes invalides, avec un fichier `*_rejected_rows` pour tracer les rejets, puis re-test
4. **Jointure** — ERP ⨝ liaison ⨝ web sur `product_id` / `id_web`, puis test
5. **Calculs** — chiffre d'affaires (`price × total_sales`) et z-score du prix, puis test
6. **Export** — rapport Excel + CSV premium/régulier, testés puis transférés sur S3

Déclenchement automatique le 15 de chaque mois, ou manuel avec des fichiers fournis en entrée.

## Suivi d'exécution

<img src="docs/images/flow-reussi.jpg" alt="Vue Gantt d'un flow réussi dans Kestra" width="100%">

En cas d'échec, Kestra isole la tâche fautive plutôt que de laisser le flow continuer sur des données douteuses :

<img src="docs/images/echec-flow.jpg" alt="Vue d'un flow en échec" width="100%">

## Résultats

<img src="docs/images/s3-source-resultat.jpg" alt="Fichiers source et résultat sur AWS S3" width="100%">

Chaque exécution dépose ses livrables sur S3 (`reports/<horodatage>/` et `reports/latest/`) :

<img src="docs/images/export-excel.jpg" alt="Export Excel : chiffre d'affaires par produit et total" width="100%">
<img src="docs/images/export-csv.jpg" alt="Export CSV : vins premium et vins réguliers" width="100%">

## Structure du repo

```text
.
├── docker-compose.yml            # Kestra + PostgreSQL (moteur d'orchestration)
├── flows_kestra/
│   └── main_flow.yaml            # le flow décrit ci-dessus
├── scripts_kestra/
│   ├── clean_erp.py               # nettoyage + détection doublons/lignes invalides
│   ├── clean_web.py
│   ├── clean_liaison.py
│   ├── z_score_and_revenue_calculation.py
│   ├── revenues_to_excel.py       # export du classeur de reporting
│   └── validate_*.sql             # contrôles DuckDB à chaque étape
├── python_data/
│   └── dockerfile                 # image d'exécution des scripts Python (pandas, duckdb, openpyxl)
├── data/                          # exemples de fichiers ERP / Web / liaison
└── docs/
    ├── schema.svg                  # diagramme détaillé du flux
    └── images/                     # visuels extraits de la présentation du projet
```

## Stack technique

| Brique | Rôle |
| --- | --- |
| Kestra | Orchestration du pipeline (déclencheur planifié + manuel) |
| DuckDB | Conversion Excel → Parquet, jointures, contrôles SQL |
| Python (pandas) | Nettoyage, calcul du z-score, export Excel |
| PostgreSQL | Base interne de Kestra |
| AWS S3 | Dépôt des fichiers source et des rapports générés |

## Lancer le projet en local

```bash
docker build -t python-data:latest ./python_data
docker compose up -d
```

Kestra est accessible sur http://localhost:8080. Importer `flows_kestra/main_flow.yaml` (Flows → Import), puis renseigner dans les KV du namespace `bottleneck.data` : `AWS_BUCKET`, `AWS_REGION`, et les identifiants AWS via la configuration Kestra plutôt qu'en dur dans le flow.

## Pour aller plus loin

- Notifications (mail, Slack, Teams…) sur succès ou échec du flow
- Remontée des fichiers sources en erreur, avec la raison du rejet
