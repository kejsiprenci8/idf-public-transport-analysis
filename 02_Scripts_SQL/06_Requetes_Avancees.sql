USE sncf_idf;
-- Requête 1 : Nombre d'arrêts par ligne

CREATE OR REPLACE VIEW vue_arrets_par_ligne AS
SELECT
    t.Id_transilien,
    t.Ligne,
    COUNT(DISTINCT s.refarret) AS nombre_arrets
FROM transilien t
LEFT JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE t.Ligne <> 'TEST'
GROUP BY t.Id_transilien, t.Ligne;

SELECT *
FROM vue_arrets_par_ligne
ORDER BY nombre_arrets DESC;

-- Requête 2 :

WITH moyenne_reseau AS (
    SELECT AVG(nb_voyageur_jour) AS moyenne
    FROM transilien
    WHERE Ligne <> 'TEST'
)
SELECT
    Ligne,
    nb_voyageur_jour,
    ROUND(moyenne, 2) AS moyenne_reseau
FROM transilien
CROSS JOIN moyenne_reseau
WHERE nb_voyageur_jour > moyenne
  AND Ligne <> 'TEST'
ORDER BY nb_voyageur_jour DESC;


-- Requête 3 : Analyse des pôles de correspondance
-- Identification des arrêts desservis par plusieurs lignes

WITH correspondances AS (
    SELECT
        a.id_arret,
        a.point_arret,
        COUNT(DISTINCT t.Id_transilien) AS nombre_lignes,
        GROUP_CONCAT(
            DISTINCT t.Ligne
            ORDER BY t.Ligne
            SEPARATOR ', '
        ) AS lignes_desservies
    FROM arrets a
    INNER JOIN services s
        ON a.id_arret = s.refarret
    INNER JOIN transilien t
        ON s.reftransilien = t.Id_transilien
    WHERE t.Ligne <> 'TEST'
    GROUP BY a.id_arret, a.point_arret
)
SELECT
    point_arret,
    nombre_lignes,
    lignes_desservies,
    DENSE_RANK() OVER (
        ORDER BY nombre_lignes DESC
    ) AS rang_correspondance
FROM correspondances
WHERE nombre_lignes >= 2
ORDER BY nombre_lignes DESC, point_arret;
-- Requête 4 : Fréquentation et nombre d'arrêts
WITH stats_lignes AS (
    SELECT
        t.Ligne,
        t.nb_voyageur_jour,
        COUNT(DISTINCT s.refarret) AS nombre_arrets
    FROM transilien t
    LEFT JOIN services s
        ON t.Id_transilien = s.reftransilien
    WHERE t.Ligne <> 'TEST'
    GROUP BY
        t.Id_transilien,
        t.Ligne,
        t.nb_voyageur_jour
)
SELECT
    Ligne,
    nb_voyageur_jour,
    nombre_arrets
FROM stats_lignes
WHERE nb_voyageur_jour > (
    SELECT AVG(nb_voyageur_jour)
    FROM stats_lignes
)
AND nombre_arrets < (
    SELECT AVG(nombre_arrets)
    FROM stats_lignes
)
ORDER BY nb_voyageur_jour DESC;


-- Requête 5 : Contribution de chaque ligne
-- à la fréquentation de sa catégorie

WITH lignes_categories AS (
    SELECT DISTINCT
        t.Id_transilien,
        t.Ligne,
        s.categorie,
        t.nb_voyageur_jour
    FROM transilien t
    INNER JOIN services s
        ON t.Id_transilien = s.reftransilien
    WHERE t.Ligne <> 'TEST'
),
analyse AS (
    SELECT
        categorie,
        Ligne,
        nb_voyageur_jour,
        SUM(nb_voyageur_jour) OVER (
            PARTITION BY categorie
        ) AS total_categorie
    FROM lignes_categories
)
SELECT
    categorie,
    Ligne,
    nb_voyageur_jour,
    total_categorie,
    ROUND(
        100.0 * nb_voyageur_jour
        / NULLIF(total_categorie, 0),
        2
    ) AS contribution_pct
FROM analyse
ORDER BY categorie, contribution_pct DESC;

-- Requête 6 : Fréquentation rapportée au nombre de trains

WITH ratios AS (
    SELECT
        Ligne,
        nb_train,
        nb_voyageur_jour,
        nb_voyageur_jour / nb_train AS ratio_brut
    FROM transilien
    WHERE Ligne <> 'TEST'
      AND nb_train > 0
)
SELECT
    Ligne,
    nb_train,
    nb_voyageur_jour,
    ROUND(ratio_brut, 2) AS voyageurs_par_train
FROM ratios
WHERE ratio_brut > (
    SELECT AVG(ratio_brut)
    FROM ratios
)
ORDER BY ratio_brut DESC;


-- Requête 7 : Analyse comparative de la fréquentation
-- selon les catégories de transport

WITH lignes_categories AS (
    SELECT DISTINCT
        t.Id_transilien,
        s.categorie,
        t.nb_voyageur_jour
    FROM transilien t
    INNER JOIN services s
        ON t.Id_transilien = s.reftransilien
    WHERE t.Ligne <> 'TEST'
)
SELECT
    categorie,
    COUNT(*) AS nombre_lignes,
    MIN(nb_voyageur_jour) AS frequentation_min,
    MAX(nb_voyageur_jour) AS frequentation_max,
    ROUND(AVG(nb_voyageur_jour), 2)
        AS frequentation_moyenne,
    SUM(nb_voyageur_jour) AS frequentation_totale
FROM lignes_categories
GROUP BY categorie
ORDER BY frequentation_moyenne DESC;

-- Requête 8 : Classement des lignes les plus fréquentées
-- au sein de chaque catégorie de transport

WITH lignes_categories AS (
    SELECT DISTINCT
        t.Id_transilien,
        t.Ligne,
        s.categorie,
        t.nb_voyageur_jour
    FROM transilien t
    INNER JOIN services s
        ON t.Id_transilien = s.reftransilien
    WHERE t.Ligne <> 'TEST'
),
classement AS (
    SELECT
        categorie,
        Ligne,
        nb_voyageur_jour,
        DENSE_RANK() OVER (
            PARTITION BY categorie
            ORDER BY nb_voyageur_jour DESC
        ) AS rang_categorie
    FROM lignes_categories
)
SELECT
    categorie,
    Ligne,
    nb_voyageur_jour,
    rang_categorie
FROM classement
WHERE rang_categorie <= 3
ORDER BY categorie, rang_categorie, Ligne;