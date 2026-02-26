      * Assisted by watsonx Code Assistant for Z
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPPNX461.
       AUTHOR. WATSON.
       DATE-WRITTEN. 2026-02-26.
      *================================================================*
      * PROGRAM: OPPNX461                                             *
      * PURPOSE: SQL STATEMENT INPUT SCREEN FOR PDB2E180 ROUTINE      *
      *          ALLOWS USER TO INPUT SQL STATEMENTS FOR PROCESSING   *
      *================================================================*

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *================================================================*
      *================================================================*
      * CICS INTERFACE DEFINITIONS                                    *
      *================================================================*
       01  DFHAID                     PIC X(04).
           88  PF01-PRESSED            VALUE 'F01'.
           88  PF03-PRESSED            VALUE 'F03'.
           88  PF05-PRESSED            VALUE 'F05'.
           88  PF07-PRESSED            VALUE 'F07'.
           88  PF08-PRESSED            VALUE 'F08'.
           88  ENTER-PRESSED           VALUE 'ENTR'.

       01  EIBRESP                    PIC S9(8) COMP VALUE 0.
           88  EIBRESP-NORMAL          VALUE 0.

      *================================================================*
      * WORKING STORAGE VARIABLES                                   *
      *================================================================*
       01  WS-VARIABLES.
           05  WS-MSG                  PIC X(79) VALUE SPACES.
           05  WS-POS                  PIC 9(04) VALUE ZEROES.
           05  WS-IC1                  PIC 9(02) VALUE ZEROES.
           05  WS-IC2                  PIC 9(02) VALUE ZEROES.
           05  WS-IC30                 PIC 9(02) VALUE ZEROES.
           05  WS-SEQL                 PIC 9(02) VALUE ZEROES.
           05  WS-SEQL-INC              PIC 9(02) VALUE ZEROES.
           05  WS-EOF-FLAG              PIC X(01) VALUE 'N'.
               88  EOF                  VALUE 'Y'.
           05  WS-MAP-NAME             PIC X(08) VALUE 'OPPM461X'.

      *================================================================*
      * PARAMETER AREA - CORRESPONDS TO NATURAL PARAMETER DEFINITIONS   *
      *================================================================*
       01  PRM-AREA.
           05  PRM-TX-SQL              PIC X(72) OCCURS 60 TIMES.
           05  PRM-CD-CNF              PIC X(01) VALUE 'N'.

      *================================================================*
      * LOCAL VARIABLES FROM OPPL115G AND ATCL6000                    *
      *================================================================*
       01  OPPM461X-AREA.
           05  PROGRAM-FIELD           PIC X(08) VALUE 'OPPM461X'.
           05  M115E-TX-OBS           PIC X(72) OCCURS 60 TIMES.
           05  M115E-CV-OBS           PIC X(01) OCCURS 60 TIMES.
           05  M115E-IC               PIC 9(07) VALUE 1.

      *================================================================*
      * CICS INTERFACE VARIABLES                                     *
      *================================================================*
       01  WS-CICS-VARIABLES.
           05  WS-EIBRESP             PIC S9(8) COMP VALUE 0.
           05  WS-EIBAID              PIC X(04) VALUE SPACES.

       LINKAGE SECTION.
       01  DFHCOMMAREA.
           05  LK-PRM-TX-SQL          PIC X(72) OCCURS 60 TIMES.
           05  LK-PRM-CD-CNF          PIC X(01).

       PROCEDURE DIVISION.
      *================================================================*
      * MAIN PROCESSING LOGIC                                         *
      *================================================================*
       0000-MAIN.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PROCESS UNTIL EOF
           PERFORM 9000-TERMINATE
           GOBACK.

      *================================================================*
      * INITIALIZE PROGRAM VARIABLES                                  *
      *================================================================*
       1000-INITIALIZE.
           MOVE 'N' TO PRM-CD-CNF
           MOVE 1 TO M115E-IC
           MOVE SPACES TO M115E-TX-OBS(1:60)
           MOVE SPACES TO PRM-TX-SQL(1:60).

           PERFORM 1100-SAVE-PREVIOUS-ENTRIES.

      *================================================================*
      * SAVE PREVIOUSLY ENTERED SQL STATEMENTS                         *
      *================================================================*
       1100-SAVE-PREVIOUS-ENTRIES.
           MOVE ZEROES TO WS-IC2
           PERFORM VARYING WS-IC1 FROM 1 BY 1 UNTIL WS-IC1 > 60
               IF PRM-TX-SQL(WS-IC1) NOT EQUAL SPACES
                   ADD 1 TO WS-IC2
                   MOVE PRM-TX-SQL(WS-IC1) TO M115E-TX-OBS(WS-IC2)
               END-IF
           END-PERFORM.

      *================================================================*
      * MAIN PROCESSING LOOP                                          *
      *================================================================*
       2000-PROCESS.
           PERFORM 2100-DISPLAY-SCREEN
           PERFORM 2200-PROCESS-INPUT.

      *================================================================*
      * DISPLAY SCREEN                                                *
      *================================================================*
       2100-DISPLAY-SCREEN.
           EXEC CICS SEND MAP(WS-MAP-NAME)
                MAPSET('OPPM461X')
                FROM(OPPM461X-AREA)
                ERASE
                FREEKB
           END-EXEC.

      *================================================================*
      * PROCESS USER INPUT                                            *
      *================================================================*
       2200-PROCESS-INPUT.
           EXEC CICS RECEIVE MAP(WS-MAP-NAME)
                INTO(OPPM461X-AREA)
                MAPSET('OPPM461X')
                RESP(WS-EIBRESP)
           END-EXEC.

           EVALUATE TRUE
               WHEN PF01-PRESSED
                   CALL 'OPPNX004' USING BY CONTENT '210100'
               WHEN PF03-PRESSED
                   MOVE 'Y' TO WS-EOF-FLAG
               WHEN PF05-PRESSED
                   CONTINUE
               WHEN PF07-PRESSED
                   PERFORM 3000-PREVIOUS-PAGE
               WHEN PF08-PRESSED
                   PERFORM 4000-NEXT-PAGE
               WHEN ENTER-PRESSED
                   PERFORM 5000-PROCESS-ENTER
                   IF PRM-CD-CNF = 'S'
                       MOVE 'Y' TO WS-EOF-FLAG
                   END-IF
               WHEN OTHER
                   MOVE 'Tecla de função não disponível.' TO WS-MSG
                   EXEC CICS SEND TEXT FROM(WS-MSG)
                        ERASE
                        FREEKB
                   END-EXEC
           END-EVALUATE.

      *================================================================*
      * PREVIOUS PAGE NAVIGATION                                       *
      *================================================================*
       3000-PREVIOUS-PAGE.
           SUBTRACT 15 FROM M115E-IC
           IF M115E-IC < 1
               MOVE 1 TO M115E-IC
               MOVE 'Primeira página.' TO WS-MSG
               EXEC CICS SEND TEXT FROM(WS-MSG)
                    ERASE
                    FREEKB
               END-EXEC
           END-IF.

      *================================================================*
      * NEXT PAGE NAVIGATION                                           *
      *================================================================*
       4000-NEXT-PAGE.
           ADD 15 TO M115E-IC
           IF M115E-IC > 46
               MOVE 46 TO M115E-IC
               MOVE 'Última página.' TO WS-MSG
               EXEC CICS SEND TEXT FROM(WS-MSG)
                    ERASE
                    FREEKB
               END-EXEC
           END-IF.

      *================================================================*
      * PROCESS ENTER KEY                                             *
      *================================================================*
       5000-PROCESS-ENTER.
           MOVE ZEROES TO WS-IC2
           MOVE SPACES TO PRM-TX-SQL(1:60).

           PERFORM VARYING WS-IC1 FROM 1 BY 1 UNTIL WS-IC1 > 60
               IF M115E-TX-OBS(WS-IC1) NOT EQUAL SPACES
                   ADD 1 TO WS-IC2
                   MOVE M115E-TX-OBS(WS-IC1) TO PRM-TX-SQL(WS-IC2)
               END-IF
           END-PERFORM.

           PERFORM VARYING WS-IC1 FROM 1 BY 1 UNTIL WS-IC1 > 60
               IF PRM-TX-SQL(WS-IC1) NOT EQUAL SPACES
                   PERFORM 5010-NOT-EMPTY
                   EXIT PERFORM
               END-IF
           END-PERFORM
           MOVE 'Ao menos uma linha deve ser preenchida.' TO WS-MSG
           EXEC CICS SEND TEXT FROM(WS-MSG)
                ERASE
                FREEKB
           END-EXEC
           PERFORM 5090-EXIT-ENTER.

       5010-NOT-EMPTY.
           MOVE 'S' TO PRM-CD-CNF.

       5090-EXIT-ENTER.
           EXIT.

      *================================================================*
      * TERMINATE PROGRAM                                             *
      *================================================================*
       9000-TERMINATE.
           MOVE PRM-TX-SQL(1:60) TO LK-PRM-TX-SQL(1:60)
           MOVE PRM-CD-CNF TO LK-PRM-CD-CNF.

           EXEC CICS RETURN
           END-EXEC.