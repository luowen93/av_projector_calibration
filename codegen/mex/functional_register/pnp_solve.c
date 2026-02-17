/*
 * pnp_solve.c
 *
 * Code generation for function 'pnp_solve'
 *
 */

/* Include files */
#include "pnp_solve.h"
#include "det.h"
#include "diag.h"
#include "eig.h"
#include "eml_mtimes_helper.h"
#include "find.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "ifWhileCond.h"
#include "mean.h"
#include "mtimes.h"
#include "norm.h"
#include "pinv.h"
#include "rand.h"
#include "repmat.h"
#include "rt_nonfinite.h"
#include "sqrt.h"
#include "sum.h"
#include "svd.h"
#include "mwmathutil.h"
#include <emmintrin.h>
#include <string.h>

/* Variable Definitions */
static emlrtRSInfo v_emlrtRSI = {
    44,       /* lineNo */
    "mpower", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\mpower.m" /* pathName
                                                                          */
};

static emlrtRSInfo mb_emlrtRSI = {
    14,          /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo nb_emlrtRSI = {
    52,          /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo ob_emlrtRSI = {
    111,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo pb_emlrtRSI = {
    131,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo qb_emlrtRSI = {
    139,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo rb_emlrtRSI = {
    142,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo sb_emlrtRSI = {
    194,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo tb_emlrtRSI = {
    196,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo ub_emlrtRSI = {
    198,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo vb_emlrtRSI = {
    200,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo wb_emlrtRSI = {
    202,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo xb_emlrtRSI = {
    207,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo yb_emlrtRSI = {
    214,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo ac_emlrtRSI = {
    222,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo bc_emlrtRSI = {
    223,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo cc_emlrtRSI = {
    229,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo dc_emlrtRSI = {
    231,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo ec_emlrtRSI = {
    239,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo fc_emlrtRSI = {
    244,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo gc_emlrtRSI = {
    245,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo hc_emlrtRSI = {
    246,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo ic_emlrtRSI = {
    247,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo jc_emlrtRSI = {
    249,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo mc_emlrtRSI = {
    41,    /* lineNo */
    "cat", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\cat.m" /* pathName
                                                                          */
};

static emlrtRSInfo nc_emlrtRSI = {
    65,         /* lineNo */
    "cat_impl", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\cat.m" /* pathName
                                                                          */
};

static emlrtRSInfo tg_emlrtRSI = {
    39,     /* lineNo */
    "find", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\elmat\\find.m" /* pathName
                                                                       */
};

static emlrtRTEInfo e_emlrtRTEI = {
    225,                   /* lineNo */
    27,                    /* colNo */
    "check_non_axis_size", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\cat.m" /* pName
                                                                          */
};

static emlrtECInfo e_emlrtECI = {
    -1,          /* nDims */
    219,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo f_emlrtECI = {
    -1,          /* nDims */
    250,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo g_emlrtECI = {
    1,           /* nDims */
    250,         /* lineNo */
    16,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo h_emlrtECI = {
    1,           /* nDims */
    249,         /* lineNo */
    20,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo i_emlrtECI = {
    -1,          /* nDims */
    247,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo j_emlrtECI = {
    -1,          /* nDims */
    246,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo k_emlrtECI = {
    -1,          /* nDims */
    245,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo l_emlrtECI = {
    1,           /* nDims */
    226,         /* lineNo */
    9,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo m_emlrtECI = {
    1,           /* nDims */
    225,         /* lineNo */
    9,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo n_emlrtECI = {
    1,           /* nDims */
    202,         /* lineNo */
    23,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo o_emlrtECI = {
    1,           /* nDims */
    198,         /* lineNo */
    23,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo p_emlrtECI = {
    1,           /* nDims */
    142,         /* lineNo */
    14,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtECInfo q_emlrtECI = {
    -1,          /* nDims */
    139,         /* lineNo */
    10,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtDCInfo emlrtDCI = {
    26,          /* lineNo */
    11,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    1          /* checkKind */
};

static emlrtBCInfo e_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    29,          /* lineNo */
    15,          /* colNo */
    "aMat",      /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo f_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    30,          /* lineNo */
    15,          /* colNo */
    "aMat",      /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo g_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    31,          /* lineNo */
    15,          /* colNo */
    "aMat",      /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo h_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    32,          /* lineNo */
    15,          /* colNo */
    "aMat",      /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo i_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    34,          /* lineNo */
    12,          /* colNo */
    "U",         /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo j_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    35,          /* lineNo */
    12,          /* colNo */
    "U",         /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo k_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    43,          /* lineNo */
    5,           /* colNo */
    "M",         /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo l_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    149,         /* lineNo */
    36,          /* colNo */
    "beta",      /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo m_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    128,         /* lineNo */
    39,          /* colNo */
    "beta",      /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo n_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    136,         /* lineNo */
    18,          /* colNo */
    "D",         /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtBCInfo o_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    136,         /* lineNo */
    20,          /* colNo */
    "D",         /* aName */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m", /* pName */
    0          /* checkKind */
};

static emlrtRTEInfo kb_emlrtRTEI = {
    14,          /* lineNo */
    33,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo lb_emlrtRTEI = {
    41,    /* lineNo */
    5,     /* colNo */
    "cat", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\cat.m" /* pName
                                                                          */
};

static emlrtRTEInfo mb_emlrtRTEI = {
    14,          /* lineNo */
    1,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo nb_emlrtRTEI = {
    26,          /* lineNo */
    1,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo ob_emlrtRTEI =
    {
        31,            /* lineNo */
        30,            /* colNo */
        "unsafeSxfun", /* fName */
        "C:\\Program "
        "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
        "internal\\unsafeSxfun.m" /* pName */
};

static emlrtRTEInfo pb_emlrtRTEI = {
    202,         /* lineNo */
    23,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo qb_emlrtRTEI = {
    209,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo rb_emlrtRTEI = {
    214,         /* lineNo */
    18,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo sb_emlrtRTEI = {
    216,         /* lineNo */
    7,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo tb_emlrtRTEI = {
    226,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo ub_emlrtRTEI = {
    229,         /* lineNo */
    15,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo vb_emlrtRTEI = {
    245,         /* lineNo */
    16,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo wb_emlrtRTEI = {
    246,         /* lineNo */
    16,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo xb_emlrtRTEI = {
    247,         /* lineNo */
    16,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo yb_emlrtRTEI = {
    249,         /* lineNo */
    20,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo ac_emlrtRTEI = {
    250,         /* lineNo */
    16,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo bc_emlrtRTEI = {
    194,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo cc_emlrtRTEI = {
    196,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo dc_emlrtRTEI = {
    198,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo ec_emlrtRTEI = {
    200,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo fc_emlrtRTEI = {
    202,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo gc_emlrtRTEI = {
    245,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo hc_emlrtRTEI = {
    250,         /* lineNo */
    4,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo ic_emlrtRTEI = {
    14,          /* lineNo */
    32,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo jc_emlrtRTEI = {
    14,          /* lineNo */
    9,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo kc_emlrtRTEI = {
    229,         /* lineNo */
    8,           /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo lc_emlrtRTEI = {
    229,         /* lineNo */
    10,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRTEInfo mc_emlrtRTEI = {
    39,     /* lineNo */
    10,     /* colNo */
    "find", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\elmat\\find.m" /* pName
                                                                       */
};

static emlrtRTEInfo ld_emlrtRTEI = {
    198,         /* lineNo */
    23,          /* colNo */
    "pnp_solve", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pName */
};

static emlrtRSInfo wi_emlrtRSI = {
    226,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

static emlrtRSInfo xi_emlrtRSI = {
    250,         /* lineNo */
    "pnp_solve", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\pnp_"
    "solve.m" /* pathName */
};

/* Function Declarations */
static void b_minus(real_T in1_data[], int32_T *in1_size,
                    const real_T in2_data[], const int32_T *in2_size);

static void binary_expand_op_2(const emlrtStack *sp, emxArray_real_T *in1,
                               const emxArray_real_T *in2,
                               const emxArray_real_T *in3);

static void binary_expand_op_3(const emlrtStack *sp, real_T in1[4], int32_T in2,
                               const emlrtRSInfo in3,
                               const emxArray_real_T *in4,
                               const emxArray_real_T *in5);

static void binary_expand_op_4(const emlrtStack *sp, emxArray_real_T *in1,
                               const emxArray_real_T *in2,
                               const emxArray_real_T *in3);

static void binary_expand_op_5(const emlrtStack *sp, emxArray_real_T *in1,
                               const emlrtRSInfo in2,
                               const emxArray_real_T *in4,
                               const emxArray_real_T *in5);

static void c_minus(const emlrtStack *sp, emxArray_real_T *in1,
                    const emxArray_real_T *in2, const emxArray_real_T *in3);

/* Function Definitions */
static void b_minus(real_T in1_data[], int32_T *in1_size,
                    const real_T in2_data[], const int32_T *in2_size)
{
  real_T b_in1_data[4];
  int32_T i;
  int32_T loop_ub;
  int32_T stride_0_0;
  int32_T stride_1_0;
  if (*in2_size == 1) {
    loop_ub = *in1_size;
  } else {
    loop_ub = *in2_size;
  }
  stride_0_0 = (*in1_size != 1);
  stride_1_0 = (*in2_size != 1);
  for (i = 0; i < loop_ub; i++) {
    b_in1_data[i] = in1_data[i * stride_0_0] - in2_data[i * stride_1_0];
  }
  *in1_size = loop_ub;
  if (loop_ub - 1 >= 0) {
    memcpy(&in1_data[0], &b_in1_data[0], (uint32_T)loop_ub * sizeof(real_T));
  }
}

static void binary_expand_op_2(const emlrtStack *sp, emxArray_real_T *in1,
                               const emxArray_real_T *in2,
                               const emxArray_real_T *in3)
{
  const real_T *in2_data;
  const real_T *in3_data;
  real_T *in1_data;
  int32_T i;
  int32_T i1;
  int32_T loop_ub;
  int32_T stride_0_0;
  int32_T stride_1_0;
  in3_data = in3->data;
  in2_data = in2->data;
  if (in3->size[0] == 1) {
    loop_ub = in2->size[1];
  } else {
    loop_ub = in3->size[0];
  }
  i = in1->size[0] * in1->size[1];
  in1->size[0] = loop_ub;
  in1->size[1] = 2;
  emxEnsureCapacity_real_T(sp, in1, i, &ac_emlrtRTEI);
  in1_data = in1->data;
  stride_0_0 = (in2->size[1] != 1);
  stride_1_0 = (in3->size[0] != 1);
  for (i = 0; i < 2; i++) {
    for (i1 = 0; i1 < loop_ub; i1++) {
      in1_data[i1 + in1->size[0] * i] =
          in2_data[i + 3 * (i1 * stride_0_0)] -
          in3_data[i1 * stride_1_0 + in3->size[0] * i];
    }
  }
}

static void binary_expand_op_3(const emlrtStack *sp, real_T in1[4], int32_T in2,
                               const emlrtRSInfo in3,
                               const emxArray_real_T *in4,
                               const emxArray_real_T *in5)
{
  emlrtStack st;
  emxArray_real_T *b_in4;
  const real_T *in4_data;
  const real_T *in5_data;
  real_T *b_in4_data;
  int32_T i;
  int32_T i1;
  int32_T loop_ub;
  int32_T stride_0_0;
  int32_T stride_1_0;
  st.prev = sp;
  st.tls = sp->tls;
  in5_data = in5->data;
  in4_data = in4->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  emxInit_real_T(sp, &b_in4, 2, &yb_emlrtRTEI);
  if (in5->size[0] == 1) {
    loop_ub = in4->size[1];
  } else {
    loop_ub = in5->size[0];
  }
  i = b_in4->size[0] * b_in4->size[1];
  b_in4->size[0] = loop_ub;
  b_in4->size[1] = 2;
  emxEnsureCapacity_real_T(sp, b_in4, i, &yb_emlrtRTEI);
  b_in4_data = b_in4->data;
  stride_0_0 = (in4->size[1] != 1);
  stride_1_0 = (in5->size[0] != 1);
  for (i = 0; i < 2; i++) {
    for (i1 = 0; i1 < loop_ub; i1++) {
      b_in4_data[i1 + b_in4->size[0] * i] =
          in4_data[i + 3 * (i1 * stride_0_0)] -
          in5_data[i1 * stride_1_0 + in5->size[0] * i];
    }
  }
  st.site = (emlrtRSInfo *)&in3;
  in1[in2] = c_norm(&st, b_in4);
  emxFree_real_T(sp, &b_in4);
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
}

static void binary_expand_op_4(const emlrtStack *sp, emxArray_real_T *in1,
                               const emxArray_real_T *in2,
                               const emxArray_real_T *in3)
{
  const real_T *in2_data;
  const real_T *in3_data;
  real_T *in1_data;
  int32_T aux_0_1;
  int32_T aux_1_1;
  int32_T i;
  int32_T loop_ub;
  int32_T stride_0_1;
  int32_T stride_1_1;
  in3_data = in3->data;
  in2_data = in2->data;
  i = in1->size[0] * in1->size[1];
  in1->size[0] = 3;
  emxEnsureCapacity_real_T(sp, in1, i, &tb_emlrtRTEI);
  if (in3->size[0] == 1) {
    loop_ub = in2->size[0];
  } else {
    loop_ub = in3->size[0];
  }
  i = in1->size[0] * in1->size[1];
  in1->size[1] = loop_ub;
  emxEnsureCapacity_real_T(sp, in1, i, &tb_emlrtRTEI);
  in1_data = in1->data;
  stride_0_1 = (in2->size[0] != 1);
  stride_1_1 = (in3->size[0] != 1);
  aux_0_1 = 0;
  aux_1_1 = 0;
  for (i = 0; i < loop_ub; i++) {
    in1_data[3 * i] = in2_data[aux_0_1] - in3_data[aux_1_1];
    in1_data[3 * i + 1] =
        in2_data[aux_0_1 + in2->size[0]] - in3_data[aux_1_1 + in3->size[0]];
    in1_data[3 * i + 2] = in2_data[aux_0_1 + in2->size[0] * 2] -
                          in3_data[aux_1_1 + in3->size[0] * 2];
    aux_1_1 += stride_1_1;
    aux_0_1 += stride_0_1;
  }
}

static void binary_expand_op_5(const emlrtStack *sp, emxArray_real_T *in1,
                               const emlrtRSInfo in2,
                               const emxArray_real_T *in4,
                               const emxArray_real_T *in5)
{
  emlrtStack st;
  emxArray_real_T *b_in4;
  emxArray_real_T *r;
  const real_T *in4_data;
  const real_T *in5_data;
  real_T *b_in4_data;
  real_T *r1;
  int32_T i;
  int32_T i1;
  int32_T loop_ub;
  int32_T stride_0_0;
  int32_T stride_1_0;
  st.prev = sp;
  st.tls = sp->tls;
  in5_data = in5->data;
  in4_data = in4->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  emxInit_real_T(sp, &b_in4, 2, &ld_emlrtRTEI);
  if (in5->size[0] == 1) {
    loop_ub = in4->size[0];
  } else {
    loop_ub = in5->size[0];
  }
  i = b_in4->size[0] * b_in4->size[1];
  b_in4->size[0] = loop_ub;
  b_in4->size[1] = 3;
  emxEnsureCapacity_real_T(sp, b_in4, i, &ld_emlrtRTEI);
  b_in4_data = b_in4->data;
  stride_0_0 = (in4->size[0] != 1);
  stride_1_0 = (in5->size[0] != 1);
  for (i = 0; i < 3; i++) {
    for (i1 = 0; i1 < loop_ub; i1++) {
      b_in4_data[i1 + b_in4->size[0] * i] =
          in4_data[i1 * stride_0_0 + in4->size[0] * i] -
          in5_data[i1 * stride_1_0 + in5->size[0] * i];
    }
  }
  emxInit_real_T(sp, &r, 2, &ob_emlrtRTEI);
  i = r->size[0] * r->size[1];
  r->size[0] = loop_ub;
  r->size[1] = 3;
  emxEnsureCapacity_real_T(sp, r, i, &ob_emlrtRTEI);
  r1 = r->data;
  loop_ub = b_in4->size[0] * 3;
  for (i = 0; i < loop_ub; i++) {
    real_T varargin_1;
    varargin_1 = b_in4_data[i];
    r1[i] = varargin_1 * varargin_1;
  }
  emxFree_real_T(sp, &b_in4);
  st.site = (emlrtRSInfo *)&in2;
  sum(&st, r, in1);
  emxFree_real_T(sp, &r);
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
}

static void c_minus(const emlrtStack *sp, emxArray_real_T *in1,
                    const emxArray_real_T *in2, const emxArray_real_T *in3)
{
  const real_T *in2_data;
  const real_T *in3_data;
  real_T *in1_data;
  int32_T i;
  int32_T i1;
  int32_T loop_ub;
  int32_T stride_0_0;
  int32_T stride_1_0;
  in3_data = in3->data;
  in2_data = in2->data;
  if (in3->size[0] == 1) {
    loop_ub = in2->size[0];
  } else {
    loop_ub = in3->size[0];
  }
  i = in1->size[0] * in1->size[1];
  in1->size[0] = loop_ub;
  in1->size[1] = 3;
  emxEnsureCapacity_real_T(sp, in1, i, &pb_emlrtRTEI);
  in1_data = in1->data;
  stride_0_0 = (in2->size[0] != 1);
  stride_1_0 = (in3->size[0] != 1);
  for (i = 0; i < 3; i++) {
    for (i1 = 0; i1 < loop_ub; i1++) {
      in1_data[i1 + in1->size[0] * i] =
          in2_data[i1 * stride_0_0 + in2->size[0] * i] -
          in3_data[i1 * stride_1_0 + in3->size[0] * i];
    }
  }
}

void pnp_solve(const emlrtStack *sp, const emxArray_real_T *X,
               const emxArray_real_T *U, real_T R[9], real_T t[3])
{
  static const real_T a[6] = {1.4142135623730951,
                              1.4142135623730951,
                              1.0,
                              1.4142135623730951,
                              1.0,
                              1.0};
  __m128d r;
  __m128d r1;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack st;
  emxArray_boolean_T *b_XcTemp;
  emxArray_int32_T *r6;
  emxArray_real_T *M;
  emxArray_real_T *Q;
  emxArray_real_T *XcDist;
  emxArray_real_T *XcMean;
  emxArray_real_T *XcTemp;
  emxArray_real_T *XwDist;
  emxArray_real_T *XwMean;
  emxArray_real_T *aMat;
  emxArray_real_T *a_tmp;
  emxArray_real_T *b;
  emxArray_real_T *b_Q;
  emxArray_real_T *c_y;
  emxArray_real_T *r4;
  emxArray_real_T *r5;
  emxArray_real_T *r7;
  emxArray_real_T *result;
  emxArray_real_T *varargin_1_tmp;
  emxArray_real_T *y;
  creal_T eigVecs[144];
  real_T DELTA[72];
  real_T V[48];
  real_T b_R[36];
  real_T Jr_data[24];
  real_T D_data[16];
  real_T a_data[16];
  real_T betaArr[16];
  real_T b_t[12];
  real_T B[6];
  real_T beta_data[4];
  real_T linCoeff[4];
  real_T qbar[3];
  const real_T *U_data;
  const real_T *X_data;
  real_T a1;
  real_T a2;
  real_T a3;
  real_T a4;
  real_T ui;
  real_T *M_data;
  real_T *XcMean_data;
  real_T *aMat_data;
  real_T *r8;
  real_T *varargin_1_tmp_data;
  int32_T D_size[2];
  int32_T Jr_size[2];
  int32_T tmp_size[2];
  int32_T y_size[2];
  int32_T b_i;
  int32_T b_result;
  int32_T i;
  int32_T ii;
  int32_T iii;
  int32_T input_sizes_tmp;
  int32_T k;
  int32_T loop_ub;
  int32_T loop_ub_tmp;
  int32_T n_tmp;
  int32_T scalarLB;
  int32_T vectorUB;
  int8_T input_sizes_idx_0;
  int8_T sizes_idx_0;
  boolean_T ii_size[2];
  boolean_T empty_non_axis_sizes;
  boolean_T *XcTemp_data;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  c_st.prev = &b_st;
  c_st.tls = b_st.tls;
  U_data = U->data;
  X_data = X->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  /*  Assume X is a nx3 matrix of coordinates */
  /*  Assume U is a nx2 matrix of coordinates */
  /*  Assume A is the upper right triangular matrix form of the intrinsic */
  /*  calibration */
  /*  Define the control points (basically a basis in the world coordsinate */
  /*  system */
  n_tmp = X->size[0];
  emxInit_real_T(sp, &result, 2, &ic_emlrtRTEI);
  st.site = &mb_emlrtRSI;
  emxInit_real_T(&st, &varargin_1_tmp, 2, &kb_emlrtRTEI);
  i = varargin_1_tmp->size[0] * varargin_1_tmp->size[1];
  varargin_1_tmp->size[0] = 3;
  varargin_1_tmp->size[1] = X->size[0];
  emxEnsureCapacity_real_T(&st, varargin_1_tmp, i, &kb_emlrtRTEI);
  varargin_1_tmp_data = varargin_1_tmp->data;
  for (i = 0; i < n_tmp; i++) {
    varargin_1_tmp_data[3 * i] = X_data[i];
    varargin_1_tmp_data[3 * i + 1] = X_data[i + X->size[0]];
    varargin_1_tmp_data[3 * i + 2] = X_data[i + X->size[0] * 2];
  }
  b_st.site = &mc_emlrtRSI;
  if (varargin_1_tmp->size[1] != 0) {
    b_result = X->size[0];
  } else if (X->size[0] != 0) {
    b_result = X->size[0];
  } else {
    b_result = 0;
  }
  c_st.site = &nc_emlrtRSI;
  if ((varargin_1_tmp->size[1] != b_result) && (varargin_1_tmp->size[1] != 0)) {
    emlrtErrorWithMessageIdR2018a(&c_st, &e_emlrtRTEI,
                                  "MATLAB:catenate:matrixDimensionMismatch",
                                  "MATLAB:catenate:matrixDimensionMismatch", 0);
  }
  if ((X->size[0] != b_result) && (X->size[0] != 0)) {
    emlrtErrorWithMessageIdR2018a(&c_st, &e_emlrtRTEI,
                                  "MATLAB:catenate:matrixDimensionMismatch",
                                  "MATLAB:catenate:matrixDimensionMismatch", 0);
  }
  empty_non_axis_sizes = (b_result == 0);
  if (empty_non_axis_sizes || (varargin_1_tmp->size[1] != 0)) {
    input_sizes_idx_0 = 3;
  } else {
    input_sizes_idx_0 = 0;
  }
  if (empty_non_axis_sizes || (X->size[0] != 0)) {
    sizes_idx_0 = 1;
  } else {
    sizes_idx_0 = 0;
  }
  i = result->size[0] * result->size[1];
  result->size[0] = input_sizes_idx_0 + sizes_idx_0;
  result->size[1] = b_result;
  emxEnsureCapacity_real_T(&b_st, result, i, &lb_emlrtRTEI);
  M_data = result->data;
  for (i = 0; i < b_result; i++) {
    loop_ub = input_sizes_idx_0;
    for (scalarLB = 0; scalarLB < loop_ub; scalarLB++) {
      M_data[scalarLB + result->size[0] * i] =
          varargin_1_tmp_data[scalarLB + input_sizes_idx_0 * i];
    }
    loop_ub = sizes_idx_0;
    for (scalarLB = 0; scalarLB < loop_ub; scalarLB++) {
      M_data[input_sizes_idx_0 + result->size[0] * i] = 1.0;
    }
  }
  emxInit_real_T(sp, &y, 2, &jc_emlrtRTEI);
  st.site = &mb_emlrtRSI;
  b_st.site = &oc_emlrtRSI;
  dynamic_size_checks(&b_st, result, result->size[0]);
  b_st.site = &gb_emlrtRSI;
  mtimes(&b_st, result, y);
  M_data = y->data;
  emxInit_real_T(sp, &aMat, 2, &mb_emlrtRTEI);
  loop_ub = y->size[1];
  i = aMat->size[0] * aMat->size[1];
  aMat->size[0] = y->size[1];
  aMat->size[1] = 4;
  emxEnsureCapacity_real_T(sp, aMat, i, &mb_emlrtRTEI);
  aMat_data = aMat->data;
  for (i = 0; i < 4; i++) {
    for (scalarLB = 0; scalarLB < loop_ub; scalarLB++) {
      aMat_data[scalarLB + aMat->size[0] * i] = M_data[i + 4 * scalarLB];
    }
  }
  emxFree_real_T(sp, &y);
  /*  X = [X'; ones(1,n)]; */
  /*  aMat = compute_alphas(X,Cw); % Get all the weights in the rows of a matrix
   */
  /*  gamma = A(1,2); */
  /*  Generating M matrix to solve for the camera control points */
  ui = 2.0 * (real_T)X->size[0];
  if (ui != (int32_T)ui) {
    emlrtIntegerCheckR2012b(ui, &emlrtDCI, (emlrtConstCTX)sp);
  }
  emxInit_real_T(sp, &M, 2, &nb_emlrtRTEI);
  i = M->size[0] * M->size[1];
  M->size[0] = (int32_T)ui;
  M->size[1] = 12;
  emxEnsureCapacity_real_T(sp, M, i, &nb_emlrtRTEI);
  M_data = M->data;
  loop_ub_tmp = (int32_T)ui * 12;
  for (i = 0; i < loop_ub_tmp; i++) {
    M_data[i] = 0.0;
  }
  /*  Allocate the matrix */
  for (b_i = 0; b_i < n_tmp; b_i++) {
    real_T vi;
    uint32_T u;
    if (b_i + 1 > loop_ub) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, loop_ub, &e_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    a1 = aMat_data[b_i];
    if (b_i + 1 > loop_ub) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, loop_ub, &f_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    a2 = aMat_data[b_i + aMat->size[0]];
    if (b_i + 1 > loop_ub) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, loop_ub, &g_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    a3 = aMat_data[b_i + aMat->size[0] * 2];
    if (b_i + 1 > loop_ub) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, loop_ub, &h_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    a4 = aMat_data[b_i + aMat->size[0] * 3];
    if (b_i + 1 > U->size[0]) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, U->size[0], &i_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    ui = U_data[b_i];
    if (b_i + 1 > U->size[0]) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, U->size[0], &j_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    vi = U_data[b_i + U->size[0]];
    /*  temp rows to be concatenated in the M matrix */
    /*    tRows = [a1*fu, a1*gamma, a1*(u0-ui), a2*fu, a2*gamma, a2*(u0-ui),
     * a3*fu, a3*gamma, a3*(u0-ui), a4*fu, a4*gamma, a4*(u0-ui); */
    /*      0, a1*fv, a1*(v0-vi), 0, a2*fv, a2*(v0-vi), 0, a3*fv, a3*(v0-vi), 0,
     * a4*fv, a4*(v0-vi)]; */
    u = ((uint32_T)(b_i + 1) << 1) - 1U;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u - 1] = a1;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0]) - 1] = 0.0;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 2) - 1] = a1 * (0.0 - ui);
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 3) - 1] = a2;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 4) - 1] = 0.0;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 5) - 1] = a2 * (0.0 - ui);
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 6) - 1] = a3;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 7) - 1] = 0.0;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 8) - 1] = a3 * (0.0 - ui);
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 9) - 1] = a4;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 10) - 1] = 0.0;
    if (((int32_T)u < 1) || ((int32_T)u > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)u, 1, M->size[0], &k_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    M_data[((int32_T)u + M->size[0] * 11) - 1] = a4 * (0.0 - ui);
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u] = 0.0;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0]] = a1;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 2] = a1 * (0.0 - vi);
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 3] = 0.0;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 4] = a2;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 5] = a2 * (0.0 - vi);
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 6] = 0.0;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 7] = a3;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 8] = a3 * (0.0 - vi);
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 9] = 0.0;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 10] = a4;
    if (((int32_T)(u + 1U) < 1) || ((int32_T)(u + 1U) > M->size[0])) {
      emlrtDynamicBoundsCheckR2012b((int32_T)(u + 1U), 1, M->size[0],
                                    &k_emlrtBCI, (emlrtConstCTX)sp);
    }
    M_data[(int32_T)u + M->size[0] * 11] = a4 * (0.0 - vi);
    if (*emlrtBreakCheckR2012bFlagVar != 0) {
      emlrtBreakCheckR2012b((emlrtConstCTX)sp);
    }
  }
  creal_T eigVals[144];
  real_T b_y[144];
  /*  Null space has less information than the full SVD but is not necessary to
   */
  /*  solve the system */
  /*  km = null(M) % This should work, but probably numerical issues make it */
  /*  infeasible */
  st.site = &nb_emlrtRSI;
  b_st.site = &oc_emlrtRSI;
  b_st.site = &gb_emlrtRSI;
  b_mtimes(M, M, b_y);
  emxFree_real_T(&st, &M);
  st.site = &nb_emlrtRSI;
  eig(&st, b_y, eigVecs, eigVals);
  /*  Get the first 4 */
  /*  Finds the 4 right singular vectors (best approximation) */
  /*  Calculates on the first, first two, first three, then all */
  /*  Computing the best linear combination */
  /*  Take alpha bar out corresponding to Xbar */
  /*  For nullity = 3 */
  /*  numv = 2; */
  /*  Collect the 4 sub vectors in 4 different eigenvectors into columns and */
  /*  stacks */
  for (b_i = 0; b_i < 4; b_i++) {
    /*  Take the vectors */
    V[12 * b_i] = eigVecs[12 * b_i].re;
    loop_ub = 12 * b_i + 3;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 6;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 9;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 1;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 4;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 7;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 10;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 2;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 5;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 8;
    V[loop_ub] = eigVecs[loop_ub].re;
    loop_ub = 12 * b_i + 11;
    V[loop_ub] = eigVecs[loop_ub].re;
    /*  Store the vectors into the array */
    if (*emlrtBreakCheckR2012bFlagVar != 0) {
      emlrtBreakCheckR2012b((emlrtConstCTX)sp);
    }
  }
  __m128d r2;
  __m128d r3;
  /*  Get the values for the constraint matrix */
  r = _mm_loadu_pd(&a[0]);
  _mm_storeu_pd(&B[0], _mm_mul_pd(r, r));
  r = _mm_loadu_pd(&a[2]);
  _mm_storeu_pd(&B[2], _mm_mul_pd(r, r));
  r = _mm_loadu_pd(&a[4]);
  _mm_storeu_pd(&B[4], _mm_mul_pd(r, r));
  /*  Construct the basis difference vectors */
  /*  DELTA = zeros(6,3,numv); % Get the size of Delta array */
  /*  columns contain numv number of difference vectors */
  /*  for i=1:6 */
  /*  We are constructing thedelta array upwards */
  r = _mm_loadu_pd(&V[0]);
  r1 = _mm_loadu_pd(&V[3]);
  _mm_storeu_pd(&DELTA[0], _mm_sub_pd(r, r1));
  r2 = _mm_loadu_pd(&V[6]);
  _mm_storeu_pd(&DELTA[12], _mm_sub_pd(r, r2));
  r3 = _mm_loadu_pd(&V[9]);
  _mm_storeu_pd(&DELTA[24], _mm_sub_pd(r, r3));
  _mm_storeu_pd(&DELTA[36], _mm_sub_pd(r1, r2));
  _mm_storeu_pd(&DELTA[48], _mm_sub_pd(r1, r3));
  _mm_storeu_pd(&DELTA[60], _mm_sub_pd(r2, r3));
  DELTA[2] = V[2] - V[5];
  DELTA[14] = V[2] - V[8];
  DELTA[26] = V[2] - V[11];
  DELTA[38] = V[5] - V[8];
  DELTA[50] = V[5] - V[11];
  DELTA[62] = V[8] - V[11];
  /*  We are constructing thedelta array upwards */
  r = _mm_loadu_pd(&V[12]);
  r1 = _mm_loadu_pd(&V[15]);
  _mm_storeu_pd(&DELTA[3], _mm_sub_pd(r, r1));
  r2 = _mm_loadu_pd(&V[18]);
  _mm_storeu_pd(&DELTA[15], _mm_sub_pd(r, r2));
  r3 = _mm_loadu_pd(&V[21]);
  _mm_storeu_pd(&DELTA[27], _mm_sub_pd(r, r3));
  _mm_storeu_pd(&DELTA[39], _mm_sub_pd(r1, r2));
  _mm_storeu_pd(&DELTA[51], _mm_sub_pd(r1, r3));
  _mm_storeu_pd(&DELTA[63], _mm_sub_pd(r2, r3));
  DELTA[5] = V[14] - V[17];
  DELTA[17] = V[14] - V[20];
  DELTA[29] = V[14] - V[23];
  DELTA[41] = V[17] - V[20];
  DELTA[53] = V[17] - V[23];
  DELTA[65] = V[20] - V[23];
  /*  We are constructing thedelta array upwards */
  r = _mm_loadu_pd(&V[24]);
  r1 = _mm_loadu_pd(&V[27]);
  _mm_storeu_pd(&DELTA[6], _mm_sub_pd(r, r1));
  r2 = _mm_loadu_pd(&V[30]);
  _mm_storeu_pd(&DELTA[18], _mm_sub_pd(r, r2));
  r3 = _mm_loadu_pd(&V[33]);
  _mm_storeu_pd(&DELTA[30], _mm_sub_pd(r, r3));
  _mm_storeu_pd(&DELTA[42], _mm_sub_pd(r1, r2));
  _mm_storeu_pd(&DELTA[54], _mm_sub_pd(r1, r3));
  _mm_storeu_pd(&DELTA[66], _mm_sub_pd(r2, r3));
  DELTA[8] = V[26] - V[29];
  DELTA[20] = V[26] - V[32];
  DELTA[32] = V[26] - V[35];
  DELTA[44] = V[29] - V[32];
  DELTA[56] = V[29] - V[35];
  DELTA[68] = V[32] - V[35];
  /*  We are constructing thedelta array upwards */
  r = _mm_loadu_pd(&V[36]);
  r1 = _mm_loadu_pd(&V[39]);
  _mm_storeu_pd(&DELTA[9], _mm_sub_pd(r, r1));
  r2 = _mm_loadu_pd(&V[42]);
  _mm_storeu_pd(&DELTA[21], _mm_sub_pd(r, r2));
  r3 = _mm_loadu_pd(&V[45]);
  _mm_storeu_pd(&DELTA[33], _mm_sub_pd(r, r3));
  _mm_storeu_pd(&DELTA[45], _mm_sub_pd(r1, r2));
  _mm_storeu_pd(&DELTA[57], _mm_sub_pd(r1, r3));
  _mm_storeu_pd(&DELTA[69], _mm_sub_pd(r2, r3));
  DELTA[11] = V[38] - V[41];
  DELTA[23] = V[38] - V[44];
  DELTA[35] = V[38] - V[47];
  DELTA[47] = V[41] - V[44];
  DELTA[59] = V[41] - V[47];
  DELTA[71] = V[44] - V[47];
  memset(&betaArr[0], 0, 16U * sizeof(real_T));
  Jr_size[0] = 6;
  for (iii = 0; iii < 4; iii++) {
    st.site = &ob_emlrtRSI;
    b_result = b_rand(&st, (real_T)iii + 1.0, beta_data);
    scalarLB = (b_result / 2) << 1;
    vectorUB = scalarLB - 2;
    for (i = 0; i <= vectorUB; i += 2) {
      r = _mm_loadu_pd(&beta_data[i]);
      _mm_storeu_pd(&beta_data[i], _mm_add_pd(r, _mm_set1_pd(1.0)));
    }
    for (i = scalarLB; i < b_result; i++) {
      beta_data[i]++;
    }
    /*  Randomly generate beta 0s */
    loop_ub_tmp = (iii + 1) * (iii + 1);
    Jr_size[1] = iii + 1;
    input_sizes_tmp = iii + 1;
    for (ii = 0; ii < 100; ii++) {
      real_T b_r[6];
      D_size[0] = iii + 1;
      D_size[1] = iii + 1;
      memset(&D_data[0], 0, (uint32_T)loop_ub_tmp * sizeof(real_T));
      /*  Square derivative multiplier */
      for (b_i = 0; b_i < 6; b_i++) {
        /*  Calculate the residual of squared norms */
        /*  Calculation for R was flawed */
        /*  Tag on some zeros to the matrix dependent on numv */
        /*  Calculates norm(sum(bi*deltai)) to "n" dependent */
        linCoeff[0] = 0.0;
        linCoeff[1] = 0.0;
        linCoeff[2] = 0.0;
        linCoeff[3] = 0.0;
        /*  Take the values of beta to calculate the linear combination */
        for (loop_ub = 0; loop_ub <= iii; loop_ub++) {
          if (loop_ub + 1 > b_result) {
            emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, b_result, &m_emlrtBCI,
                                          (emlrtConstCTX)sp);
          }
          linCoeff[loop_ub] = beta_data[loop_ub];
          /*  Get the new beta values */
          if (*emlrtBreakCheckR2012bFlagVar != 0) {
            emlrtBreakCheckR2012b((emlrtConstCTX)sp);
          }
        }
        st.site = &pb_emlrtRSI;
        ui = linCoeff[0];
        a1 = linCoeff[1];
        a2 = linCoeff[2];
        a3 = linCoeff[3];
        scalarLB = 12 * b_i;
        r = _mm_loadu_pd(&DELTA[scalarLB]);
        r = _mm_mul_pd(r, _mm_set1_pd(ui));
        r1 = _mm_loadu_pd(&DELTA[scalarLB + 3]);
        r1 = _mm_mul_pd(r1, _mm_set1_pd(a1));
        r = _mm_add_pd(r, r1);
        r1 = _mm_loadu_pd(&DELTA[scalarLB + 6]);
        r1 = _mm_mul_pd(r1, _mm_set1_pd(a2));
        r = _mm_add_pd(r, r1);
        r1 = _mm_loadu_pd(&DELTA[scalarLB + 9]);
        r1 = _mm_mul_pd(r1, _mm_set1_pd(a3));
        r = _mm_add_pd(r, r1);
        _mm_storeu_pd(&qbar[0], r);
        scalarLB = 2 + 12 * b_i;
        qbar[2] = ((DELTA[scalarLB] * ui + DELTA[scalarLB + 3] * a1) +
                   DELTA[scalarLB + 6] * a2) +
                  DELTA[scalarLB + 9] * a3;
        a1 = b_norm(qbar);
        b_st.site = &v_emlrtRSI;
        b_r[b_i] = a1 * a1 - B[b_i];
        /*  Construct the Jacobian of the residuals */
        /*  Derivative is linear therefore beta'*D = Jr(i,:) */
        for (loop_ub = 0; loop_ub <= iii; loop_ub++) {
          i = 3 * loop_ub + 12 * b_i;
          for (k = 0; k <= iii; k++) {
            scalarLB = 3 * k + 12 * b_i;
            if (loop_ub + 1 > iii + 1) {
              emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, iii + 1,
                                            &n_emlrtBCI, (emlrtConstCTX)sp);
            }
            if (k + 1 > iii + 1) {
              emlrtDynamicBoundsCheckR2012b(k + 1, 1, iii + 1, &o_emlrtBCI,
                                            (emlrtConstCTX)sp);
            }
            D_data[loop_ub + (iii + 1) * k] =
                (2.0 * DELTA[i] * DELTA[scalarLB] +
                 2.0 * DELTA[i + 1] * DELTA[scalarLB + 1]) +
                2.0 * DELTA[i + 2] * DELTA[scalarLB + 2];
            /*  Computing dot productse */
            if (*emlrtBreakCheckR2012bFlagVar != 0) {
              emlrtBreakCheckR2012b((emlrtConstCTX)sp);
            }
          }
          if (*emlrtBreakCheckR2012bFlagVar != 0) {
            emlrtBreakCheckR2012b((emlrtConstCTX)sp);
          }
        }
        st.site = &qb_emlrtRSI;
        b_st.site = &oc_emlrtRSI;
        b_dynamic_size_checks(&b_st, b_result, D_size, b_result, iii + 1);
        b_st.site = &gb_emlrtRSI;
        c_mtimes(beta_data, b_result, D_data, D_size, linCoeff, tmp_size);
        y_size[0] = 1;
        y_size[1] = iii + 1;
        emlrtSubAssignSizeCheckR2012b(&y_size[0], 2, &tmp_size[0], 2,
                                      &q_emlrtECI, (emlrtCTX)sp);
        for (i = 0; i < input_sizes_tmp; i++) {
          Jr_data[b_i + 6 * i] = linCoeff[i];
        }
        /*  The transpose of D is the same as D because of symmetry of
         * quadratics */
        if (*emlrtBreakCheckR2012bFlagVar != 0) {
          emlrtBreakCheckR2012b((emlrtConstCTX)sp);
        }
      }
      real_T y_data[24];
      st.site = &rb_emlrtRSI;
      b_st.site = &gb_emlrtRSI;
      d_mtimes(Jr_data, Jr_size, Jr_data, Jr_size, D_data, D_size);
      st.site = &rb_emlrtRSI;
      b_st.site = &rb_emlrtRSI;
      pinv(&b_st, D_data, D_size, a_data, tmp_size);
      b_st.site = &oc_emlrtRSI;
      c_dynamic_size_checks(&b_st, tmp_size, tmp_size[1], iii + 1);
      b_st.site = &gb_emlrtRSI;
      e_mtimes(a_data, tmp_size, Jr_data, y_data, y_size);
      st.site = &rb_emlrtRSI;
      b_st.site = &gb_emlrtRSI;
      loop_ub = f_mtimes(y_data, y_size, b_r, linCoeff);
      if ((b_result != loop_ub) && ((b_result != 1) && (loop_ub != 1))) {
        emlrtDimSizeImpxCheckR2021b(b_result, loop_ub, &p_emlrtECI,
                                    (emlrtConstCTX)sp);
      }
      if (b_result == loop_ub) {
        scalarLB = (b_result / 2) << 1;
        vectorUB = scalarLB - 2;
        for (i = 0; i <= vectorUB; i += 2) {
          r = _mm_loadu_pd(&beta_data[i]);
          r1 = _mm_loadu_pd(&linCoeff[i]);
          _mm_storeu_pd(&beta_data[i], _mm_sub_pd(r, r1));
        }
        for (i = scalarLB; i < b_result; i++) {
          beta_data[i] -= linCoeff[i];
        }
      } else {
        b_minus(beta_data, &b_result, linCoeff, &loop_ub);
      }
      /*  Iterate */
      if (*emlrtBreakCheckR2012bFlagVar != 0) {
        emlrtBreakCheckR2012b((emlrtConstCTX)sp);
      }
    }
    for (loop_ub = 0; loop_ub <= iii; loop_ub++) {
      if (loop_ub + 1 > b_result) {
        emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, b_result, &l_emlrtBCI,
                                      (emlrtConstCTX)sp);
      }
      betaArr[loop_ub + (iii << 2)] = beta_data[loop_ub];
      if (*emlrtBreakCheckR2012bFlagVar != 0) {
        emlrtBreakCheckR2012b((emlrtConstCTX)sp);
      }
    }
    if (*emlrtBreakCheckR2012bFlagVar != 0) {
      emlrtBreakCheckR2012b((emlrtConstCTX)sp);
    }
  }
  /*  betaArr has the columns of beta */
  /*  We can create a column matrix of vectors that describe all the feasible */
  /*  solutions */
  /*  fprintf('Least squares solutions to the set of vectors') */
  /*  Column stores the solution for N=i */
  for (b_i = 0; b_i < 4; b_i++) {
    i = b_i << 2;
    ui = betaArr[i];
    a1 = betaArr[i + 1];
    a2 = betaArr[i + 2];
    a3 = betaArr[i + 3];
    for (i = 0; i < 12; i++) {
      V[i + 12 * b_i] =
          (((eigVecs[i].re * ui - eigVecs[i].im * 0.0) +
            (eigVecs[i + 12].re * a1 - eigVecs[i + 12].im * 0.0)) +
           (eigVecs[i + 24].re * a2 - eigVecs[i + 24].im * 0.0)) +
          (eigVecs[i + 36].re * a3 - eigVecs[i + 36].im * 0.0);
    }
    if (*emlrtBreakCheckR2012bFlagVar != 0) {
      emlrtBreakCheckR2012b((emlrtConstCTX)sp);
    }
  }
  /*  figure(1) */
  /*  loglog(rArr) */
  /*  legend('N=1','N=2','N=3','N=4'); */
  /*  ylabel('Squared error'); */
  /*  xlabel('Iteration') */
  /*  grid on */
  /*  Computing 4 combinations of the R,t transform matrix */
  /*  Compute all the camera points using each of the matrices */
  input_sizes_tmp = X->size[0] * 3;
  ii_size[1] = true;
  if (varargin_1_tmp->size[1] != 0) {
    b_result = X->size[0];
  } else if (X->size[0] != 0) {
    b_result = X->size[0];
  } else {
    b_result = 0;
  }
  empty_non_axis_sizes = (b_result == 0);
  if (empty_non_axis_sizes || (varargin_1_tmp->size[1] != 0)) {
    input_sizes_idx_0 = 3;
  } else {
    input_sizes_idx_0 = 0;
  }
  if (empty_non_axis_sizes || (X->size[0] != 0)) {
    sizes_idx_0 = 1;
  } else {
    sizes_idx_0 = 0;
  }
  k = sizes_idx_0;
  emxInit_real_T(sp, &XcTemp, 2, &bc_emlrtRTEI);
  emxInit_real_T(sp, &XcMean, 2, &cc_emlrtRTEI);
  emxInit_real_T(sp, &XcDist, 1, &dc_emlrtRTEI);
  emxInit_real_T(sp, &XwMean, 2, &ec_emlrtRTEI);
  emxInit_real_T(sp, &XwDist, 1, &fc_emlrtRTEI);
  emxInit_real_T(sp, &Q, 2, &tb_emlrtRTEI);
  emxInit_real_T(sp, &r4, 2, &gc_emlrtRTEI);
  emxInit_real_T(sp, &r5, 2, &hc_emlrtRTEI);
  emxInit_real_T(sp, &c_y, 2, &kc_emlrtRTEI);
  emxInit_real_T(sp, &b, 2, &lc_emlrtRTEI);
  emxInit_real_T(sp, &a_tmp, 2, &pb_emlrtRTEI);
  emxInit_int32_T(sp, &r6, &mc_emlrtRTEI);
  emxInit_real_T(sp, &r7, 2, &ob_emlrtRTEI);
  emxInit_boolean_T(sp, &b_XcTemp, &rb_emlrtRTEI);
  emxInit_real_T(sp, &b_Q, 2, &yb_emlrtRTEI);
  for (b_i = 0; b_i < 4; b_i++) {
    real_T Cc[12];
    real_T b_a[12];
    real_T S[9];
    real_T b_u[9];
    real_T s[9];
    real_T v[9];
    real_T dv[3];
    real_T n[2];
    /*  Temporary coordinate system */
    /*  Takes the basis vectors and stores into rows of Cc */
    Cc[0] = V[12 * b_i];
    Cc[1] = V[12 * b_i + 3];
    Cc[2] = V[12 * b_i + 6];
    Cc[3] = V[12 * b_i + 9];
    Cc[4] = V[12 * b_i + 1];
    Cc[5] = V[12 * b_i + 4];
    Cc[6] = V[12 * b_i + 7];
    Cc[7] = V[12 * b_i + 10];
    Cc[8] = V[12 * b_i + 2];
    Cc[9] = V[12 * b_i + 5];
    Cc[10] = V[12 * b_i + 8];
    Cc[11] = V[12 * b_i + 11];
    /*  Calculate the unscaled camera coordinates */
    st.site = &sb_emlrtRSI;
    b_st.site = &gb_emlrtRSI;
    g_mtimes(&b_st, aMat, Cc, XcTemp);
    M_data = XcTemp->data;
    /*  Calcualtes t he unscaled camera coordinates */
    st.site = &tb_emlrtRSI;
    mean(&st, XcTemp, dv);
    n[0] = n_tmp;
    n[1] = 1.0;
    st.site = &tb_emlrtRSI;
    repmat(&st, dv, n, XcMean);
    XcMean_data = XcMean->data;
    /*  Compute the norms of camera points relative to the centroid */
    if ((XcTemp->size[0] != XcMean->size[0]) &&
        ((XcTemp->size[0] != 1) && (XcMean->size[0] != 1))) {
      emlrtDimSizeImpxCheckR2021b(XcTemp->size[0], XcMean->size[0], &o_emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    if (XcTemp->size[0] == XcMean->size[0]) {
      i = r7->size[0] * r7->size[1];
      r7->size[0] = XcTemp->size[0];
      r7->size[1] = 3;
      emxEnsureCapacity_real_T(sp, r7, i, &ob_emlrtRTEI);
      r8 = r7->data;
      loop_ub_tmp = XcTemp->size[0] * 3;
      for (i = 0; i < loop_ub_tmp; i++) {
        a1 = M_data[i] - XcMean_data[i];
        r8[i] = a1 * a1;
      }
      st.site = &ub_emlrtRSI;
      sum(&st, r7, XcDist);
    } else {
      st.site = &ub_emlrtRSI;
      binary_expand_op_5(&st, XcDist, ub_emlrtRSI, XcTemp, XcMean);
    }
    st.site = &ub_emlrtRSI;
    b_sqrt(&st, XcDist);
    st.site = &vb_emlrtRSI;
    mean(&st, X, dv);
    n[0] = n_tmp;
    n[1] = 1.0;
    st.site = &vb_emlrtRSI;
    repmat(&st, dv, n, XwMean);
    M_data = XwMean->data;
    /*  Compute the norms of the world points relative to the centroid */
    if ((n_tmp != XwMean->size[0]) &&
        ((n_tmp != 1) && (XwMean->size[0] != 1))) {
      emlrtDimSizeImpxCheckR2021b(n_tmp, XwMean->size[0], &n_emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    if (X->size[0] == XwMean->size[0]) {
      i = a_tmp->size[0] * a_tmp->size[1];
      a_tmp->size[0] = n_tmp;
      a_tmp->size[1] = 3;
      emxEnsureCapacity_real_T(sp, a_tmp, i, &pb_emlrtRTEI);
      aMat_data = a_tmp->data;
      scalarLB = (input_sizes_tmp / 2) << 1;
      vectorUB = scalarLB - 2;
      for (i = 0; i <= vectorUB; i += 2) {
        r = _mm_loadu_pd(&M_data[i]);
        _mm_storeu_pd(&aMat_data[i], _mm_sub_pd(_mm_loadu_pd(&X_data[i]), r));
      }
      for (i = scalarLB; i < input_sizes_tmp; i++) {
        aMat_data[i] = X_data[i] - M_data[i];
      }
    } else {
      st.site = &wb_emlrtRSI;
      c_minus(&st, a_tmp, X, XwMean);
      aMat_data = a_tmp->data;
    }
    i = r7->size[0] * r7->size[1];
    r7->size[0] = a_tmp->size[0];
    r7->size[1] = 3;
    emxEnsureCapacity_real_T(sp, r7, i, &ob_emlrtRTEI);
    r8 = r7->data;
    loop_ub_tmp = a_tmp->size[0] * 3;
    for (i = 0; i < loop_ub_tmp; i++) {
      a1 = aMat_data[i];
      r8[i] = a1 * a1;
    }
    st.site = &wb_emlrtRSI;
    sum(&st, r7, XwDist);
    st.site = &wb_emlrtRSI;
    b_sqrt(&st, XwDist);
    /*  Compute lambda such that norm(lamda*Xc) = norm(Xw) in a least squares */
    /*  sense */
    st.site = &xb_emlrtRSI;
    b_st.site = &oc_emlrtRSI;
    d_dynamic_size_checks(&b_st, XcDist, XwDist, XcDist->size[0],
                          XwDist->size[0]);
    st.site = &xb_emlrtRSI;
    b_st.site = &oc_emlrtRSI;
    d_dynamic_size_checks(&b_st, XcDist, XcDist, XcDist->size[0],
                          XcDist->size[0]);
    a1 = h_mtimes(XcDist, XwDist) / h_mtimes(XcDist, XcDist);
    loop_ub = XcTemp->size[0] * 3;
    i = XcTemp->size[0] * XcTemp->size[1];
    XcTemp->size[1] = 3;
    emxEnsureCapacity_real_T(sp, XcTemp, i, &qb_emlrtRTEI);
    M_data = XcTemp->data;
    scalarLB = (loop_ub / 2) << 1;
    vectorUB = scalarLB - 2;
    for (i = 0; i <= vectorUB; i += 2) {
      r = _mm_loadu_pd(&M_data[i]);
      _mm_storeu_pd(&M_data[i], _mm_mul_pd(r, _mm_set1_pd(a1)));
    }
    for (i = scalarLB; i < loop_ub; i++) {
      M_data[i] *= a1;
    }
    /*  Scale by the best fit lambda factor */
    /*      mean(lambda*XcDist-XwDist) % Check the results */
    /*  Reverse direction is z is negative (basis error due to squared */
    /*      % quadratics) */
    st.site = &yb_emlrtRSI;
    loop_ub = XcTemp->size[0];
    i = b_XcTemp->size[0];
    b_XcTemp->size[0] = XcTemp->size[0];
    emxEnsureCapacity_boolean_T(&st, b_XcTemp, i, &rb_emlrtRTEI);
    XcTemp_data = b_XcTemp->data;
    for (i = 0; i < loop_ub; i++) {
      XcTemp_data[i] = (M_data[i + XcTemp->size[0] * 2] < 0.0);
    }
    b_st.site = &tg_emlrtRSI;
    eml_find(&b_st, b_XcTemp, r6);
    ii_size[0] = (r6->size[0] > 0);
    if (ifWhileCond(ii_size)) {
      loop_ub = XcTemp->size[0] * 3;
      i = XcTemp->size[0] * XcTemp->size[1];
      XcTemp->size[1] = 3;
      emxEnsureCapacity_real_T(sp, XcTemp, i, &sb_emlrtRTEI);
      M_data = XcTemp->data;
      scalarLB = (loop_ub / 2) << 1;
      vectorUB = scalarLB - 2;
      for (i = 0; i <= vectorUB; i += 2) {
        r = _mm_loadu_pd(&M_data[i]);
        _mm_storeu_pd(&M_data[i], _mm_mul_pd(r, _mm_set1_pd(-1.0)));
      }
      for (i = scalarLB; i < loop_ub; i++) {
        M_data[i] = -M_data[i];
      }
      /*  Reverse the direction */
    }
    y_size[0] = n_tmp;
    y_size[1] = 3;
    emlrtSubAssignSizeCheckR2012b(&y_size[0], 2, &XcTemp->size[0], 2,
                                  &e_emlrtECI, (emlrtCTX)sp);
    /*  Scale and store the value */
    /*  Compute the rotation and tranlation and store into the matrices */
    st.site = &ac_emlrtRSI;
    mean(&st, X, dv);
    st.site = &bc_emlrtRSI;
    mean(&st, XcTemp, qbar);
    if ((n_tmp != XwMean->size[0]) &&
        ((n_tmp != 1) && (XwMean->size[0] != 1))) {
      emlrtDimSizeImpxCheckR2021b(n_tmp, XwMean->size[0], &m_emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    loop_ub = XcTemp->size[0];
    if ((XcTemp->size[0] != XcMean->size[0]) &&
        ((XcTemp->size[0] != 1) && (XcMean->size[0] != 1))) {
      emlrtDimSizeImpxCheckR2021b(XcTemp->size[0], XcMean->size[0], &l_emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    if (XcTemp->size[0] == XcMean->size[0]) {
      i = Q->size[0] * Q->size[1];
      Q->size[0] = 3;
      Q->size[1] = XcTemp->size[0];
      emxEnsureCapacity_real_T(sp, Q, i, &tb_emlrtRTEI);
      aMat_data = Q->data;
      for (i = 0; i < loop_ub; i++) {
        aMat_data[3 * i] = M_data[i] - XcMean_data[i];
        aMat_data[3 * i + 1] =
            M_data[i + XcTemp->size[0]] - XcMean_data[i + XcMean->size[0]];
        aMat_data[3 * i + 2] = M_data[i + XcTemp->size[0] * 2] -
                               XcMean_data[i + XcMean->size[0] * 2];
      }
    } else {
      st.site = &wi_emlrtRSI;
      binary_expand_op_4(&st, Q, XcTemp, XcMean);
    }
    /*  Compute the centered vectors */
    st.site = &cc_emlrtRSI;
    i = XwDist->size[0];
    XwDist->size[0] = n_tmp;
    emxEnsureCapacity_real_T(&st, XwDist, i, &ub_emlrtRTEI);
    M_data = XwDist->data;
    for (i = 0; i < n_tmp; i++) {
      M_data[i] = 1.0;
    }
    b_st.site = &cc_emlrtRSI;
    diag(&b_st, XwDist, b);
    b_st.site = &oc_emlrtRSI;
    e_dynamic_size_checks(&b_st, b, a_tmp->size[0], b->size[0]);
    b_st.site = &gb_emlrtRSI;
    i_mtimes(&b_st, a_tmp, b, c_y);
    st.site = &cc_emlrtRSI;
    b_st.site = &oc_emlrtRSI;
    if (c_y->size[1] != Q->size[1]) {
      emlrtErrorWithMessageIdR2018a(&b_st, &d_emlrtRTEI, "MATLAB:innerdim",
                                    "MATLAB:innerdim", 0);
    }
    b_st.site = &gb_emlrtRSI;
    j_mtimes(c_y, Q, S);
    st.site = &dc_emlrtRSI;
    svd(&st, S, b_u, s, v);
    /*  Store answers in the array */
    /*  Determinant correction */
    for (i = 0; i < 9; i++) {
      S[i] = iv[i];
    }
    for (i = 0; i < 3; i++) {
      s[3 * i] = b_u[i];
      s[3 * i + 1] = b_u[i + 3];
      s[3 * i + 2] = b_u[i + 6];
    }
    for (i = 0; i < 3; i++) {
      ui = v[i];
      a1 = v[i + 3];
      a2 = v[i + 6];
      for (scalarLB = 0; scalarLB < 3; scalarLB++) {
        b_u[i + 3 * scalarLB] =
            (ui * s[3 * scalarLB] + a1 * s[3 * scalarLB + 1]) +
            a2 * s[3 * scalarLB + 2];
      }
    }
    st.site = &ec_emlrtRSI;
    S[8] = det(&st, b_u);
    for (i = 0; i < 3; i++) {
      ui = v[i];
      a1 = v[i + 3];
      a2 = v[i + 6];
      for (scalarLB = 0; scalarLB < 3; scalarLB++) {
        b_u[i + 3 * scalarLB] =
            (ui * S[3 * scalarLB] + a1 * S[3 * scalarLB + 1]) +
            a2 * S[3 * scalarLB + 2];
      }
      ui = 0.0;
      a1 = b_u[i];
      a2 = b_u[i + 3];
      a3 = b_u[i + 6];
      for (scalarLB = 0; scalarLB < 3; scalarLB++) {
        a4 = (a1 * s[3 * scalarLB] + a2 * s[3 * scalarLB + 1]) +
             a3 * s[3 * scalarLB + 2];
        b_R[(i + 3 * scalarLB) + 9 * b_i] = a4;
        ui += a4 * dv[scalarLB];
      }
      b_t[i + 3 * b_i] = qbar[i] - ui;
    }
    /*  Calculate the reprojection errors */
    st.site = &fc_emlrtRSI;
    b_st.site = &mc_emlrtRSI;
    c_st.site = &nc_emlrtRSI;
    if ((varargin_1_tmp->size[1] != b_result) &&
        (varargin_1_tmp->size[1] != 0)) {
      emlrtErrorWithMessageIdR2018a(
          &c_st, &e_emlrtRTEI, "MATLAB:catenate:matrixDimensionMismatch",
          "MATLAB:catenate:matrixDimensionMismatch", 0);
    }
    if ((n_tmp != b_result) && (n_tmp != 0)) {
      emlrtErrorWithMessageIdR2018a(
          &c_st, &e_emlrtRTEI, "MATLAB:catenate:matrixDimensionMismatch",
          "MATLAB:catenate:matrixDimensionMismatch", 0);
    }
    i = result->size[0] * result->size[1];
    result->size[0] = input_sizes_idx_0 + sizes_idx_0;
    result->size[1] = b_result;
    emxEnsureCapacity_real_T(&b_st, result, i, &lb_emlrtRTEI);
    M_data = result->data;
    for (i = 0; i < b_result; i++) {
      loop_ub = input_sizes_idx_0;
      for (scalarLB = 0; scalarLB < loop_ub; scalarLB++) {
        M_data[scalarLB + result->size[0] * i] =
            varargin_1_tmp_data[scalarLB + input_sizes_idx_0 * i];
      }
    }
    for (i = 0; i < b_result; i++) {
      for (scalarLB = 0; scalarLB < k; scalarLB++) {
        M_data[input_sizes_idx_0 + result->size[0] * i] = 1.0;
      }
    }
    st.site = &fc_emlrtRSI;
    b_st.site = &oc_emlrtRSI;
    dynamic_size_checks(&b_st, result, result->size[0]);
    for (i = 0; i < 3; i++) {
      scalarLB = 3 * i + 9 * b_i;
      Cc[3 * i] = b_R[scalarLB];
      Cc[3 * i + 1] = b_R[scalarLB + 1];
      Cc[3 * i + 2] = b_R[scalarLB + 2];
      Cc[i + 9] = b_t[i + 3 * b_i];
    }
    for (i = 0; i < 3; i++) {
      int8_T i1;
      int8_T i2;
      int8_T i3;
      i1 = iv[i];
      i2 = iv[i + 3];
      i3 = iv[i + 6];
      for (scalarLB = 0; scalarLB < 4; scalarLB++) {
        b_a[i + 3 * scalarLB] = ((real_T)i1 * Cc[3 * scalarLB] +
                                 (real_T)i2 * Cc[3 * scalarLB + 1]) +
                                (real_T)i3 * Cc[3 * scalarLB + 2];
      }
    }
    b_st.site = &gb_emlrtRSI;
    k_mtimes(&b_st, b_a, result, Q);
    aMat_data = Q->data;
    st.site = &gc_emlrtRSI;
    b_st.site = &kb_emlrtRSI;
    i = r4->size[0] * r4->size[1];
    r4->size[0] = 1;
    loop_ub = Q->size[1];
    r4->size[1] = Q->size[1];
    emxEnsureCapacity_real_T(&b_st, r4, i, &vb_emlrtRTEI);
    r8 = r4->data;
    for (i = 0; i < loop_ub; i++) {
      r8[i] = aMat_data[3 * i] / aMat_data[3 * i + 2];
    }
    y_size[0] = 1;
    y_size[1] = Q->size[1];
    emlrtSubAssignSizeCheckR2012b(&y_size[0], 2, &r4->size[0], 2, &k_emlrtECI,
                                  (emlrtCTX)sp);
    for (i = 0; i < loop_ub; i++) {
      aMat_data[3 * i] = r8[i];
    }
    /*  Scale the z */
    st.site = &hc_emlrtRSI;
    b_st.site = &kb_emlrtRSI;
    i = r4->size[0] * r4->size[1];
    r4->size[0] = 1;
    r4->size[1] = Q->size[1];
    emxEnsureCapacity_real_T(&b_st, r4, i, &wb_emlrtRTEI);
    r8 = r4->data;
    for (i = 0; i < loop_ub; i++) {
      r8[i] = aMat_data[3 * i + 1] / aMat_data[3 * i + 2];
    }
    y_size[0] = 1;
    y_size[1] = Q->size[1];
    emlrtSubAssignSizeCheckR2012b(&y_size[0], 2, &r4->size[0], 2, &j_emlrtECI,
                                  (emlrtCTX)sp);
    for (i = 0; i < loop_ub; i++) {
      aMat_data[3 * i + 1] = r8[i];
    }
    st.site = &ic_emlrtRSI;
    b_st.site = &kb_emlrtRSI;
    i = r4->size[0] * r4->size[1];
    r4->size[0] = 1;
    r4->size[1] = Q->size[1];
    emxEnsureCapacity_real_T(&b_st, r4, i, &xb_emlrtRTEI);
    r8 = r4->data;
    for (i = 0; i < loop_ub; i++) {
      ui = aMat_data[3 * i + 2];
      r8[i] = ui / ui;
    }
    y_size[0] = 1;
    y_size[1] = Q->size[1];
    emlrtSubAssignSizeCheckR2012b(&y_size[0], 2, &r4->size[0], 2, &i_emlrtECI,
                                  (emlrtCTX)sp);
    for (i = 0; i < loop_ub; i++) {
      aMat_data[3 * i + 2] = r8[i];
    }
    if ((U->size[0] != Q->size[1]) &&
        ((Q->size[1] != 1) && (U->size[0] != 1))) {
      emlrtDimSizeImpxCheckR2021b(Q->size[1], U->size[0], &h_emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    if (U->size[0] == Q->size[1]) {
      i = b_Q->size[0] * b_Q->size[1];
      b_Q->size[0] = Q->size[1];
      b_Q->size[1] = 2;
      emxEnsureCapacity_real_T(sp, b_Q, i, &yb_emlrtRTEI);
      M_data = b_Q->data;
      for (i = 0; i < 2; i++) {
        for (scalarLB = 0; scalarLB < loop_ub; scalarLB++) {
          M_data[scalarLB + b_Q->size[0] * i] =
              aMat_data[i + 3 * scalarLB] - U_data[scalarLB + U->size[0] * i];
        }
      }
      st.site = &jc_emlrtRSI;
      linCoeff[b_i] = c_norm(&st, b_Q);
    } else {
      st.site = &jc_emlrtRSI;
      binary_expand_op_3(&st, linCoeff, b_i, jc_emlrtRSI, Q, U);
    }
    loop_ub = Q->size[1];
    if ((U->size[0] != Q->size[1]) &&
        ((Q->size[1] != 1) && (U->size[0] != 1))) {
      emlrtDimSizeImpxCheckR2021b(Q->size[1], U->size[0], &g_emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    if (U->size[0] == Q->size[1]) {
      i = r5->size[0] * r5->size[1];
      r5->size[0] = Q->size[1];
      r5->size[1] = 2;
      emxEnsureCapacity_real_T(sp, r5, i, &ac_emlrtRTEI);
      r8 = r5->data;
      for (i = 0; i < 2; i++) {
        for (scalarLB = 0; scalarLB < loop_ub; scalarLB++) {
          r8[scalarLB + r5->size[0] * i] =
              aMat_data[i + 3 * scalarLB] - U_data[scalarLB + U->size[0] * i];
        }
      }
    } else {
      st.site = &xi_emlrtRSI;
      binary_expand_op_2(&st, r5, Q, U);
    }
    y_size[0] = n_tmp;
    y_size[1] = 2;
    emlrtSubAssignSizeCheckR2012b(&y_size[0], 2, &r5->size[0], 2, &f_emlrtECI,
                                  (emlrtCTX)sp);
    if (*emlrtBreakCheckR2012bFlagVar != 0) {
      emlrtBreakCheckR2012b((emlrtConstCTX)sp);
    }
  }
  emxFree_real_T(sp, &b_Q);
  emxFree_boolean_T(sp, &b_XcTemp);
  emxFree_real_T(sp, &r7);
  emxFree_int32_T(sp, &r6);
  emxFree_real_T(sp, &varargin_1_tmp);
  emxFree_real_T(sp, &a_tmp);
  emxFree_real_T(sp, &b);
  emxFree_real_T(sp, &c_y);
  emxFree_real_T(sp, &result);
  emxFree_real_T(sp, &r5);
  emxFree_real_T(sp, &r4);
  emxFree_real_T(sp, &Q);
  emxFree_real_T(sp, &XwDist);
  emxFree_real_T(sp, &XwMean);
  emxFree_real_T(sp, &XcDist);
  emxFree_real_T(sp, &XcMean);
  emxFree_real_T(sp, &XcTemp);
  emxFree_real_T(sp, &aMat);
  /*  Find the transform with the smallest error */
  if (!muDoubleScalarIsNaN(linCoeff[0])) {
    loop_ub = 1;
  } else {
    boolean_T exitg1;
    loop_ub = 0;
    k = 2;
    exitg1 = false;
    while ((!exitg1) && (k < 5)) {
      if (!muDoubleScalarIsNaN(linCoeff[k - 1])) {
        loop_ub = k;
        exitg1 = true;
      } else {
        k++;
      }
    }
  }
  if (loop_ub == 0) {
    loop_ub = 1;
  } else {
    a1 = linCoeff[loop_ub - 1];
    i = loop_ub + 1;
    for (k = i; k < 5; k++) {
      ui = linCoeff[k - 1];
      if (a1 > ui) {
        a1 = ui;
        loop_ub = k;
      }
    }
  }
  /*  figure(2) */
  /*  hist(dU(:,:,index)); */
  /*  ylabel('Frequency'); */
  /*  xlabel('Error'); */
  /*  legend('X','Y'); */
  for (i = 0; i < 3; i++) {
    scalarLB = 3 * i + 9 * (loop_ub - 1);
    R[3 * i] = b_R[scalarLB];
    R[3 * i + 1] = b_R[scalarLB + 1];
    R[3 * i + 2] = b_R[scalarLB + 2];
    t[i] = b_t[i + 3 * (loop_ub - 1)];
  }
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
}

/* End of code generation (pnp_solve.c) */
