USE sncf_idf;
CREATE TABLE arrets (
    id_arret INT PRIMARY KEY,
    refgare BIGINT,
    point_arret VARCHAR(255),
    train VARCHAR(3),
    RER VARCHAR(3),
    tram VARCHAR(3),
    A VARCHAR(3),
    B VARCHAR(3),
    C VARCHAR(3),
    D VARCHAR(3),
    E VARCHAR(3),
    H VARCHAR(3),
    J VARCHAR(3),
    K VARCHAR(3),
    L VARCHAR(3),
    N VARCHAR(3),
    P VARCHAR(3),
    R VARCHAR(3),
    U VARCHAR(3),
    T4 VARCHAR(3),
    T11 VARCHAR(3)
);
DESCRIBE arrets;
CREATE TABLE transilien (
    Id_transilien INT PRIMARY KEY,
    Ligne VARCHAR(10),
    date_mise INT,
    longueur_voie INT,
    nb_train INT,
    nb_voyageur_jour INT
);
DESCRIBE transilien;

-- Table 3 : Services

USE sncf_idf;

CREATE TABLE services (
    reftransilien INT NOT NULL,
    refarret INT NOT NULL,
    categorie VARCHAR(30),

    PRIMARY KEY (reftransilien, refarret),

    CONSTRAINT fk_services_transilien
        FOREIGN KEY (reftransilien)
        REFERENCES transilien(Id_transilien),

    CONSTRAINT fk_services_arrets
        FOREIGN KEY (refarret)
        REFERENCES arrets(id_arret)
);

DESCRIBE services;
