 # Analyse du réseau Transilien en Île-de-France

Master 1 – Data Sciences for Social Sciences
Université Paris Nanterre
Bases de données avancées
Année universitaire 2026-2027

## 1. Présentation du projet

Ce projet porte sur l'analyse du réseau Transilien à partir de données ferroviaires.

L'objectif est d'étudier la fréquentation des lignes, les arrêts desservis, les correspondances et les différentes catégories de transport à l'aide de SQL et de Python.

## 2. Organisation du projet

- 02_Scripts_SQL : création, interrogation, vérification et optimisation de la base de données.
- 03_Python : script d'analyse et graphiques.
- requirements.txt : dépendances Python.

## 3. Prérequis

- MySQL Server 8.0 ou supérieur
- MySQL Workbench
- Python 3.12
- Gestionnaire de paquets uv

## 4. Exécution des scripts SQL

Sur une base initialement vide, exécuter les scripts dans MySQL Workbench dans l'ordre suivant :

1. 01_creation_base.sql
2. 02_creation_tables.sql
3. 03_Importation_Donnees_Final.sql
4. 04_requetes_simples.sql
5. 05_Analyse_Synthese_Transilien.sql
6. 06_Requetes_Avancees.sql
7. 07_Verification_Donnees.sql
8. 08_Optimisation_SQL.sql

Utiliser uniquement la version finale du script d'importation.

Le script d'optimisation doit être exécuté une seule fois afin d'éviter la création répétée des index.

## 5. Exécution de l'analyse Python

Depuis le dossier principal du projet :

```powershell
uv venv --python 3.12
uv pip install -r requirements.txt
uv run --no-project .\03_Python\analyse_transilien.py
```

Saisir le mot de passe MySQL lorsque celui-ci est demandé dans le terminal.

Le mot de passe n'est pas affiché pendant la saisie.

La base sncf_idf doit être créée et alimentée avant l'exécution du script Python.

Adapter les paramètres de connexion MySQL si nécessaire.

## 6. Visualisations produites

- 01_frequentation_lignes.png
- 02_nombre_arrets.png
- 03_frequentation_categories.png

Les graphiques sont enregistrés automatiquement dans le dossier 03_Python.

## 7. Données de test

Les enregistrements fictifs introduits pour illustrer les opérations INSERT et UPDATE sont exclus des analyses statistiques.

## 8. Outils utilisés

- MySQL Workbench
- Visual Studio Code
- Python
- Pandas
- Matplotlib
- MySQL Connector/Python


## Rapports techniques

- [Rapport en français](Transilien_Analyse_Portfolio_FR.pdf)
- [Technical report in English](Transilien_Data_Analysis_Portfolio.pdf)

## Visualisations des résultats

### Fréquentation journalière par ligne

![Fréquentation](03_Python/01_frequentation_lignes.png)

### Nombre d'arrêts par ligne

![Nombre d'arrêts](03_Python/02_nombre_arrets.png)

### Fréquentation moyenne par catégorie

![Catégories](03_Python/03_frequentation_categories.png)

## Disponibilité des données

Les données sources et les scripts d'importation ne sont pas inclus dans ce dépôt, leur licence de redistribution restant à vérifier.








