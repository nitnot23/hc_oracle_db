DECLARE
           sid NUMBER;
           serial NUMBER;
        BEGIN
           SELECT s.sid, s.serial#
             INTO sid, serial
             FROM v$session s
             WHERE s.sid = <session_sid> AND s.serial# = <session_serial#>;
           rdsadmin.rdsadmin_util.disconnect(sid => sid, serial => serial);
        END;

-- PECL Kill Sessions --
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    v_count NUMBER := 0;
BEGIN
    FOR s IN (
        SELECT sid, serial#
        FROM v$session
        WHERE status = 'INACTIVE'
          AND event = 'SQL*Net break/reset to client'
          AND type = 'USER'
          AND username IS NOT NULL
          AND sid <> TO_NUMBER(SYS_CONTEXT('USERENV', 'SID'))
    )
    LOOP
        BEGIN
            rdsadmin.rdsadmin_util.kill(
                sid    => s.sid,
                serial => s.serial#,
                method => 'IMMEDIATE'
            );

            v_count := v_count + 1;

            DBMS_OUTPUT.PUT_LINE(
                'Killed SID: ' || s.sid ||
                ', SERIAL#: ' || s.serial#
            );

        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE(
                    'Failed SID: ' || s.sid ||
                    ', SERIAL#: ' || s.serial# ||
                    ', Error: ' || SQLERRM
                );
        END;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Total kill requests: ' || v_count);
END;
/
