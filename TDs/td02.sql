CREATE TYPE tNuplet AS (
    PRODUCT_NAME VARCHAR(255),
    PRODUCT_PRICE INTEGER
);

CREATE OR REPLACE FUNCTION listProd() RETURNS SETOF tNuplet AS $$
    DECLARE
        cursListe CURSOR FOR SELECT product_name, list_price FROM demo_product_info;
        product tNuplet;
    BEGIN
        OPEN cursListe;
        FETCH cursListe INTO product;
        WHILE FOUND LOOP
            RETURN NEXT product;
            FETCH cursListe INTO product;
        END LOOP;
        CLOSE cursListe;
    END;

$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION top5() RETURNS SETOF tNuplet AS $$
    DECLARE
        cursListe CURSOR FOR SELECT product_name, list_price FROM demo_product_info ORDER BY list_price DESC;
        product tNuplet;
        i INTEGER;
    BEGIN
        OPEN cursListe;
        FETCH cursListe INTO product;
        i := 0;
        WHILE FOUND AND i < 5 LOOP
            RETURN NEXT product;
            i := i + 1;
            FETCH cursListe INTO product;
        END LOOP;
        CLOSE cursListe;
    END;

$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION moyenneQt() RETURNS DECIMAL AS $$
    DECLARE
        cursQte CURSOR FOR SELECT qty FROM ord WHERE qty IS NOT NULL;
        qte INTEGER;
        qteNext INTEGER;
        total INTEGER;
        diff INTEGER;
        counter INTEGER;
    BEGIN
        qte := 0;
        qteNext := 0;
        total := 0;
        diff := 0;
        counter := 0;
        OPEN cursQte;
        FETCH cursQte INTO qte;
        FETCH cursQte INTO qteNext;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Il faut deux valeurs minimum dans la table';
        END IF;

        WHILE FOUND LOOP
            total := total + abs(qteNext - qte);
            counter := counter + 1;

            qte := qteNext;
            FETCH cursQte INTO qteNext;

        END LOOP;

        CLOSE cursQte;
        RETURN total::DECIMAL / counter::DECIMAL;
    END;

$$ LANGUAGE plpgsql;

CREATE TYPE tEmpl AS (
    EMPLOYEE_UID    INTEGER,
    EMPLOYEE_NAME   VARCHAR(255)
);

CREATE OR REPLACE FUNCTION echantillon() RETURNS SETOF tEmpl AS $$
    DECLARE
        emplCurs CURSOR FOR SELECT ename FROM emp ORDER BY empno;
        empl VARCHAR(255);
        counter INTEGER;
        rang INTEGER;
        resultat tEmpl;
    BEGIN
        counter := 1;
        rang := 1;
        OPEN emplCurs;
        FETCH emplCurs INTO empl;

        WHILE FOUND LOOP
            resultat.employee_name = empl;
            resultat.employee_uid = rang;
            RETURN NEXT (rang, empl);
            MOVE FORWARD counter FROM emplCurs;
            counter := counter + 1;
            rang := rang + counter;
            FETCH emplCurs INTO empl;
        END LOOP;

        RETURN;
    END;

$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION echantillon_implicit() RETURNS SETOF tEmpl AS $$
    DECLARE
        empl VARCHAR(255);
        counter INTEGER;
        rang INTEGER;
        resultat tEmpl;
        actualRang INTEGER;
    BEGIN
        rang := 1;
        actualRang := 1;
        counter := 1;
        FOR empl IN SELECT ename FROM emp ORDER BY empno LOOP
            IF actualRang = rang THEN
                resultat.employee_name = empl;
                resultat.employee_uid = rang;
                counter = counter + 1;
                rang = rang + counter;
                RETURN NEXT resultat;
            END IF;
            actualRang := actualRang + 1;
        END LOOP;
    END;

$$ LANGUAGE plpgsql;

SELECT echantillon();