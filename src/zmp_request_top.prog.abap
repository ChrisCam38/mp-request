*&---------------------------------------------------------------------*
*& Include          ZLA02MP_REQ_CT_TOP
*&---------------------------------------------------------------------*

TABLES: zla02dt_req_ct.

* Global variables
*&---------------------------------------------------------------------*
DATA: gv_mode                        TYPE zla02de_status.        " Global mode variable (Create/Modify/Visualize)

* Global constants
*&---------------------------------------------------------------------*
* Request Status
CONSTANTS: gc_status_pending         TYPE zla02de_status VALUE 'P'.
CONSTANTS: gc_status_approved        TYPE zla02de_status VALUE 'A'.
CONSTANTS: gc_status_rejected        TYPE zla02de_status VALUE 'R'.

* Screen modes
CONSTANTS: gc_mode_create            TYPE zla02de_status VALUE 'C'.
CONSTANTS: gc_mode_modify            TYPE zla02de_status VALUE 'M'.
CONSTANTS: gc_mode_visualize         TYPE zla02de_status VALUE 'V'.

* Range number
CONSTANTS: gc_nr_range_request       TYPE inri-nrrangenr VALUE '01'.
CONSTANTS: gc_nr_object_request      TYPE inri-object    VALUE 'ZREQ_ID'.

* Button Function Codes
CONSTANTS: gc_btn_create             TYPE syucomm VALUE 'CREATE'.
CONSTANTS: gc_btn_modify             TYPE syucomm VALUE 'MODIFY'.
CONSTANTS: gc_btn_visualize          TYPE syucomm VALUE 'VISUALIZE'.
CONSTANTS: gc_btn_save               TYPE syucomm VALUE 'SAVE'.
CONSTANTS: gc_btn_back               TYPE syucomm VALUE 'BACK'.
CONSTANTS: gc_btn_exit               TYPE syucomm VALUE 'EXIT'.
CONSTANTS: gc_btn_cancel             TYPE syucomm VALUE 'CANC'.

* Input field names
CONSTANTS: gc_fld_req_id             TYPE dynpread-fieldname VALUE 'ZLA02DT_REQ_CT-REQ_ID'.
CONSTANTS: gc_fld_req_user           TYPE dynpread-fieldname VALUE 'ZLA02DT_REQ_CT-REQ_USER'.
CONSTANTS: gc_fld_req_status         TYPE dynpread-fieldname VALUE 'ZLA02DT_REQ_CT-REQ_STATUS'.
CONSTANTS: gc_fld_req_tcode          TYPE dynpread-fieldname VALUE 'ZLA02DT_REQ_CT-REQ_TCODE'.
CONSTANTS: gc_fld_req_date           TYPE dynpread-fieldname VALUE 'ZLA02DT_REQ_CT-REQ_DATE'.
CONSTANTS: gc_fld_req_reason         TYPE dynpread-fieldname VALUE 'ZLA02DT_REQ_CT-REQ_REASON'.

" PF-STATUS
CONSTANTS: gc_pfstatus_screen_0100   TYPE sypfkey VALUE 'MAIN'.
CONSTANTS: gc_pfstatus_screen_0200   TYPE sypfkey VALUE 'SCREEN_0200'.

" Titlebar identifiers for screens
CONSTANTS: gc_titlebar_100           TYPE sytitle VALUE 'SCR-100'.
CONSTANTS: gc_titlebar_200           TYPE sytitle VALUE 'SCR-200'.

* Title mode labels
CONSTANTS: gc_title_create          TYPE string VALUE 'Create'.
CONSTANTS: gc_title_modify          TYPE string VALUE 'Modify'.
CONSTANTS: gc_title_display         TYPE string VALUE 'Display'.

* Forward class declaration
*&---------------------------------------------------------------------*
CLASS lcl_request DEFINITION DEFERRED.

* Global objects
*&---------------------------------------------------------------------*
DATA: go_request TYPE REF TO lcl_request.
