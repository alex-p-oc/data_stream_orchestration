# Présentation

Ce projet POC a pour objectif de mettre en place une architecture de données utilisées dans la mise en place d'un système d'avantages pour les employées pratiquant une activité sportive. Le projet est constitué de plusieurs modules, pour la plupart, installés locallement sur docker. Kestra est utilisé pour orchestrer la majorité des flusx de données du projet. 

## Description général du flux:

- Ingestion des données source
- Validation des données
- Transformation et enrichissement des données
- Génération aléatoire d'activitées sportives
- Streaming d'activités vers redpanda
- Consommation des topics activités, génération personalisées des activités sportives sur un canal Slack
- Consommation des topics activités pour alimenter un Lakehouse S3/AWS Glue/Apache Iceberg 
- Transfert automatique des tables de configurations depuis PostgreSQL vers le Lakehouse
- Orchestration automatique des dfférents flux de données
- Reporting PowerBI


# Architecture

![Architecture](docs/architecture.svg)

# Description des fichiers/dossiers

```
project/
├── power_bi/
│   └── bi_report.pbix     
│   
├── consumer_feed_iceberg/                      
│   ├── consumer_feed_iceberg.py                # Kafka/Redpanda consumer script
│   └── Dockerfile                              
├
├── consumer_notify_slack                       
│   ├── consumer_send_slack_notifications.py    # Kafka/Redpanda consumer script
│   ├── message_builder.py                      # Slack notifications message builder
│   ├── requirements.txt                        
│   └── Dockerfile
│                           
├── docs                       
│   ├── architecture.drawio
│   ├── architecture.svg
│   ├── db_diagram.drawio   
│   ├── db_diagram.svg 
│   ├── docker.drawio                      
│   └── docker.svg
│           
├── kestra_flows                                 
│   ├── activities_producer.yml                 # Redpanda activities producer
│   ├── auto_generate_activities.yml            # Activities generation
│   ├── auto_sport_data_ingest.yml              # RH/Sport Excel files ingestion
│   ├── auto_update_iceberg.yml                 # Configuration table updater (PostgreSQL->Iceberg)
│   ├── auto_update_work_distance.yml           # Work distance updater
│   └── change_configuration.yml                # Script used to change configuration parameters
│ 
├── kestra_scripts                               
│   ├── comment_builder.py                      # Script used to build random activity comment
│   ├── generate_activities.py                  # Script used to generate random activities 
│   ├── import_business_units.sql               # Imports business units into database
│   ├── import_contract_types.sql               # Imports contract types into database
│   ├── import_employees.sql                    # Imports employees into database
│   ├── import_means_of_transport.sql           # Imports means of transport into database
│   ├── import_sports.sql                       # Imports sports into database
│   ├── normalize_hr.sql                        # Normalization of HR Excel file values
│   ├── normalize_sport.sql                     # Normalization of Sport Excel file values
│   ├── postgres_connection.sql                 # Connexion to postgreSQL database
│   ├── select_employees_without_distance.sql   # Select employees where work_distance needs to be calculated
│   ├── update_employee_sport.sql               # Update sport employee in employee table
│   ├── update_work_distance.sql                # Update work distance in employee table
│   ├── validate_fields_hr.sql                  # Validate fields presence in HR Excel file
│   ├── validate_fields_sport.sql               # Validate fields presence in Sport Excel file
│   ├── validate_schema_hr.sql                  # Validate unicity and field values in HR file
│   └── validate_schema_sport.sql               # Validate unicity and field values in Sport file
│ 
├── postgres                                    # PostgreSQL configuration folder
│   └── init 
│       ├── 01_users.sql                        # Users creation
│       ├── 02_schema.sql                       # Database creation script
│       └── 03_permissions.sql                  # Permissions creation
│
├── sport-data-python                           # Python slim image with pre_installed data libraries
│   └── Dockerfile                              
│
├── docker-compose.yml                          
├── init_kestra.ps1                             # Script to update from .env to Kestra key values
├── README.md
└── .env

```

# Instructions

## Prérequis

- clé API Google Map: https://console.cloud.google.com/google/maps-apis/
- Bucket S3 sur la console AWS
- Utilisateur S3 ayant les droits de lecture/écriture/list sur le bucket:
    - s3:GetObject
    - s3:PutObject
    - s3:DeleteObject
    - s3:ListBucket
    - s3:ListAllMyBuckets

- Ainsi que les autorisations suivantees pour les opérations AWS Glue:
    - glue:GetDatabase
    - glue:GetDatabases
    - glue:CreateDatabase
    - glue:UpdateDatabase
    - glue:DeleteDatabase
    - glue:GetTable
    - glue:GetTables
    - glue:CreateTable
    - glue:UpdateTable
    - glue:DeleteTable
    - glue:GetPartition
    - glue:GetPartitions
    - glue:CreatePartition
    - glue:UpdatePartition
    - glue:DeletePartition
    - glue:BatchCreatePartition
    - glue:BatchDeletePartition
    - glue:BatchGetPartition
    - glue:GetCatalogImportStatus


## Variables d'environnements

Editer le fichier .env à la racine du projet

```
AWS_ACCESS_KEY_ID=your_aws_access_key
AWS_SECRET_ACCESS_KEY=your_aws_access_pwd
AWS_DEFAULT_REGION=your_aws_access_region
S3_BUCKET=your_aws_access_region
DOCKER_NETWORK=docker_test_data_network
DREMIO_PWD=your_dremio_username
DREMIO_USER=your_dremio_password
GOOGLEMAP_API_KEY=your_googlemap_api
REDPANDA_BOOTSTRAP_SERVERS=redpanda:9092
DATA_DB_HOST=postgres_data
DATA_DB_USER=your_postgresql_database_username
DATA_DB_PASSWORD=your_postgresql_database_password
DATA_DB_PORT=5432
DATA_DB_NAME=sport_data_db
KESTRA_DB_USER=kestra_internal_db_username
KESTRA_DB_PASSWORD=kestra_internal_db_password
SLACK_WEBHOOK="https://hooks.slack.com/xxxxxxxxxxxxxxx"
S3_IN_PREFIX=in
S3_SUCCESS_PREFIX=success
S3_ERROR_PREFIX=error
ACTIVITIES_TOPIC_NAME=activities
```


### Créer l'image sport-data-python (une seule fois)

```
docker build -t sport-data-python:latest ./sport-data-python
```

### Construire et lancer le projet docker

```
docker compose up --build
```

## Projet Docker

![Docker](docs/docker.svg)

## Outils web

- Redpanda console : http://localhost:8081/
- Kestra : http://localhost:8082/
- Dremio : http://localhost:9047/

## Bases de données
- DB interne kestra: 
    - host : postgres_kestra
    - port : 5441
    - db name : kestra_db

- DB data: 
    - host : postgres_data
    - port : 5440
    - db name : sport_data_db

### sport_data_db diagram

![DB diagram](docs/db_diagram.svg)

## Configuration Kestra

Exécutez le script suivant pour créer/mettre à jour les key/values

```
./init_kestra.ps1
```

Depuis l'écran Kestra (http://localhost:8082) -> Flows -> bouton Import:
Importer les fichiers du répertoire .\kestra_flows


## Configuration Redpanda

Normalement rien n'est à configurer. Le topic actvities devrait se créer de lui même à la réception des premières activitées.
Pour visualiser le fonctionnement, ile est possible d'utiliser la console redpanda accessible sur http://localhost:8081


## Configuration dremio

Dremio est accessible à l'addresse http://localhost:9047. 

A la première connexion, il est nécessaire se créer un compte. Les credentials utilisés sont à mettre à jour dans le fichier .env
et mettre à jour les key/values Kestra. 

Il est nécessaire de configurer une connexion au lakehouse AWS Glue Iceberg.

Il faut également configurer une source de données vers la base de données PostgreSQL sport_data_db


# Modules

## Pipeline d'ingestion des données

### Flow Kestra : auto_sport_data_ingest.yml
### Trigger: Toutes les minutes

Si les deux fichiers RH et Sports sont disponibles dans le répertoire S3 /in,
- Téléchargement des fichiers excel
- Validation des champs du fichier via scripts:
    - validate_fields_hr.sql
    - validate_fields_sport.sql
- Normalisation/Nettoyage via scripts:
    - normalize_hr.sql
    - normalize_sport.sql  
- Validation du schéma, des valeurs attendues, unicité des clées via script:
    - validate_schema_hr.sql
    - validate_schema_sport.sql
- Importation des données vers base de données PostgreSQL via scripts:
    - import_business_units.sql
    - import_contract_types.sql
    - import_means_of_transport.sql
    - import_sports.sql
    - import_employees.sql
- Transfert des fichiers S3 de ./in vers ./success
- Notification Slack de succès d'import

### En cas d'erreur:
- Transfert des fichiers S3 de ./in vers ./error
- Notification Slack d'erreur d'import


## Mise à jour des distance domicile-travail

### Flow Kestra : auto_update_work_distance.yml
### Trigger: Toutes les minutes

- Récupération des employés avec distance domicile/travail non calculée via script:
    - select_employees_without_distance.sql
- Pour chaque employé sans distance:
    - calcul de distance via API Google Map
    - Mise à jour de la distance calculée dans la table employees

### En cas d'erreur:
- Notification Slack d'erreur de calcul de distance


## Génération des activités

### Flow Kestra : auto_generate_activities.yml
### Trigger: Toutes les minutes
### Variable de la task run_script, QTT_PER_MIN: permet de modifier le nombre d'activitées générées par exécution.

Exécution du script python:
    - generate_activities.py
    
Génération de QTT_PER_MIN activitées enregistrées dans la table activities. 
Chaque activité a la structure suivante: 
- employee_id sélectionné au hasard des employés existants
- nom de sport
- timestamp de démarrage
- durée (secondes)
- distance (metres)
- commentaire aléatoire généré à partir du module: comment_builder.py

### En cas d'erreur:
- Notification Slack d'erreur de génération d'activité


## Publication des activités vers redpanda

### Flow Kestra : activities_producer.yml
### Trigger: Debezium CDC temps réel

Sur insertion dans la table activitées:
    - Publication sur canal redpanda de l'activité (augmentée de certaines valeurs, nom/prénom employé, nom du sport, ...)

### En cas d'erreur:
- Notification Slack d'erreur de publication


## Consommation des topics activities - Génération de notifications Slack

### Conteneur Docker: consumer_feed_iceberg
Basé sur sport-data-python (python:3.11-slim + librairies data)

Récupére les événements d'activités sportives depuis Redpanda et publie
des notifications formatées sur un canal Slack

- Lecture des activités depuis Redpanda
- Création de notifications lisibles par l'utilisateur
    -Utilisation de message_builder.py pour composer des messages personalisés aléatoires
- Envoie les notifications vers Slack à l'aide d'un webhook


## Consommation des topics activities - Streaming des activités vers lakehouse

### Conteneur Docker: consumer_feed_iceberg
Basé sur sport-data-python (python:3.11-slim + librairies data)

Récupère les activités sportives à partir d'un sujet Redpanda et les stocke
dans des tables Iceberg hébergées sur AWS S3 et cataloguées avec AWS Glue.

- Lecture des activités depuis Redpanda
- Enregistre les activités dans des tables Iceberg
- Création automatique du schéma Iceberg s'il n'existe pas déjà


## Mise à jour des tables de configuration vers lakehouse

### Flow Kestra: auto_update_iceberg.yml  
### Trigger: Toutes les minutes

Regarde si des mises à jours sont nécessaire en exploitant la table postgresql change_history
-> Pour chaque table ayant besoin d'être mise jour
    (Plugin Kestra dremio)
    -> Suppression des données de la table Iceberg
    -> Insertion des données de la table PostgreSQL dans la table Iceberg
    -> Notification Slack de la mise à jour

### En cas d'erreur:
- Notification Slack d'erreur de mise à jour Iceberg


## Modification de configuration

### Flow Kestra: change_configuration.yml  
### Trigger: Manuel

Les paramètres par défaut sont porposés en input. Modifiez avec les paramètres voulus.
-> Si un paramètre a changé
    -> Insére une nouvelle entrée de configuration horodatée dans la table de configuration 
    -> Un trigger PostgreSQL fera en sorte que la table sera réexporté vers le lakehouse
    -> Si l'adresse de l'entreprise a changé
        -> Réinitialise work_distance à NULL pour tous les employés
        -> Réenclenche indirectement le calcul des distances par le module: Mise à jour des distance domicile-travail


## Reporting PowerBI

Le rapport PowerBI se connecte aux données Iceberg en exploitant un driver dremio. 
Ainsi les tables iceberg sont exploitables comme source de données au rapport.
Des vues de données sont créée côté dremio autant que possible, car plus performant que dans PowerBI.