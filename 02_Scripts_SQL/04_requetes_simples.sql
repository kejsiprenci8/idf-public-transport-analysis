
USE sncf_idf;

-- Contrôle technique 1 : Vérification des relations
SELECT COUNT(*) AS references_invalides
FROM services s
LEFT JOIN arrets a
    ON s.refarret = a.id_arret
LEFT JOIN transilien t
    ON s.reftransilien = t.Id_transilien
WHERE a.id_arret IS NULL
   OR t.Id_transilien IS NULL;

-- Contrôle technique 2 : Vérification des contraintes
SHOW CREATE TABLE services;

-- Requête 1 : Afficher les arrêts et les lignes desservies
SELECT
    a.point_arret AS nom_arret,
    t.Ligne AS ligne,
    s.categorie AS categorie
FROM services s
INNER JOIN arrets a
    ON s.refarret = a.id_arret
INNER JOIN transilien t
    ON s.reftransilien = t.Id_transilien
WHERE t.Ligne <> 'TEST'
ORDER BY a.point_arret
LIMIT 20;

-- Requête 2 : Identifier les arrêts du RER A
SELECT DISTINCT
    a.point_arret AS nom_arret
FROM arrets a
INNER JOIN services s
    ON a.id_arret = s.refarret
INNER JOIN transilien t
    ON s.reftransilien = t.Id_transilien
WHERE t.Ligne = 'A'
    AND s.categorie = 'RER'
ORDER BY nom_arret;

-- Requête 3 : Nombre d'arrêts par ligne
SELECT
    t.Ligne AS ligne,
    COUNT(DISTINCT s.refarret) AS nombre_arrets
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE t.Ligne <> 'TEST'
GROUP BY t.Id_transilien, t.Ligne
ORDER BY nombre_arrets DESC;

-- Requête 4 : Lignes au-dessus du nombre moyen d'arrêts
SELECT
    t.Ligne AS ligne,
    COUNT(DISTINCT s.refarret) AS nombre_arrets
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE t.Ligne <> 'TEST'
GROUP BY t.Id_transilien, t.Ligne
HAVING COUNT(DISTINCT s.refarret) > (
    SELECT AVG(nb_arrets)
    FROM (
        SELECT
            t2.Id_transilien,
            COUNT(DISTINCT s2.refarret) AS nb_arrets
        FROM transilien t2
        LEFT JOIN services s2
            ON t2.Id_transilien = s2.reftransilien
        WHERE t2.Ligne <> 'TEST'
        GROUP BY t2.Id_transilien
    ) AS statistiques
)
ORDER BY nombre_arrets DESC;

-- Requête 5 : Afficher les caractéristiques des lignes
SELECT Ligne, date_mise, longueur_voie
FROM transilien
WHERE Ligne <> 'TEST'
ORDER BY Ligne;

-- Requête 6 : Lignes dépassant 200 000 voyageurs par jour
SELECT Ligne, nb_voyageur_jour
FROM transilien
WHERE nb_voyageur_jour > 200000
    AND Ligne <> 'TEST'
ORDER BY nb_voyageur_jour DESC;

-- Requête 7 : Arrêts dont le nom contient Paris
SELECT id_arret, point_arret
FROM arrets
WHERE point_arret LIKE '%Paris%'
ORDER BY point_arret;

-- Requête 8 : Lignes mises en service avant 2000
SELECT Ligne, date_mise
FROM transilien
WHERE date_mise < 2000
    AND Ligne <> 'TEST'
ORDER BY date_mise;

-- Requête 9 : Lignes de longueur comprise entre 50 et 150
SELECT Ligne, longueur_voie
FROM transilien
WHERE longueur_voie BETWEEN 50 AND 150
    AND Ligne <> 'TEST'
ORDER BY longueur_voie;

-- Requête 10 : Arrêts desservis par le tramway
SELECT DISTINCT a.id_arret, a.point_arret
FROM arrets a
INNER JOIN services s
    ON a.id_arret = s.refarret
WHERE s.categorie = 'tram'
ORDER BY a.point_arret;

-- Requête 11 : Identifier les lignes de type RER
SELECT DISTINCT t.Ligne, t.nb_voyageur_jour
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE s.categorie = 'RER'
    AND t.Ligne <> 'TEST'
ORDER BY t.Ligne;

-- Requête 12 : Identifier la ligne la plus longue
SELECT Ligne, longueur_voie
FROM transilien
WHERE Ligne <> 'TEST'
    AND longueur_voie = (
        SELECT MAX(longueur_voie)
        FROM transilien
        WHERE Ligne <> 'TEST'
    );

-- Requête 13 : Ligne ayant le plus grand nombre de trains
SELECT Ligne, nb_train
FROM transilien
WHERE Ligne <> 'TEST'
    AND nb_train = (
        SELECT MAX(nb_train)
        FROM transilien
        WHERE Ligne <> 'TEST'
    );

-- Requête 14 : Identifier les arrêts de la ligne B
SELECT id_arret, point_arret
FROM arrets
WHERE id_arret IN (
    SELECT s.refarret
    FROM services s
    INNER JOIN transilien t
        ON s.reftransilien = t.Id_transilien
    WHERE t.Ligne = 'B'
)
ORDER BY point_arret;


-- =====================================================
-- OPERATIONS D'INSERTION ET DE MISE A JOUR
-- A exécuter sur une base initiale sans données de test.
-- La transaction permet de préserver les données initiales.
-- =====================================================

START TRANSACTION;

-- Insertion 1 : Ajouter une ligne fictive
INSERT INTO transilien
(Id_transilien, Ligne, date_mise,
 longueur_voie, nb_train, nb_voyageur_jour)
VALUES
(16, 'TEST', 2026, 10, 5, 1000);

-- Insertion 2 : Ajouter un arrêt fictif
INSERT INTO arrets
(id_arret, refgare, point_arret)
VALUES
(514, 99999999, 'ARRET TEST');

-- Mise à jour 1 : Modifier le nom de l'arrêt fictif
UPDATE arrets
SET point_arret = 'ARRET TEST MODIFIE'
WHERE id_arret = 514
    AND refgare = 99999999;

-- Mise à jour 2 : Modifier le nombre de trains
UPDATE transilien
SET nb_train = 6
WHERE Id_transilien = 16
    AND Ligne = 'TEST';

-- Contrôle technique 3 : Vérifier la ligne fictive
SELECT *
FROM transilien
WHERE Id_transilien = 16
    AND Ligne = 'TEST';

-- Contrôle technique 4 : Vérifier l'arrêt fictif
SELECT *
FROM arrets
WHERE id_arret = 514
    AND refgare = 99999999;

-- Annulation des modifications de test
ROLLBACK;
