import mysql.connector
import pandas as pd
import matplotlib.pyplot as plt
from getpass import getpass
from pathlib import Path

# Connexion à la base de données
connexion = mysql.connector.connect(
    host="localhost",
    user="root",
    password=getpass("Mot de passe MySQL : "),
    database="sncf_idf"
)

dossier = Path(__file__).resolve().parent

# Fonction d'extraction des données SQL
def extraire_donnees(requete):
    curseur = connexion.cursor()
    try:
        curseur.execute(requete)
        return pd.DataFrame(
            curseur.fetchall(),
            columns=curseur.column_names
        )
    finally:
        curseur.close()


# Fonction de création des graphiques
def creer_graphique(df, x, y, titre, xlabel,
                    ylabel, couleur, fichier):

    plt.figure(figsize=(12, 6))
    plt.bar(df[x], df[y].astype(float), color=couleur)
    plt.title(titre)
    plt.xlabel(xlabel)
    plt.ylabel(ylabel)
    plt.grid(axis="y", alpha=0.3)
    plt.tight_layout()
    plt.savefig(dossier / fichier, dpi=300)
    plt.close()

    print(f"Graphique enregistré : {fichier}")


try:
    # Analyse 1 : Fréquentation journalière
    df_frequentation = extraire_donnees("""
        SELECT Ligne, nb_voyageur_jour
        FROM transilien
        WHERE Ligne <> 'TEST'
        ORDER BY nb_voyageur_jour DESC;
    """)

    # Analyse 2 : Nombre d'arrêts par ligne
    df_arrets = extraire_donnees("""
        SELECT t.Ligne,
               COUNT(DISTINCT s.refarret) AS nombre_arrets
        FROM transilien t
        LEFT JOIN services s
            ON t.Id_transilien = s.reftransilien
        WHERE t.Ligne <> 'TEST'
        GROUP BY t.Id_transilien, t.Ligne
        ORDER BY nombre_arrets DESC;
    """)

    # Analyse 3 : Fréquentation par catégorie
    df_categories = extraire_donnees("""
        SELECT categorie,
               ROUND(AVG(nb_voyageur_jour), 2) AS moyenne
        FROM (
            SELECT DISTINCT t.Id_transilien,
                   s.categorie, t.nb_voyageur_jour
            FROM transilien t
            INNER JOIN services s
                ON t.Id_transilien = s.reftransilien
            WHERE t.Ligne <> 'TEST'
        ) AS lignes_categories
        GROUP BY categorie
        ORDER BY moyenne DESC;
    """)

finally:
    connexion.close()


# Graphique 1
creer_graphique(
    df_frequentation,
    "Ligne", "nb_voyageur_jour",
    "Fréquentation journalière des lignes Transilien",
    "Ligne", "Nombre de voyageurs par jour",
    "steelblue",
    "01_frequentation_lignes.png"
)

# Graphique 2
creer_graphique(
    df_arrets,
    "Ligne", "nombre_arrets",
    "Nombre d'arrêts desservis par ligne",
    "Ligne", "Nombre d'arrêts",
    "seagreen",
    "02_nombre_arrets.png"
)

# Graphique 3
creer_graphique(
    df_categories,
    "categorie", "moyenne",
    "Fréquentation moyenne par catégorie de transport",
    "Catégorie",
    "Nombre moyen de voyageurs par jour et par ligne",
    ["steelblue", "seagreen", "darkorange"],
    "03_frequentation_categories.png"
)

print("\nFréquentation moyenne par catégorie :")
print(df_categories.to_string(index=False))

print("\nAnalyse terminée avec succès !")
