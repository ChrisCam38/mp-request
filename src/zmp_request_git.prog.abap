*&---------------------------------------------------------------------*
*& Modulpool ZLA02MP_REQ_CT
*&---------------------------------------------------------------------*
*& Transaction Authorization Request Program
*& Main dynpros: 0100 (Selection), 0200 (Processing)
*&---------------------------------------------------------------------*
PROGRAM zmp_request_git.

INCLUDE ZMP_REQUEST_TOP.
*INCLUDE zla02mp_req_ct_top.      " Global data
INCLUDE ZMP_REQUEST_CLS.
*INCLUDE zla02mp_req_ct_cls.      " Local class: Request business logic
INCLUDE ZMP_REQUEST_PBO.
*INCLUDE zla02mp_req_ct_pbo.      " PBO
INCLUDE ZMP_REQUEST_PAI.
*INCLUDE zla02mp_req_ct_pai.      " PAI
