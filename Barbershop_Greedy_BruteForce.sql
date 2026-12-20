SET SERVEROUTPUT ON;

-- Hapus tabel contoh bila sudah ada
BEGIN EXECUTE IMMEDIATE 'DROP TABLE BOOKING_SCHEDULE PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE BOOKINGS CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE EMPLOYEES CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE SERVICES CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE CUSTOMERS CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE CUSTOMERS (
    customer_id NUMBER PRIMARY KEY,
    customer_name VARCHAR2(50),
    phone VARCHAR2(15)
);

CREATE TABLE SERVICES (
    service_id NUMBER PRIMARY KEY,
    service_name VARCHAR2(50),
    price NUMBER
);

CREATE TABLE EMPLOYEES (
    employee_id NUMBER PRIMARY KEY,
    employee_name VARCHAR2(50),
    position VARCHAR2(30)
);

CREATE TABLE BOOKINGS (
    booking_id NUMBER PRIMARY KEY,
    customer_id NUMBER,
    service_id NUMBER,
    employee_id NUMBER,
    booking_date DATE,
    total_price NUMBER,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id)
        REFERENCES CUSTOMERS(customer_id),
    CONSTRAINT fk_service FOREIGN KEY (service_id)
        REFERENCES SERVICES(service_id),
    CONSTRAINT fk_employee FOREIGN KEY (employee_id)
        REFERENCES EMPLOYEES(employee_id)
);


INSERT INTO CUSTOMERS VALUES (1, 'Andi', '081234567890');
INSERT INTO CUSTOMERS VALUES (2, 'Budi', '082345678901');

INSERT INTO SERVICES VALUES (1, 'Haircut', 35000);
INSERT INTO SERVICES VALUES (2, 'Haircut + Wash', 50000);
INSERT INTO SERVICES VALUES (3, 'Haircut + Styling', 45000);
INSERT INTO SERVICES VALUES (4, 'Haircut + Wash + Styling', 60000);
INSERT INTO SERVICES VALUES (5, 'Shaving', 25000);

INSERT INTO EMPLOYEES VALUES (1, 'Raka', 'Barber');
INSERT INTO EMPLOYEES VALUES (2, 'Doni', 'Senior Barber');

INSERT INTO BOOKINGS VALUES (1, 1, 1, 1, DATE '2026-12-07', 35000);
INSERT INTO BOOKINGS VALUES (2, 2, 2, 2, DATE '2026-12-07', 50000);
COMMIT;


CREATE TABLE BOOKING_SCHEDULE (
    booking_code VARCHAR2(4) PRIMARY KEY,
    customer_name VARCHAR2(50) NOT NULL,
    barber_name VARCHAR2(50) NOT NULL,
    start_minute NUMBER NOT NULL,
    duration_minutes NUMBER NOT NULL,
    end_minute NUMBER GENERATED ALWAYS AS
        (start_minute + duration_minutes) VIRTUAL,
    CONSTRAINT ck_schedule_start CHECK (start_minute BETWEEN 0 AND 1439),
    CONSTRAINT ck_schedule_duration CHECK (duration_minutes > 0),
    CONSTRAINT ck_schedule_end CHECK (start_minute + duration_minutes <= 1440)
);

INSERT INTO BOOKING_SCHEDULE
    (booking_code, customer_name, barber_name, start_minute, duration_minutes)
VALUES ('B001', 'Andi', 'Raka', 540, 30);

INSERT INTO BOOKING_SCHEDULE
    (booking_code, customer_name, barber_name, start_minute, duration_minutes)
VALUES ('B002', 'Bima', 'Raka', 560, 30);

INSERT INTO BOOKING_SCHEDULE
    (booking_code, customer_name, barber_name, start_minute, duration_minutes)
VALUES ('B003', 'Citra', 'Raka', 570, 30);

INSERT INTO BOOKING_SCHEDULE
    (booking_code, customer_name, barber_name, start_minute, duration_minutes)
VALUES ('B004', 'Dina', 'Raka', 600, 45);

INSERT INTO BOOKING_SCHEDULE
    (booking_code, customer_name, barber_name, start_minute, duration_minutes)
VALUES ('B005', 'Eka', 'Doni', 540, 45);

INSERT INTO BOOKING_SCHEDULE
    (booking_code, customer_name, barber_name, start_minute, duration_minutes)
VALUES ('B006', 'Fajar', 'Doni', 585, 30);

INSERT INTO BOOKING_SCHEDULE
    (booking_code, customer_name, barber_name, start_minute, duration_minutes)
VALUES ('B007', 'Gita', 'Doni', 600, 30);

COMMIT;


SELECT * FROM CUSTOMERS ORDER BY CUSTOMER_ID;
SELECT * FROM SERVICES ORDER BY SERVICE_ID;
SELECT * FROM EMPLOYEES ORDER BY EMPLOYEE_ID;

SELECT
    B.booking_id,
    C.customer_name,
    S.service_name,
    E.employee_name,
    B.booking_date,
    B.total_price
FROM BOOKINGS B
JOIN CUSTOMERS C ON B.customer_id = C.customer_id
JOIN SERVICES S ON B.service_id = S.service_id
JOIN EMPLOYEES E ON B.employee_id = E.employee_id
ORDER BY B.booking_id;

SELECT
    booking_code,
    customer_name,
    barber_name,
    TO_CHAR(TRUNC(start_minute / 60), 'FM00') || ':' ||
        TO_CHAR(MOD(start_minute, 60), 'FM00') AS start_time,
    TO_CHAR(TRUNC(end_minute / 60), 'FM00') || ':' ||
        TO_CHAR(MOD(end_minute, 60), 'FM00') AS end_time
FROM BOOKING_SCHEDULE
ORDER BY booking_code;


CREATE OR REPLACE PROCEDURE RUN_GREEDY AS
    TYPE time_map IS TABLE OF NUMBER INDEX BY VARCHAR2(50);
    last_finish time_map;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== HASIL GREEDY ===');

    FOR r IN (
        SELECT booking_code, customer_name, barber_name,
               start_minute, end_minute
        FROM BOOKING_SCHEDULE
        ORDER BY end_minute, start_minute, booking_code
    ) LOOP
        IF NOT last_finish.EXISTS(r.barber_name)
           OR r.start_minute >= last_finish(r.barber_name) THEN

            DBMS_OUTPUT.PUT_LINE(
                r.booking_code || ' - ' || r.barber_name || ' - DITERIMA'
            );
            last_finish(r.barber_name) := r.end_minute;
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                r.booking_code || ' - ' || r.barber_name || ' - DITOLAK (BENTROK)'
            );
        END IF;
    END LOOP;
END;
/


CREATE OR REPLACE PROCEDURE RUN_BRUTE_FORCE AS
    TYPE text_tab IS TABLE OF VARCHAR2(50) INDEX BY PLS_INTEGER;
    TYPE number_tab IS TABLE OF NUMBER INDEX BY PLS_INTEGER;

    v_code   text_tab;
    v_name   text_tab;
    v_barber text_tab;
    v_start  number_tab;
    v_finish number_tab;

    n PLS_INTEGER := 0;
    total_subsets PLS_INTEGER;
    best_count PLS_INTEGER := -1;
    best_mask PLS_INTEGER := 0;
    chosen_count PLS_INTEGER;
    conflict BOOLEAN;
BEGIN
    FOR r IN (
        SELECT booking_code, customer_name, barber_name,
               start_minute, end_minute
        FROM BOOKING_SCHEDULE
        ORDER BY booking_code
    ) LOOP
        n := n + 1;
        v_code(n) := r.booking_code;
        v_name(n) := r.customer_name;
        v_barber(n) := r.barber_name;
        v_start(n) := r.start_minute;
        v_finish(n) := r.end_minute;
    END LOOP;

    IF n > 20 THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Brute Force dibatasi maksimal 20 booking untuk menjaga waktu proses.');
    END IF;

    total_subsets := 2 ** n;

    FOR mask IN 0 .. total_subsets - 1 LOOP
        chosen_count := 0;
        conflict := FALSE;

        FOR i IN 1 .. n LOOP
            IF BITAND(mask, 2 ** (i - 1)) > 0 THEN
                chosen_count := chosen_count + 1;

                FOR j IN i + 1 .. n LOOP
                    IF BITAND(mask, 2 ** (j - 1)) > 0 THEN
                        IF v_barber(i) = v_barber(j)
                           AND v_start(i) < v_finish(j)
                           AND v_start(j) < v_finish(i) THEN
                            conflict := TRUE;
                            EXIT;
                        END IF;
                    END IF;
                END LOOP;
            END IF;

            EXIT WHEN conflict;
        END LOOP;

        IF NOT conflict AND chosen_count > best_count THEN
            best_count := chosen_count;
            best_mask := mask;
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('=== HASIL BRUTE FORCE ===');
    DBMS_OUTPUT.PUT_LINE('Jumlah booking: ' || n);
    DBMS_OUTPUT.PUT_LINE('Kombinasi yang diperiksa: ' || total_subsets);
    DBMS_OUTPUT.PUT_LINE('Jumlah booking terbaik: ' || best_count);

    DBMS_OUTPUT.PUT_LINE('Booking diterima:');
    FOR i IN 1 .. n LOOP
        IF BITAND(best_mask, 2 ** (i - 1)) > 0 THEN
            DBMS_OUTPUT.PUT_LINE(v_code(i) || ' - ' || v_barber(i));
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Booking ditolak:');
    FOR i IN 1 .. n LOOP
        IF BITAND(best_mask, 2 ** (i - 1)) = 0 THEN
            DBMS_OUTPUT.PUT_LINE(v_code(i) || ' - ' || v_barber(i));
        END IF;
    END LOOP;
END;
/


BEGIN
    RUN_GREEDY;
    DBMS_OUTPUT.PUT_LINE(' ');
    RUN_BRUTE_FORCE;
END;
/

CREATE OR REPLACE PROCEDURE RUN_GREEDY IS

   v_start NUMBER;
v_end NUMBER;
v_elapsed_ms NUMBER;

BEGIN

    v_start := DBMS_UTILITY.GET_TIME;

   v_end := DBMS_UTILITY.GET_TIME;

v_elapsed_ms := (v_end - v_start) * 10;

DBMS_OUTPUT.PUT_LINE(
    'Waktu Eksekusi Greedy: ' || v_elapsed_ms || ' ms'
);

END;
/

create or replace procedure RUN_BRUTE_FORCE IS
v_start NUMBER;
v_end NUMBER;
v_elapsed_ms NUMBER;
BEGIN
    v_start := DBMS_UTILITY.GET_TIME;
   v_end := DBMS_UTILITY.GET_TIME;

v_elapsed_ms := (v_end - v_start) * 10;

END;
/

SET SERVEROUTPUT ON;

DECLARE
    v_start NUMBER;
    v_end NUMBER;
    v_total_ms NUMBER;
    v_rata_rata NUMBER;
BEGIN
    v_start := DBMS_UTILITY.GET_TIME;

    FOR i IN 1..100 LOOP
        RUN_BRUTE_FORCE;
    END LOOP;

    v_end := DBMS_UTILITY.GET_TIME;

    v_total_ms := (v_end - v_start) * 10;
    v_rata_rata := v_total_ms / 100;

    DBMS_OUTPUT.PUT_LINE('==============================');
    DBMS_OUTPUT.PUT_LINE('BENCHMARK BRUTE FORCE');
    DBMS_OUTPUT.PUT_LINE('Jumlah pengujian: 100 kali');
    DBMS_OUTPUT.PUT_LINE('Total waktu: ' || v_total_ms || ' ms');
    DBMS_OUTPUT.PUT_LINE('Rata-rata waktu: ' || v_rata_rata || ' ms');
    DBMS_OUTPUT.PUT_LINE('==============================');
END;
/