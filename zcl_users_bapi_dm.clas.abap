CLASS zcl_users_bapi_dm DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_users_bapi_dm IMPLEMENTATION.

  METHOD if_rap_query_provider~select.

    DATA: lt_user            TYPE STANDARD TABLE OF zce_user_dm,
          lt_selection_range TYPE TABLE OF bapiussrge,
          lt_userlist        TYPE TABLE OF bapiusname,
          lt_return          TYPE TABLE OF bapiret2,
          ls_selection_range TYPE bapiussrge,
          ls_user            TYPE zce_user_dm,
          lv_rows            TYPE i.


    IF io_request->is_data_requested(  ).

      DATA(lv_skip) = io_request->get_paging( )->get_offset(  ).
      DATA(lv_top)  = io_request->get_paging( )->get_page_size(  ).

      TRY.
          DATA(lt_ranges) = io_request->get_filter( )->get_as_ranges( ).

          LOOP AT lt_ranges ASSIGNING FIELD-SYMBOL(<ls_ranges>).
            LOOP AT <ls_ranges>-range ASSIGNING FIELD-SYMBOL(<ls_range_range>).

              ls_selection_range-parameter = to_upper( <ls_ranges>-name ).
              ls_selection_range-sign      = <ls_range_range>-sign.

              IF lv_top = -1. "Detail List - One item
                ls_selection_range-option = <ls_range_range>-option.
                ls_selection_range-low    = <ls_range_range>-low.
              ELSE. "Main View - All items
                ls_selection_range-option = 'BT'.
                ls_selection_range-low    = <ls_range_range>-low.

                SEARCH sy-abcde FOR <ls_range_range>-low(1).
                DATA(lv_letter_pos) = sy-fdpos + 1.
                DATA(lv_letter) = sy-abcde+lv_letter_pos(1).

                ls_selection_range-high   = lv_letter.
              ENDIF.

              APPEND ls_selection_range TO lt_selection_range.
              CLEAR: ls_selection_range.
            ENDLOOP.
          ENDLOOP.

        CATCH cx_rap_query_filter_no_range.
      ENDTRY.

      IF lt_selection_range IS INITIAL.
        APPEND VALUE #( parameter = 'USERNAME'
                        sign      = 'I'
                        option    = 'CP'
                        low       = '*' ) TO lt_selection_range.
      ENDIF.

      CALL FUNCTION 'BAPI_USER_GETLIST'
        EXPORTING
          max_rows        = 0
          with_username   = space
        IMPORTING
          rows            = lv_rows
        TABLES
          selection_range = lt_selection_range
          userlist        = lt_userlist
          return          = lt_return.

      IF NOT line_exists( lt_return[ type = 'E' ] ).

        DATA(lv_from) = lv_skip + 1.
        DATA(lv_to)   = COND i( WHEN lv_top = -1 THEN lines( lt_userlist )  ELSE lv_skip + lv_top ).

        LOOP AT lt_userlist ASSIGNING FIELD-SYMBOL(<ls_userlist>) FROM lv_from TO lv_to.
          APPEND INITIAL LINE TO lt_user ASSIGNING FIELD-SYMBOL(<ls_user>).
          <ls_user>-username  = <ls_userlist>-username.
          <ls_user>-firstname = <ls_userlist>-firstname.
          <ls_user>-lastname  = <ls_userlist>-lastname.
          <ls_user>-fullname  = <ls_userlist>-fullname.
        ENDLOOP.
      ENDIF.
    ENDIF.

    io_response->set_total_number_of_records( lines( lt_user ) ).
    io_response->set_data( lt_user ).
  ENDMETHOD.

ENDCLASS.
