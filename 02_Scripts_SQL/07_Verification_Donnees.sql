-- Controle des valeurs numeriques

SELECT
    MIN(longueur_voie) AS longueur_min,
    MAX(longueur_voie) AS longueur_max,
    MIN(nb_train) AS trains_min,
    MAX(nb_train) AS trains_max,
    MIN(nb_voyageur_jour) AS voyageurs_min,
    MAX(nb_voyageur_jour) AS voyageurs_max
FROM transilien
WHERE Ligne <> 'TEST';

-- Verification des valeurs manquantes

SELECT
    COUNT(*) AS total_lignes,
    SUM(Ligne IS NULL) AS lignes_manquantes,
    SUM(longueur_voie IS NULL) AS longueurs_manquantes,
    SUM(nb_train IS NULL) AS trains_manquants,
    SUM(nb_voyageur_jour IS NULL) AS voyageurs_manquants
FROM transilien
WHERE Ligne <> 'TEST' OR Ligne IS NULL;

-- Verification des doublons dans les lignes

SELECT
    Ligne,
    COUNT(*) AS nombre_occurrences
FROM transilien
WHERE Ligne <> 'TEST'
GROUP BY Ligne
HAVING COUNT(*) > 1;


-- Verification de l'integrite referentielle

SELECT
    COUNT(*) AS total_services,
    SUM(t.Id_transilien IS NULL) AS lignes_introuvables,
    SUM(a.id_arret IS NULL) AS arrets_introuvables
FROM services s
LEFT JOIN transilien t
    ON s.reftransilien = t.Id_transilien
LEFT JOIN arrets a
    ON s.refarret = a.id_arret;
    
    -- Verification de la coherence des categories

SELECT
    t.Ligne,
    COUNT(DISTINCT s.categorie) AS nombre_categories
FROM transilien t
INNER JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE t.Ligne <> 'TEST'
GROUP BY t.Id_transilien, t.Ligne
HAVING COUNT(DISTINCT s.categorie) > 1;

-- Verification des categories manquantes

SELECT
    t.Ligne,
    COUNT(s.refarret) AS nombre_services,
    COUNT(DISTINCT s.categorie) AS nombre_categories,
    SUM(s.categorie IS NULL) AS categories_manquantes
FROM transilien t
LEFT JOIN services s
    ON t.Id_transilien = s.reftransilien
WHERE t.Ligne <> 'TEST'
GROUP BY t.Id_transilien, t.Ligne
HAVING COUNT(DISTINCT s.categorie) <> 1
    OR SUM(s.categorie IS NULL) > 0;