*&---------------------------------------------------------------------*
*& Include          ZLA02MP_REQ_CT_CLS
*&---------------------------------------------------------------------*
*----------------------------------------------------------------------*
CLASS lcl_request DEFINITION.
  PUBLIC SECTION.
    METHODS:
      set_req_id                                           " Sets the ID request from input field
        IMPORTING iv_req_id TYPE zla02dt_req_ct-req_id,
      exists                                               " Checks if the request exists
        RETURNING VALUE(rv_exist) TYPE abap_bool,
      fetch_data,                                          " Loads data for V/M mode
      is_editable                                          " If stutus = Pending (P) is editable
        RETURNING VALUE(rv_editable) TYPE abap_bool,
      lock_request                                         " Lock request for edit mode
        RETURNING VALUE(rv_ok) TYPE abap_bool,
      unlock_request,                                      " Unlock entry
      update_request,                                      " Update existing request
      create_request.                                      " Create new request
  PRIVATE SECTION.
    DATA: mv_req_id  TYPE zla02dt_req_ct-req_id.           " Current request ID - from input field

ENDCLASS.

CLASS lcl_request IMPLEMENTATION.                          " Sets the ID request from input field
  METHOD set_req_id.
    me->mv_req_id = iv_req_id.                             " Store request ID
  ENDMETHOD.

  METHOD exists.                                           " Check if request exists in DB
    SELECT SINGLE @abap_true                               " Return TRUE if record exists
      FROM zla02dt_req_ct
      WHERE req_id = @me->mv_req_id
      INTO @rv_exist.

    IF sy-subrc <> 0.
      rv_exist = abap_false.                               " No record found - return FALSE
    ENDIF.
  ENDMETHOD.

  METHOD fetch_data.                                       " Fetch record by request ID
    TYPES: BEGIN OF lty_data,
             req_id     TYPE numc10,
             req_user   TYPE xubname,
             req_date   TYPE dats,
             req_tcode  TYPE bp_tcode,
             req_reason TYPE c LENGTH 132,
             req_status TYPE zla02de_status,
           END OF lty_data.

    DATA: lt_data TYPE TABLE OF lty_data,
          ls_data TYPE lty_data.

    SELECT req_id,                                         " Select and store in lt_data
           req_user,
           req_date,
           req_tcode,
           req_reason,
           req_status
      FROM zla02dt_req_ct
      INTO TABLE @lt_data
      WHERE req_id =  @me->mv_req_id.

    READ TABLE lt_data INTO ls_data INDEX 1.               " Read first row - single record table
    IF sy-subrc = 0.                                       " Assign values to screen fields
      zla02dt_req_ct-req_id     = ls_data-req_id.
      zla02dt_req_ct-req_user   = ls_data-req_user.
      zla02dt_req_ct-req_date   = ls_data-req_date.
      zla02dt_req_ct-req_tcode  = ls_data-req_tcode.
      zla02dt_req_ct-req_reason = ls_data-req_reason.
      zla02dt_req_ct-req_status = ls_data-req_status.
    ELSE.
      CLEAR zla02dt_req_ct.                                " No record found - clear screen structure
    ENDIF.

  ENDMETHOD.

  METHOD is_editable.                                          " Determine if request can be edited
    DATA lv_status TYPE zla02de_status.

    SELECT SINGLE req_status
      FROM zla02dt_req_ct
      INTO @lv_status
      WHERE req_id = @me->mv_req_id.

    IF sy-subrc = 0.
      rv_editable = xsdbool( lv_status = gc_status_pending ).  " Editable only when status = 'P'
    ELSE.
      rv_editable = abap_false.                                " Not editable (no record or invalid status)
    ENDIF.

  ENDMETHOD.

  METHOD lock_request.                                     " Attempt to lock request in DB
    DATA lv_user(20) TYPE c.
    rv_ok = abap_false.

    CALL FUNCTION 'ENQUEUE_EZLA02REQ'
      EXPORTING
        mode_zla02dt_req_ct = 'X'
        mandt               = sy-mandt
        req_id              = me->mv_req_id                " Using request ID saved in object
      EXCEPTIONS
        foreign_lock        = 1
        system_failure      = 2
        OTHERS              = 3.

    IF sy-subrc = 0.
      rv_ok = abap_true.                                   " Blocked successfully
    ELSE.
      lv_user = sy-msgv1.
      rv_ok = abap_false.                                  " Lock failed

      MESSAGE s008(zla02msg_req)                           " Resquest is locked by:
              WITH zla02dt_req_ct-req_id lv_user.          " Request ID

    ENDIF.

  ENDMETHOD.

  METHOD unlock_request.                                   " Release lock for the request
    CALL FUNCTION 'DEQUEUE_EZLA02REQ'
      EXPORTING
        req_id = me->mv_req_id.
  ENDMETHOD.

  METHOD update_request.

    DATA lv_new_status TYPE zla02de_status.

    lv_new_status = zla02dt_req_ct-req_status.             " Status coming from screen

    UPDATE zla02dt_req_ct
      SET req_status = @lv_new_status
      WHERE req_id  = @me->mv_req_id.

    IF sy-subrc = 0.
      MESSAGE s002(zla02msg_req).                          " Request updated successfully
    ELSE.
      MESSAGE e003(zla02msg_req).                          " Error updating request
    ENDIF.

  ENDMETHOD.

  METHOD create_request.                                   " Create new request

    DATA lv_req_id TYPE numc10.

    CALL FUNCTION 'NUMBER_GET_NEXT'                        " Creates unique ID (number range)
      EXPORTING
        nr_range_nr             = gc_nr_range_request
        object                  = gc_nr_object_request
      IMPORTING
        number                  = lv_req_id
      EXCEPTIONS
        interval_not_found      = 1
        number_range_not_intern = 2
        object_not_found        = 3
        quantity_is_0           = 4
        quantity_is_not_1       = 5
        interval_overflow       = 6
        buffer_overflow         = 7
        OTHERS                  = 8.

    IF sy-subrc <> 0.
      MESSAGE e004(zla02msg_req).                          " Error generating request ID
    ENDIF.

    zla02dt_req_ct-req_id   = lv_req_id.                   " Generated ID
    zla02dt_req_ct-req_date   = sy-datum.                  " Default date
    zla02dt_req_ct-req_status = gc_status_pending.         " Default status 'P'

    INSERT zla02dt_req_ct FROM zla02dt_req_ct.

    IF sy-subrc <> 0.                                      " Error creating the request
      MESSAGE e005(zla02msg_req).
    ENDIF.

    gv_mode = gc_mode_modify.
    MESSAGE s006(zla02msg_req) WITH zla02dt_req_ct-req_id. " Request successfully saved

  ENDMETHOD.

ENDCLASS.
