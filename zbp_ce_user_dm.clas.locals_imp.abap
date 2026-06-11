CLASS lcl_buffer DEFINITION.

  PUBLIC SECTION.
    CONSTANTS: created TYPE c LENGTH 1 VALUE 'C',
               updated TYPE c LENGTH 1 VALUE 'U',
               deleted TYPE c LENGTH 1 VALUE 'D'.

    TYPES: BEGIN OF ty_buffer.
             INCLUDE TYPE zce_user_dm AS data.
    TYPES:   flag TYPE c LENGTH 1,
           END OF ty_buffer.

    TYPES: BEGIN OF ty_buffer_update.
             INCLUDE TYPE zae_user_update_dm AS data.
    TYPES:   flag TYPE c LENGTH 1,
           END OF ty_buffer_update.


    TYPES: tt_master TYPE SORTED TABLE OF ty_buffer
       WITH UNIQUE KEY username.

    TYPES: tt_master_update TYPE SORTED TABLE OF ty_buffer_update
           WITH UNIQUE KEY username.

    CLASS-DATA mt_buffer_master TYPE tt_master.
    CLASS-DATA mt_buffer_master_update TYPE tt_master_update.
ENDCLASS.


CLASS lhc_zce_user_dm DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zce_user_dm RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zce_user_dm.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zce_user_dm.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zce_user_dm.

    METHODS read FOR READ
      IMPORTING keys FOR READ zce_user_dm RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zce_user_dm.

ENDCLASS.

CLASS lhc_zce_user_dm IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    LOOP AT entities INTO DATA(ls_entities).
      INSERT VALUE #( flag = lcl_buffer=>created
                      data-username  = ls_entities-%data-username
                      data-firstname = ls_entities-%data-firstname
                      data-lastname  = ls_entities-%data-lastname
                      data-fullname  = ls_entities-%data-fullname
                    ) INTO TABLE lcl_buffer=>mt_buffer_master.

      IF ls_entities-%cid IS NOT INITIAL.
        INSERT VALUE #( %cid     = ls_entities-%cid
                        username = ls_entities-username )
               INTO TABLE mapped-zce_user_dm.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(ls_entities).
      INSERT VALUE #( flag = lcl_buffer=>updated
                     data = VALUE #( username    = ls_entities-%data-username
                                     firstname   = ls_entities-%data-firstname
                                     firstname_x = COND #( WHEN ls_entities-%control-firstname = if_abap_behv=>mk-on THEN abap_true  ELSE abap_false )
                                     lastname    = ls_entities-%data-lastname
                                     lastname_x  = COND #( WHEN ls_entities-%control-lastname = if_abap_behv=>mk-on  THEN abap_true ELSE abap_false )
                                     fullname    = ls_entities-%data-fullname
                                     fullname_x  = COND #( WHEN ls_entities-%control-fullname = if_abap_behv=>mk-on  THEN abap_true  ELSE abap_false ) ) )
                                     INTO TABLE lcl_buffer=>mt_buffer_master_update.

      IF ls_entities-username IS NOT INITIAL.
        INSERT VALUE #( %cid     = ls_entities-username
                        username = ls_entities-username )
               INTO TABLE mapped-zce_user_dm.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(ls_entities).
      INSERT VALUE #( flag = lcl_buffer=>deleted data = VALUE #( username = ls_entities-username ) ) INTO TABLE lcl_buffer=>mt_buffer_master.

      IF ls_entities-username IS NOT INITIAL.
        INSERT VALUE #( %cid     = ls_entities-username
                        username = ls_entities-username )  INTO TABLE mapped-zce_user_dm.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zce_user_dm DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zce_user_dm IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
*   NO UTILIZAR COMMIT WORK DENTRO DE RAP!!!

*    DATA: lt_data_created TYPE STANDARD TABLE OF zd_user_dm,
*          lt_data_updated TYPE STANDARD TABLE OF zd_user_dm_update,
*          lt_data_deleted TYPE STANDARD TABLE OF zd_user_dm.

*    data(lt_data_created) = VALUE #( FOR <row> IN lcl_buffer=>mt_buffer_master
*                                WHERE ( flag = lcl_buffer=>created )
*                                ( <row>-data ) ).

*    IF NOT lt_data_created IS INITIAL.
    "LLAMAR BAPI
*    ENDIF.

*    lt_data_updated = VALUE #( FOR ls_update IN lcl_buffer=>mt_buffer_master_update
*                               WHERE ( flag = lcl_buffer=>updated )
*                               ( username    = <row_update>-data-username
*                                 firstname   = <row_update>-data-firstname
*                                 firstname_x = <row_update>-data-firstname_x
*                                 lastname    = <row_update>-data-lastname
*                                 lastname_x  = <row_update>-data-lastname_x
*                                 fullname    = <row_update>-data-fullname
*                                 fullname_x  = <row_update>-data-fullname_x ) ).

*    IF NOT lt_data_updated IS INITIAL.
    "LLAMAR BAPI
*    ENDIF.

*    lt_data_deleted = VALUE #( FOR <row> IN lcl_buffer=>mt_buffer_master
*                            WHERE ( flag = lcl_buffer=>deleted )
*                            ( <row>-data ) ).

*    IF NOT lt_data_deleted IS INITIAL.
    "LLAMAR BAPI
*    ENDIF.


    CLEAR: lcl_buffer=>mt_buffer_master,
           lcl_buffer=>mt_buffer_master_update.

  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
