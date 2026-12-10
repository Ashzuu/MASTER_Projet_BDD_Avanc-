CREATE TYPE tNuplet AS (
    PRODUCT_NAME VARCHAR(255),
    PRODUCT_PRICE INTEGER
);

CREATE OR REPLACE FUNCTION schema() RETURNS SETOF VARCHAR AS $$
    DECLARE
        nomTable VARCHAR := 'emp';
        nomCol VARCHAR;
    BEGIN
        FOR nomCol IN
            SELECT column_name
            FROM information_schema.columns
            WHERE table_name = LOWER(nomTable)
              AND table_schema = current_schema()
            ORDER BY ordinal_position
        LOOP
            RETURN NEXT nomCol;
        END LOOP;
        RETURN;
    END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION schema(nomTable VARCHAR) RETURNS SETOF VARCHAR AS $$
    DECLARE
        nomCol VARCHAR;
    BEGIN
        FOR nomCol IN
            SELECT column_name
            FROM information_schema.columns
            WHERE table_name = LOWER(nomTable)
              AND table_schema = current_schema()
            ORDER BY ordinal_position
        LOOP
            RETURN NEXT nomCol;
        END LOOP;
        RETURN;
    END;
$$ LANGUAGE plpgsql;
















CREATE OR REPLACE FUNCTION catPlus() RETURNS SETOF tNuplet AS $$
    DECLARE
        cursTables CURSOR FOR
            SELECT table_name
            FROM information_schema.tables
            WHERE table_schema = current_schema()
              AND table_type = 'BASE TABLE';
        nomTable VARCHAR(255);
        nbNuplets INTEGER;
        res tNuplet;
    BEGIN
        OPEN cursTables;
        FETCH cursTables INTO nomTable;
        WHILE FOUND LOOP
            EXECUTE format('SELECT COUNT(*) FROM %I', nomTable) INTO nbNuplets;
            res := (nomTable, nbNuplets);
            RETURN NEXT res;
            FETCH cursTables INTO nomTable;
        END LOOP;
        CLOSE cursTables;
        RETURN;
    END;
$$ LANGUAGE plpgsql;

CREATE TYPE tDeuxAtt AS (
    att1 VARCHAR,
    att2 VARCHAR
);

CREATE OR REPLACE FUNCTION deuxAtt(nomTable VARCHAR) RETURNS SETOF tDeuxAtt AS $$
    DECLARE
        tabAtt VARCHAR[2];
        nomCol VARCHAR;
        i INTEGER := 1;
        req VARCHAR;
        curs REFCURSOR;
        res tDeuxAtt;
    BEGIN
        -- Récupération des noms des deux premiers attributs via un curseur paramétré implicite
        FOR nomCol IN
            SELECT column_name
            FROM information_schema.columns
            WHERE table_name = LOWER(nomTable)
              AND table_schema = current_schema()
            ORDER BY ordinal_position
            LIMIT 2
        LOOP
            tabAtt[i] := nomCol;
            i := i + 1;
        END LOOP;

        IF tabAtt[1] IS NULL OR tabAtt[2] IS NULL THEN
            RAISE EXCEPTION 'La table % n''existe pas ou possède moins de deux attributs.', nomTable;
        END IF;

        -- Construction de la requête dynamique
        req := 'SELECT ' || quote_ident(tabAtt[1]) || '::VARCHAR, '
                         || quote_ident(tabAtt[2]) || '::VARCHAR FROM '
                         || quote_ident(LOWER(nomTable));

        -- Exécution et parcours via un curseur dynamique
        OPEN curs FOR EXECUTE req;
        FETCH curs INTO res;
        WHILE FOUND LOOP
            RETURN NEXT res;
            FETCH curs INTO res;
        END LOOP;
        CLOSE curs;

        RETURN;
    END;
$$ LANGUAGE plpgsql;

-- Exemples d'appels :
-- SELECT * FROM schema();
-- SELECT * FROM schema('EMP');
-- SELECT * FROM catPlus();
-- SELECT * FROM deuxAtt('EMP');
