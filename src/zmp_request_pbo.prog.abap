*&---------------------------------------------------------------------*
*& Include          ZLA02MP_REQ_CT_PBO
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module PBO_0100 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE pbo_0100 OUTPUT.

  SET PF-STATUS gc_pfstatus_screen_0100.         " Activate main function keys for screen 100
  SET TITLEBAR gc_titlebar_100.                  " Set screen title

  IF go_request IS INITIAL.
    go_request = NEW lcl_request( ).
  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Module PBO_0200 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE pbo_0200 OUTPUT.

  DATA: lv_mode_title TYPE string.
  DATA: lt_exclude TYPE TABLE OF syucomm.         " Function codes to disable (Save btn)

  CLEAR lt_exclude.

  CASE gv_mode.

    WHEN gc_mode_visualize.
      APPEND gc_btn_save TO lt_exclude.          " Disable SAVE in visualize mode
      lv_mode_title = gc_title_display.

    WHEN gc_mode_create.                         " Btn SAVE allowed in create mode
      lv_mode_title = gc_title_create.

    WHEN gc_mode_modify.                         " Btn SAVE allowed in modify mode
      lv_mode_title = gc_title_modify.

  ENDCASE.

  SET PF-STATUS gc_pfstatus_screen_0200 EXCLUDING lt_exclude.

  SET TITLEBAR gc_titlebar_200 with lv_mode_title.         " Set screen title

  PERFORM adjust_screen_0200.

ENDMODULE.

*&---------------------------------------------------------------------*
*& FORM TO ADJUST THE UI OF SCREEN 200
*&---------------------------------------------------------------------*
*& Adjust fields for screen 200 based on the current mode (C/M/V)
*&---------------------------------------------------------------------*
FORM adjust_screen_0200.

  LOOP AT SCREEN.                                " Iterate all screen elements to adjust visibility/input attributes

    CASE gv_mode.

      WHEN gc_mode_create.                       " Behavior when creating a new request
        PERFORM mode_create USING screen.

      WHEN gc_mode_visualize.                    " Behavior when displaying a read only request
        PERFORM mode_visualize USING screen.

      WHEN gc_mode_modify.                       " Behavior when modifying an existing request
        PERFORM mode_modify USING screen.

    ENDCASE.

    MODIFY SCREEN.                               " Apply updated attributes to current screen element
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& FORM mode_create -  Mode: Create 'C'
*&---------------------------------------------------------------------*
*   UI Behavior:
*     - Request ID and Status: hidden (system-generated)
*     - Date field: visible but read-only (auto-filled)
*     - All other fields: editable
*&---------------------------------------------------------------------*
FORM mode_create USING ps_screen TYPE screen.              " In Create mode:

  CASE ps_screen-name.

    WHEN gc_fld_req_id OR                                  " Hide ID and Status
         gc_fld_req_status.
      ps_screen-invisible = 1.
      ps_screen-input     = 0.


    WHEN gc_fld_req_date.                                  " Date: read-only
      ps_screen-invisible = 0.
      ps_screen-input     = 0.                             " <-- Blocked

    WHEN OTHERS.                                           " All other fields available
      ps_screen-input     = 1.
      ps_screen-invisible = 0.

  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*& FORM mode_modify - Mode: Modify 'M'
*&---------------------------------------------------------------------*
*   UI Behavior:
*     - Only the Status field is editable.
*     - All other fields remain locked.
*&---------------------------------------------------------------------*
FORM mode_modify USING ps_screen TYPE screen.

  CASE ps_screen-name.

    WHEN gc_fld_req_status.                                " Not visible fields
      ps_screen-input     = 1.
      ps_screen-invisible = 0.
      ps_screen-active    = 1.

    WHEN OTHERS.
      ps_screen-input = 0.

  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*& FORM mode_visualize - Mode: Visualize 'V'
*&---------------------------------------------------------------------*
*   UI Behavior:
*     - All fields are visible but read-only.
*     - No input is allowed in this mode.
*&---------------------------------------------------------------------*
FORM mode_visualize USING ps_screen TYPE screen.

  CASE ps_screen-name.

    WHEN OTHERS.
      ps_screen-input = 0.
      ps_screen-invisible = 0.
  ENDCASE.

ENDFORM.
