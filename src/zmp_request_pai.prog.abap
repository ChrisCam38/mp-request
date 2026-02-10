*&---------------------------------------------------------------------*
*& Include          ZLA02MP_REQ_CT_PAI
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  PAI_0100  INPUT
*&---------------------------------------------------------------------*
*       Screen 100
*----------------------------------------------------------------------*
MODULE pai_0100 INPUT.

  CASE sy-ucomm.

    WHEN gc_btn_create.                                              " <---BTN CREATE

      gv_mode = gc_mode_create.

      CLEAR sy-ucomm.
      CLEAR:                                                         " Deleting previous values in fields:
            zla02dt_req_ct-req_user,                                 " 1. User
            zla02dt_req_ct-req_tcode,                                " 2. Tcode
            zla02dt_req_ct-req_reason.                               " 3. Reason

      zla02dt_req_ct-req_date = sy-datum.                            " Default date
      zla02dt_req_ct-req_user = sy-uname.                            " Default user

      CALL SCREEN 200.

    WHEN gc_btn_modify.                                              " <---BTN MODIFY

      go_request->set_req_id( iv_req_id = zla02dt_req_ct-req_id ).   " Setting the ID
      DATA(lv_editable) = go_request->is_editable( ).                " Checking if status = Pending

      IF lv_editable = abap_true.                                    " If status is Pending:
        gv_mode = gc_mode_modify.                                    " 1. Visual mode: modify

        DATA(lv_ok) = go_request->lock_request( ).                   " 2. Lock the object
        go_request->fetch_data( ).                                   " 3. Fetch data

        IF lv_ok = abap_false.                                       " If request is being edited:
          gv_mode =  gc_mode_visualize.                              " Change visual mode: visualize
        ENDIF.
      ELSE.
        gv_mode = gc_mode_visualize.
        go_request->fetch_data( ).
        MESSAGE s013(zla02msg_req) with zla02dt_req_ct-req_id.       " Msg: request is not editable
      ENDIF.

      CLEAR sy-ucomm.
      CALL SCREEN 200.

    WHEN gc_btn_visualize.                                           " <---BTN VISUALIZE

      gv_mode = gc_mode_visualize.                                   " Visual mode: visualize

      go_request->set_req_id( iv_req_id = zla02dt_req_ct-req_id ).   " Set ID request
      go_request->fetch_data( ).                                     " Fetch data

      CLEAR sy-ucomm.
      CALL SCREEN 200.

    WHEN gc_btn_back OR gc_btn_exit OR gc_btn_cancel.                " <---EXIT BTN'S
      CLEAR sy-ucomm.
      LEAVE PROGRAM.
  ENDCASE.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  PAI_0200  INPUT
*&---------------------------------------------------------------------*
*       Screen 200
*----------------------------------------------------------------------*
MODULE pai_0200 INPUT.
  CASE sy-ucomm.

    WHEN gc_btn_save.                                                " <---SAVE BTN

      IF gv_mode = gc_mode_modify.                                   " Visual mode: modify

        go_request->update_request( ).                               " Update the request
        go_request->unlock_request( ).

        gv_mode = gc_mode_visualize.                                 " After update, change visual mode: visualize

      ELSEIF gv_mode = gc_mode_create.

        go_request->create_request( ).                               " Insert request into db
        gv_mode = gc_mode_visualize.                                 " Change visual mode: display
      ELSE.
        MESSAGE e007(zla02msg_req) WITH zla02dt_req_ct-req_id.       " Msg: request already saved
      ENDIF.

    WHEN gc_btn_back OR gc_btn_exit OR gc_btn_cancel.                " <---BACK BTN

      CLEAR sy-ucomm.
      IF gv_mode = gc_mode_modify.
        go_request->unlock_request( ).
      ENDIF.
      LEAVE TO SCREEN 0.

  ENDCASE.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  VALIDATE_REQ_ID  INPUT - SCREEN 100
*&---------------------------------------------------------------------*
*       Validate if field Request No. is empty
*----------------------------------------------------------------------*

MODULE validate_req_id INPUT.

  IF sy-ucomm = gc_btn_modify OR sy-ucomm = gc_btn_visualize.        " If btn modify/visualize is pressed

    go_request->set_req_id( iv_req_id = zla02dt_req_ct-req_id ).     " Set ID request from input field

    IF zla02dt_req_ct-req_id IS INITIAL.                             " If is empty
      MESSAGE e009(zla02msg_req).                                    " Msg: enter the request number

    ELSEIF go_request->exists( ) = abap_false.                       " If request don't exist
      MESSAGE e000(zla02msg_req) WITH zla02dt_req_ct-req_id.         " Msg: request don't exist

    ENDIF.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_REQ_STATUS  INPUT - SCREEN 200
*&---------------------------------------------------------------------*
*       Validates if REQ_STATUS = 'P'
*----------------------------------------------------------------------*
MODULE validate_req_status INPUT.

  IF gv_mode = gc_mode_modify.

    IF zla02dt_req_ct-req_status = gc_status_pending.                " If request status is 'P' pending
      MESSAGE e010(zla02msg_req).                                    " Msg: change status to A or R to update
    ENDIF.

  ENDIF.
ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  HANDLE_EXIT - Screen 200
*&---------------------------------------------------------------------*
*       Handle exit when input has active fields
*----------------------------------------------------------------------*
MODULE handle_exit INPUT.

  DATA: lv_answer TYPE c.

  CASE gv_mode.

    WHEN gc_mode_modify.                                             " <---Visual mode: modify

      IF sy-ucomm = gc_btn_back OR                                   " If user press back
         sy-ucomm = gc_btn_exit OR                                   " exit
         sy-ucomm = gc_btn_cancel.                                   " or cancel btn

        go_request->unlock_request( ).                               " Unlock request before leaving
        CLEAR sy-ucomm.
        LEAVE TO SCREEN 0.
      ENDIF.

    WHEN gc_mode_create.                                             " <---Visual mode: create

      DATA: lt_values TYPE TABLE OF dynpread,
            ls_values TYPE dynpread.

      lt_values = VALUE #(
        ( fieldname = gc_fld_req_user )                              " User input field
        ( fieldname = gc_fld_req_tcode )                             " Tcode input field
        ( fieldname = gc_fld_req_reason )                            " Reason input field
      ).

      CALL FUNCTION 'DYNP_VALUES_READ'
        EXPORTING
          dyname     = sy-cprog
          dynumb     = sy-dynnr
        TABLES
          dynpfields = lt_values
        EXCEPTIONS
          OTHERS     = 1.

      LOOP AT lt_values INTO ls_values.                               " Move screen values into global structure

        CASE ls_values-fieldname.

          WHEN gc_fld_req_user.
            zla02dt_req_ct-req_user = ls_values-fieldvalue.

          WHEN gc_fld_req_tcode.
            zla02dt_req_ct-req_tcode = ls_values-fieldvalue.

          WHEN gc_fld_req_reason.
            zla02dt_req_ct-req_reason = ls_values-fieldvalue.
        ENDCASE.
      ENDLOOP.



      IF sy-ucomm = gc_btn_back OR                                   " If user press back
         sy-ucomm = gc_btn_exit OR                                   " exit
         sy-ucomm = gc_btn_cancel.                                   " or cancel btn

        IF  zla02dt_req_ct-req_tcode  IS NOT INITIAL OR              " <--- Check for unsaved data
            zla02dt_req_ct-req_reason IS NOT INITIAL OR
            zla02dt_req_ct-req_user <> sy-uname.                     " Check if default user has change to displa pop up


          CALL FUNCTION 'POPUP_TO_CONFIRM'                            " Ask confirmation before leaving
            EXPORTING
              titlebar              = TEXT-001
              text_question         = TEXT-002
              display_cancel_button = abap_false
            IMPORTING
              answer                = lv_answer.

          IF lv_answer = '1'.                                        " User confirmed exit
            LEAVE TO SCREEN 0.
          ELSE.                                                      " User cancelled exit -> stay on same screen
            CLEAR sy-ucomm.
            LEAVE SCREEN.
          ENDIF.

        ELSE.
          CLEAR sy-ucomm.                                                    " No data entered -> safe to exit immediately
          LEAVE TO SCREEN 0.
        ENDIF.

      ENDIF.
  ENDCASE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_USER  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validate_user INPUT.
  DATA lv_user TYPE usr02-bname.

  SELECT SINGLE bname
    FROM usr02
    WHERE bname = @zla02dt_req_ct-req_user
    INTO @lv_user.

  IF sy-subrc <> 0.
    MESSAGE e011(zla02msg_req) WITH zla02dt_req_ct-req_user.         " User doesn't exits
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_TCODE  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validate_tcode INPUT.
  DATA lv_tcode TYPE tstc-tcode.

  SELECT SINGLE tcode
    FROM tstc
    WHERE tcode = @zla02dt_req_ct-req_tcode
    INTO @lv_tcode.

  IF sy-subrc <> 0.
    MESSAGE e012(zla02msg_req) WITH zla02dt_req_ct-req_tcode.        " Transaction doesn't exits
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATE_REASON  INPUT
*&---------------------------------------------------------------------*
*       Empty, just used to avoid edit lock
*----------------------------------------------------------------------*
MODULE validate_reason INPUT.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  F4_REQ_ID  INPUT
*&---------------------------------------------------------------------*
*       Search help for REQ_ID
*----------------------------------------------------------------------*
MODULE f4_req_id INPUT.

  TYPES: BEGIN  OF lty_req_id,
           req_id TYPE zla02dt_req_ct-req_id,
         END OF lty_req_id.

  DATA: lt_req_id TYPE TABLE OF lty_req_id.

  SELECT req_id                                                      " Fetching data from table
    FROM zla02dt_req_ct
    INTO TABLE lt_req_id                                             " Internal table with all request id
    WHERE req_id IS NOT NULL.                                        " Dummy where condition to avoid code inspector warning
  SORT lt_req_id BY req_id.



  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield        = 'req_id'
      dynpprog        = sy-repid                           " sy-repid: system variable that contains program name
      dynpnr          = sy-dynnr
      dynprofield     = gc_fld_req_id                      " Name of field from screen painter
      value_org       = 'S'                                " Used in new
    TABLES
      value_tab       = lt_req_id
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.


ENDMODULE.
