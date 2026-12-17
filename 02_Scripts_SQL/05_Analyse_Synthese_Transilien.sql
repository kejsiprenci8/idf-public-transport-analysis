USE sncf_idf;
-- Requête 1 : Nombre d'arrêts par ligne
SELECT
    t.Ligne AS ligne,
    COUNT(DISTINCT s.refarret) AS nombre_arrets
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
GROUP BY t.Id_transilien, t.Ligne
ORDER BY nombre_arrets DESC;

-- Requête 2 : Nombre de services par catégorie
SELECT
    categorie,
    COUNT(*) AS nombre_services
FROM services
GROUP BY categorie
ORDER BY nombre_services DESC;

-- Requête 3 : Nombre de lignes par catégorie
SELECT
    s.categorie,
    COUNT(DISTINCT s.reftransilien) AS nombre_lignes
FROM services s
GROUP BY s.categorie
ORDER BY nombre_lignes DESC;

-- Requête 4 : Nombre moyen d'arrêts par ligne
SELECT
    ROUND(AVG(nombre_arrets), 2) AS moyenne_arrets
FROM (
    SELECT
        t.Id_transilien,
        COUNT(DISTINCT s.refarret) AS nombre_arrets
    FROM transilien t
    LEFT JOIN services s
        ON t.Id_transilien = s.reftransilien
    GROUP BY t.Id_transilien
) AS statistiques;


-- Requête 5 : Nombre d'arrêts par catégorie
SELECT
    s.categorie,
    COUNT(DISTINCT s.refarret) AS nombre_arrets
FROM services s
GROUP BY s.categorie
ORDER BY nombre_arrets DESC;

-- Requête 6 : Nombre moyen de trains par catégorie
SELECT
    s.categorie,
    ROUND(AVG(t.nb_train), 2) AS moyenne_trains
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
GROUP BY s.categorie
ORDER BY moyenne_trains DESC;

-- Requête 7 : Voyageurs par arrêt et par ligne
SELECT
    t.Ligne,
    t.nb_voyageur_jour,
    COUNT(DISTINCT s.refarret) AS nombre_arrets,
    ROUND(
        t.nb_voyageur_jour /
        COUNT(DISTINCT s.refarret), 2
    ) AS voyageurs_par_arret
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
GROUP BY
    t.Id_transilien,
    t.Ligne,
    t.nb_voyageur_jour
ORDER BY voyageurs_par_arret DESC;

-- Requête 8 : Lignes au-dessus de la moyenne
SELECT
    t.Ligne,
    s.categorie,
    t.nb_voyageur_jour
FROM transilien t
INNER JOIN (
    SELECT DISTINCT
        reftransilien,
        categorie
    FROM services
) s ON t.Id_transilien = s.reftransilien
WHERE t.nb_voyageur_jour > (
    SELECT AVG(t2.nb_voyageur_jour)
    FROM transilien t2
    INNER JOIN (
        SELECT DISTINCT
            reftransilien,
            categorie
        FROM services
    ) s2 ON t2.Id_transilien = s2.reftransilien
    WHERE s2.categorie = s.categorie
)
ORDER BY t.nb_voyageur_jour DESC;

-- Requête 9 : Voyageurs par train
SELECT
    Ligne,
    nb_train,
    nb_voyageur_jour,
    ROUND(
        nb_voyageur_jour / NULLIF(nb_train, 0),
        2
    ) AS voyageurs_par_train
FROM transilien
ORDER BY voyageurs_par_train DESC;

-- Requête 10 : Analyse des caractéristiques
SELECT
    t.Ligne,
    t.longueur_voie,
    COUNT(DISTINCT s.refarret) AS nombre_arrets,
    t.nb_voyageur_jour
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
GROUP BY
    t.Id_transilien,
    t.Ligne,
    t.longueur_voie,
    t.nb_voyageur_jour
ORDER BY t.nb_voyageur_jour DESC;