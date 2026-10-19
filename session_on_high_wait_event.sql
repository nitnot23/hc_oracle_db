-- Check which sessions on the high wait event

SELECT sid, serial#, username, machine, program, module,
       sql_id, prev_sql_id, seconds_in_wait, state
FROM   v$session
WHERE  event = 'SQL*Net break/reset to client';

-- Kill all sessions on the high wait events
DECLARE
  v_ok    PLS_INTEGER := 0;
  v_fail  PLS_INTEGER := 0;
BEGIN
  FOR r IN (
    SELECT s.sid, s.serial# AS serial_no
    FROM   v$session s
    WHERE  s.event    = 'SQL*Net break/reset to client'
    AND    s.username = 'PDCC_MAX_REPORT'
  )
  LOOP
    BEGIN
      rdsadmin.rdsadmin_util.disconnect(sid => r.sid, serial => r.serial_no);
      v_ok := v_ok + 1;
    EXCEPTION
      WHEN OTHERS THEN
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('FAILED sid=' || r.sid || ' serial#=' || r.serial_no || ' : ' || SQLERRM);
    END;
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('Done. Disconnected=' || v_ok || ', Failed=' || v_fail);
END;
/

