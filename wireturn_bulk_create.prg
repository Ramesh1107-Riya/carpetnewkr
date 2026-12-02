*=====================================================================
* wireturn_bulk_create.prg   -   ONE-TIME setup for the bulk return form (wibulkretn.prg)
*
*  1. adds WIRETURN.GRPID  C(15) + index tag GRPID: the Order Form GRPID (e.g. "1002")
*     of the rows written by the bulk return.  Old rows stay blank.
*  2. creates the table WIRETURN_BULK in carpet.dbc: ONE line per bulk return (the total,
*     e.g. 5 kg) from the OLs of one Order Form - same structure as WIISSUE_BULK:
*        GRPID    Order Form group, same value as Casupord.GRPID  (N 6)
*        BULKID   internal id of the line (only inside Wireturn_bulk)
*        TOTSQMT  total SqMt of the OLs of the GRPID   (from Cabuyord.Sqmt)
*        NOL      number of OLs of the GRPID
*        the other fields are the same as in WIRETURN
*
* HOW TO RUN: all users out of the program (System Utilities - Close All Terminals),
*   then in the VFP command window, from the program folder:
*       DO wireturn_bulk_create
* Safe to run again: each step does nothing when it is already done.
*=====================================================================
LOCAL lcSafety, lcExcl, llOk, lcMsg
lcSafety = SET("SAFETY")
lcExcl = SET("EXCLUSIVE")
SET SAFETY OFF
SET EXCLUSIVE ON
llOk = .T.
lcMsg = ""
OPEN DATABASE carpet EXCLUSIVE
IF !DBUSED("carpet")
	=MESSAGEBOX("Cannot open database CARPET exclusively. Close the program on all computers and try again.", 16, "Wireturn_bulk")
	llOk = .F.
ENDIF

* 1. Wireturn.GRPID
IF llOk
	USE wireturn EXCLUSIVE IN 0 ALIAS wr_mig
	IF !USED("wr_mig")
		=MESSAGEBOX("Cannot open WIRETURN exclusively (in use?).", 16, "Wireturn_bulk")
		llOk = .F.
	ENDIF
ENDIF
IF llOk
	SELECT wr_mig
	IF TYPE("wr_mig.grpid") = "U"
		ALTER TABLE wr_mig ADD COLUMN grpid C(15)
		INDEX ON grpid TAG grpid
		lcMsg = lcMsg + "Wireturn.GRPID added (C15, index tag GRPID)." + CHR(13)
	ELSE
		lcMsg = lcMsg + "Wireturn.GRPID was already there." + CHR(13)
	ENDIF
	USE IN wr_mig
ENDIF

* 2. Wireturn_bulk
IF llOk
	IF INDBC("wireturn_bulk", "TABLE")
		lcMsg = lcMsg + "Wireturn_bulk was already there." + CHR(13)
	ELSE
		IF FILE("wireturn_bulk.dbf")
			=MESSAGEBOX("wireturn_bulk.dbf is on disk but not in the database." + CHR(13) + ;
				"It was not changed.  Rename or move it, and run this again.", 16, "Wireturn_bulk")
			llOk = .F.
		ELSE
			CREATE TABLE wireturn_bulk ( ;
				grpid N(6), bulkid C(15), party C(20), quality C(10), ytype C(6), colour C(10), ;
				date D, quantity N(11,3), billno C(8), rate N(8,2), amt N(12,2), comment C(25), ;
				optionbl C(1) DEFAULT "L", po_no C(15), slipno C(5), dyewht C(1), ;
				datetime T DEFAULT DATETIME(), entryby C(10), totsqmt N(9,2), nol N(3))
			INDEX ON grpid TAG grpid
			INDEX ON bulkid TAG bulkid
			INDEX ON billno TAG billno
			INDEX ON date TAG date
			USE
			lcMsg = lcMsg + "Wireturn_bulk created." + CHR(13)
		ENDIF
	ENDIF
ENDIF

CLOSE DATABASES
SET EXCLUSIVE &lcExcl
SET SAFETY &lcSafety
IF llOk
	=MESSAGEBOX(lcMsg + CHR(13) + "Bulk return is ready:  DO wibulkretn", 64, "Wireturn_bulk")
ENDIF
RETURN
