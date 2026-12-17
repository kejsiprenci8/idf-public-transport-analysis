USE sncf_idf;
-- Analyse des index existants
SHOW INDEX FROM transilien;
SHOW INDEX FROM arrets;
SHOW INDEX FROM services;

-- Optimisation 1 : Analyse avant indexation
-- Nombre d'arrets desservis par ligne de tramway
EXPLAIN
SELECT
    t.Ligne,
    COUNT(DISTINCT s.refarret) AS nombre_arrets
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE s.categorie = 'tram'
GROUP BY t.Id_transilien, t.Ligne
ORDER BY nombre_arrets DESC;

-- Creation d'un index pour optimiser
-- le filtrage par categorie
CREATE INDEX idx_services_categorie
ON services (categorie);

-- Optimisation 1 : Analyse apres indexation

EXPLAIN
SELECT
    t.Ligne,
    COUNT(DISTINCT s.refarret) AS nombre_arrets
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE s.categorie = 'tram'
GROUP BY t.Id_transilien, t.Ligne
ORDER BY nombre_arrets DESC;

-- Optimisation 2 : Analyse avant indexation
-- Analyse des lignes desservant les arrets
-- dont le nom commence par PARIS

EXPLAIN
SELECT
    a.point_arret,
    COUNT(DISTINCT s.reftransilien) AS nombre_lignes
FROM arrets a
INNER JOIN services s
    ON a.id_arret = s.refarret
WHERE a.point_arret LIKE 'PARIS%'
GROUP BY a.id_arret, a.point_arret
ORDER BY nombre_lignes DESC;

-- Creation d'un index sur le nom des arrets
-- pour optimiser la recherche par prefixe

CREATE INDEX idx_arrets_point_arret
ON arrets (point_arret);

-- Optimisation 2 : Analyse apres indexation
EXPLAIN
SELECT
    a.point_arret,
    COUNT(DISTINCT s.reftransilien) AS nombre_lignes
FROM arrets a
INNER JOIN services s
    ON a.id_arret = s.refarret
WHERE a.point_arret LIKE 'PARIS%'
GROUP BY a.id_arret, a.point_arret
ORDER BY nombre_lignes DESC;


-- Optimisation 3 : Simplification de l'agrégation
-- La clé primaire composée garantit l'unicité
-- des couples (reftransilien, refarret).

EXPLAIN
SELECT
    a.point_arret,
    COUNT(*) AS nombre_lignes
FROM arrets a
INNER JOIN services s
    ON a.id_arret = s.refarret
WHERE a.point_arret LIKE 'PARIS%'
GROUP BY a.id_arret, a.point_arret
ORDER BY nombre_lignes DESC;