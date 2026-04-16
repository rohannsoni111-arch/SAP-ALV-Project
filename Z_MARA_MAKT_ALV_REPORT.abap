*&---------------------------------------------------------------------*
*& Report  : Z_MARA_MAKT_ALV_REPORT
*& Author  : Rohan Soni
*& Purpose : Display Material Master data from MARA + MAKT using ALV
*& Tables  : MARA (Material Master - General), MAKT (Material Descriptions)
*& T-Code  : SE38 (ABAP Editor) to create and execute
*&---------------------------------------------------------------------*
REPORT z_mara_makt_alv_report.

*======================================================================*
* SECTION 1: TABLES DECLARATION
* Declares database tables so we can use their fields in SELECT-OPTIONS
*======================================================================*
TABLES: mara.   " SAP standard Material Master table

*======================================================================*
* SECTION 2: TYPE DEFINITION
* We define our own custom structure (like a blueprint for one row)
* This holds exactly the fields we want to display in the report
*======================================================================*
TYPES: BEGIN OF ty_final,
         matnr TYPE mara-matnr,   " Material Number (e.g., 000000000100001)
         mtart TYPE mara-mtart,   " Material Type  (e.g., FERT, ROH, HALB)
         mbrsh TYPE mara-mbrsh,   " Industry Sector (e.g., M = Mechanical)
         ersda TYPE mara-ersda,   " Creation Date
         ernam TYPE mara-ernam,   " Created By (User ID)
         maktx TYPE makt-maktx,   " Material Description (text)
       END OF ty_final.

*======================================================================*
* SECTION 3: DATA DECLARATIONS
* gt_ prefix = Global Table (internal table, like an Excel sheet in memory)
* gs_ prefix = Global Structure (one single row)
*======================================================================*
DATA: gt_data     TYPE TABLE OF ty_final,  " Internal table to store fetched rows
      gs_data     TYPE ty_final.           " Work area (one row at a time)

" ALV-specific data objects (used to define column headers and display)
DATA: gt_fieldcat TYPE slis_t_fieldcat_alv,   " Field catalog table (column definitions)
      gs_fieldcat TYPE slis_fieldcat_alv,     " One field catalog row
      gs_layout   TYPE slis_layout_alv.       " ALV layout settings

*======================================================================*
* SECTION 4: SELECTION SCREEN
* This creates input fields the user sees before running the report
* SELECT-OPTIONS = range (From / To / Multiple values / Exclusions)
*======================================================================*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  " TEXT-001 = Block title — create this in SE38 > Goto > Text Elements > Text Symbols
  " Set TEXT-001 = 'Material Selection Criteria'

  SELECT-OPTIONS: s_matnr FOR mara-matnr,   " Filter by Material Number
                  s_mtart FOR mara-mtart.   " Filter by Material Type (FERT/ROH etc.)

SELECTION-SCREEN END OF BLOCK b1.

*======================================================================*
* SECTION 5: START-OF-SELECTION
* This event runs when the user clicks Execute (F8)
* We call two subroutines: one to GET data, one to DISPLAY it
*======================================================================*
START-OF-SELECTION.

  PERFORM get_data.          " Step 1: Fetch records from database

  IF gt_data IS NOT INITIAL. " Step 2: Only display if we got some data
    PERFORM display_alv.
  ELSE.
    " Show friendly error message if no records match the filters
    MESSAGE 'No records found for the given selection criteria.' TYPE 'S'
            DISPLAY LIKE 'E'.
  ENDIF.

*======================================================================*
* SECTION 6: SUBROUTINE — GET_DATA
* Fetches data from MARA and MAKT using an INNER JOIN on MATNR
* INNER JOIN = only fetch materials that exist in BOTH tables
*======================================================================*
FORM get_data.

  " New Open SQL syntax (S/4HANA style — notice @variables and ~ for table alias)
  SELECT a~matnr,    " From MARA: Material Number
         a~mtart,    " From MARA: Material Type
         a~mbrsh,    " From MARA: Industry Sector
         a~ersda,    " From MARA: Creation Date
         a~ernam,    " From MARA: Created By
         b~maktx     " From MAKT: Material Description text
    INTO TABLE @gt_data          " Store all results in our internal table
    FROM mara AS a               " MARA is aliased as 'a'
    INNER JOIN makt AS b         " MAKT is aliased as 'b'
      ON a~matnr = b~matnr      " Join condition: same Material Number
    WHERE a~matnr IN @s_matnr   " Apply user's Material Number filter
      AND a~mtart IN @s_mtart   " Apply user's Material Type filter
      AND b~spras = @sy-langu.  " CRITICAL: fetch description in user's logon language
                                 " sy-langu = current logon language (e.g., 'E' = English)

  " sy-subrc = 0 means SELECT was successful and returned at least one row
  IF sy-subrc <> 0.
    CLEAR gt_data.  " Safety clear — make sure table is empty if no data
  ENDIF.

ENDFORM.

*======================================================================*
* SECTION 7: SUBROUTINE — BUILD_FIELDCAT
* Field catalog tells ALV:
*   - Which fields to show
*   - What column header to display
*   - Column position, key field, output length etc.
* Each gs_fieldcat = one column definition
*======================================================================*
FORM build_fieldcat.

  DATA: lv_pos TYPE i VALUE 1.  " Column position counter (starts at 1)

  " --- Column 1: Material Number ---
  CLEAR gs_fieldcat.
  gs_fieldcat-col_pos    = lv_pos.          " Column position in ALV
  gs_fieldcat-fieldname  = 'MATNR'.         " Must match field name in ty_final EXACTLY
  gs_fieldcat-seltext_m  = 'Material No.'.  " Column header text (medium)
  gs_fieldcat-outputlen  = 18.              " Column width in characters
  gs_fieldcat-key        = 'X'.             " Mark as key field (bold, fixed column)
  APPEND gs_fieldcat TO gt_fieldcat.
  ADD 1 TO lv_pos.

  " --- Column 2: Material Type ---
  CLEAR gs_fieldcat.
  gs_fieldcat-col_pos    = lv_pos.
  gs_fieldcat-fieldname  = 'MTART'.
  gs_fieldcat-seltext_m  = 'Mat. Type'.
  gs_fieldcat-outputlen  = 10.
  APPEND gs_fieldcat TO gt_fieldcat.
  ADD 1 TO lv_pos.

  " --- Column 3: Industry Sector ---
  CLEAR gs_fieldcat.
  gs_fieldcat-col_pos    = lv_pos.
  gs_fieldcat-fieldname  = 'MBRSH'.
  gs_fieldcat-seltext_m  = 'Industry'.
  gs_fieldcat-outputlen  = 10.
  APPEND gs_fieldcat TO gt_fieldcat.
  ADD 1 TO lv_pos.

  " --- Column 4: Created On (Date) ---
  CLEAR gs_fieldcat.
  gs_fieldcat-col_pos    = lv_pos.
  gs_fieldcat-fieldname  = 'ERSDA'.
  gs_fieldcat-seltext_m  = 'Created On'.
  gs_fieldcat-outputlen  = 10.
  APPEND gs_fieldcat TO gt_fieldcat.
  ADD 1 TO lv_pos.

  " --- Column 5: Created By (User) ---
  CLEAR gs_fieldcat.
  gs_fieldcat-col_pos    = lv_pos.
  gs_fieldcat-fieldname  = 'ERNAM'.
  gs_fieldcat-seltext_m  = 'Created By'.
  gs_fieldcat-outputlen  = 12.
  APPEND gs_fieldcat TO gt_fieldcat.
  ADD 1 TO lv_pos.

  " --- Column 6: Material Description ---
  CLEAR gs_fieldcat.
  gs_fieldcat-col_pos    = lv_pos.
  gs_fieldcat-fieldname  = 'MAKTX'.
  gs_fieldcat-seltext_m  = 'Description'.
  gs_fieldcat-outputlen  = 40.
  APPEND gs_fieldcat TO gt_fieldcat.
  ADD 1 TO lv_pos.

ENDFORM.

*======================================================================*
* SECTION 8: SUBROUTINE — DISPLAY_ALV
* Calls REUSE_ALV_GRID_DISPLAY to render the interactive ALV grid
* This is the standard SAP Function Module for ALV display
*======================================================================*
FORM display_alv.

  PERFORM build_fieldcat.   " Build column definitions first

  " Set ALV Layout properties
  gs_layout-zebra          = 'X'.  " Alternating row colors (easier to read)
  gs_layout-colwidth_optimize = 'X'.  " Auto-adjust column widths

  " Call the standard ALV Function Module
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid    " Current program name (sy-repid = this report)
      it_fieldcat        = gt_fieldcat " Our column definitions
      is_layout          = gs_layout   " Our layout settings
      i_save             = 'A'         " Allow saving ALV layout variants ('A' = all)
    TABLES
      t_outtab           = gt_data     " The internal table with all our data rows
    EXCEPTIONS
      program_error      = 1
      OTHERS             = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Error occurred while displaying ALV report.' TYPE 'E'.
  ENDIF.

ENDFORM.