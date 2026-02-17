/*
 * functional_register.c
 *
 * Code generation for function 'functional_register'
 *
 */

/* Include files */
#include "functional_register.h"
#include "Rq.h"
#include "calc_rays.h"
#include "combineVectorElements.h"
#include "div.h"
#include "eml_int_forloop_overflow_check.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "mtimes.h"
#include "norm.h"
#include "pnp_solve.h"
#include "project_close_points.h"
#include "rt_nonfinite.h"
#include "solve_transform.h"
#include "sqrt.h"
#include "blas.h"
#include "mwmathutil.h"
#include <emmintrin.h>
#include <stddef.h>

/* Variable Definitions */
static emlrtRSInfo emlrtRSI = {
    15,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo b_emlrtRSI = {
    17,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo c_emlrtRSI = {
    29,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo d_emlrtRSI = {
    37,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo e_emlrtRSI = {
    40,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo f_emlrtRSI = {
    43,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo g_emlrtRSI = {
    47,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo h_emlrtRSI = {
    48,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo i_emlrtRSI = {
    49,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo j_emlrtRSI = {
    55,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo k_emlrtRSI = {
    57,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo l_emlrtRSI = {
    59,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo m_emlrtRSI = {
    62,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo n_emlrtRSI = {
    63,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo o_emlrtRSI = {
    64,                    /* lineNo */
    "functional_register", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pathName */
};

static emlrtRSInfo db_emlrtRSI =
    {
        7,            /* lineNo */
        "vecs2pixel", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pathName */
};

static emlrtRSInfo eb_emlrtRSI =
    {
        9,            /* lineNo */
        "vecs2pixel", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pathName */
};

static emlrtRSInfo fb_emlrtRSI =
    {
        12,           /* lineNo */
        "vecs2pixel", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pathName */
};

static emlrtRSInfo jb_emlrtRSI = {
    77,       /* lineNo */
    "repmat", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\elmat\\repmat.m" /* pathName
                                                                         */
};

static emlrtRSInfo lb_emlrtRSI = {
    53,    /* lineNo */
    "div", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\div.m" /* pathName
                                                                          */
};

static emlrtRSInfo ti_emlrtRSI = {
    2,     /* lineNo */
    "rms", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\rms.m" /* pathName
                                                                         */
};

static emlrtRTEInfo emlrtRTEI = {
    46,        /* lineNo */
    23,        /* colNo */
    "sumprod", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\datafun\\private\\sumpro"
    "d.m" /* pName */
};

static emlrtRTEInfo c_emlrtRTEI = {
    13,                     /* lineNo */
    27,                     /* colNo */
    "assertCompatibleDims", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\shared\\coder\\coder\\lib\\+coder\\+"
    "internal\\assertCompatibleDims.m" /* pName */
};

static emlrtECInfo emlrtECI = {
    1,                     /* nDims */
    63,                    /* lineNo */
    31,                    /* colNo */
    "functional_register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtECInfo b_emlrtECI = {
    1,                     /* nDims */
    62,                    /* lineNo */
    23,                    /* colNo */
    "functional_register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtECInfo c_emlrtECI = {
    1,                     /* nDims */
    48,                    /* lineNo */
    27,                    /* colNo */
    "functional_register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtECInfo d_emlrtECI = {
    1,                     /* nDims */
    47,                    /* lineNo */
    19,                    /* colNo */
    "functional_register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo r_emlrtRTEI = {
    15,         /* lineNo */
    43,         /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo s_emlrtRTEI = {
    15,         /* lineNo */
    53,         /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo t_emlrtRTEI =
    {
        9,            /* lineNo */
        1,            /* colNo */
        "vecs2pixel", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pName */
};

static emlrtRTEInfo w_emlrtRTEI =
    {
        12,           /* lineNo */
        1,            /* colNo */
        "vecs2pixel", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pName */
};

static emlrtRTEInfo x_emlrtRTEI =
    {
        14,           /* lineNo */
        5,            /* colNo */
        "vecs2pixel", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pName */
};

static emlrtRTEInfo y_emlrtRTEI = {
    37,         /* lineNo */
    1,          /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo ab_emlrtRTEI = {
    47,         /* lineNo */
    19,         /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo bb_emlrtRTEI =
    {
        71,      /* lineNo */
        5,       /* colNo */
        "power", /* fName */
        "C:\\Program "
        "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\ops\\power.m" /* pName
                                                                          */
};

static emlrtRTEInfo cb_emlrtRTEI = {
    49,         /* lineNo */
    18,         /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo db_emlrtRTEI = {
    55,         /* lineNo */
    5,          /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo eb_emlrtRTEI = {
    62,         /* lineNo */
    23,         /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo fb_emlrtRTEI = {
    64,         /* lineNo */
    22,         /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo gb_emlrtRTEI = {
    40,         /* lineNo */
    1,          /* colNo */
    "register", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\register."
    "m" /* pName */
};

static emlrtRTEInfo hb_emlrtRTEI =
    {
        9,            /* lineNo */
        11,           /* colNo */
        "vecs2pixel", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pName */
};

static emlrtRTEInfo ib_emlrtRTEI =
    {
        12,           /* lineNo */
        18,           /* colNo */
        "vecs2pixel", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "utils\\vecs2pixel.m" /* pName */
};

static emlrtRSInfo vi_emlrtRSI = {
    54,    /* lineNo */
    "div", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\div.m" /* pathName
                                                                          */
};

/* Function Declarations */
static real_T binary_expand_op(const emlrtStack *sp, const emlrtRSInfo in1,
                               const emxArray_real_T *in2,
                               const emxArray_real_T *in3);

static void minus(const emlrtStack *sp, emxArray_real_T *in1,
                  const emxArray_real_T *in2, const emxArray_real_T *in3);

/* Function Definitions */
static real_T binary_expand_op(const emlrtStack *sp, const emlrtRSInfo in1,
                               const emxArray_real_T *in2,
                               const emxArray_real_T *in3)
{
  emlrtStack st;
  emxArray_real_T *b_in2;
  const real_T *in2_data;
  const real_T *in3_data;
  real_T out1;
  real_T *b_in2_data;
  int32_T i;
  int32_T i1;
  int32_T loop_ub;
  int32_T stride_0_0;
  int32_T stride_1_0;
  st.prev = sp;
  st.tls = sp->tls;
  in3_data = in3->data;
  in2_data = in2->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  emxInit_real_T(sp, &b_in2, 2, &fb_emlrtRTEI);
  if (in3->size[0] == 1) {
    loop_ub = in2->size[0];
  } else {
    loop_ub = in3->size[0];
  }
  i = b_in2->size[0] * b_in2->size[1];
  b_in2->size[0] = loop_ub;
  b_in2->size[1] = 3;
  emxEnsureCapacity_real_T(sp, b_in2, i, &fb_emlrtRTEI);
  b_in2_data = b_in2->data;
  stride_0_0 = (in2->size[0] != 1);
  stride_1_0 = (in3->size[0] != 1);
  for (i = 0; i < 3; i++) {
    for (i1 = 0; i1 < loop_ub; i1++) {
      b_in2_data[i1 + b_in2->size[0] * i] =
          in2_data[i1 * stride_0_0 + in2->size[0] * i] -
          in3_data[i1 * stride_1_0 + in3->size[0] * i];
    }
  }
  st.site = (emlrtRSInfo *)&in1;
  out1 = d_norm(&st, b_in2);
  emxFree_real_T(sp, &b_in2);
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
  return out1;
}

static void minus(const emlrtStack *sp, emxArray_real_T *in1,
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
  emxEnsureCapacity_real_T(sp, in1, i, &eb_emlrtRTEI);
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

void functional_register(const emlrtStack *sp, const emxArray_real_T *dacs,
                         const emxArray_real_T *points,
                         const real_T params_vec[41], real_T errorthres,
                         real_T varargin_1, real_T R[9], real_T t[3],
                         real_T *rmserror, real_T *mag_error)
{
  static const real_T A[9] = {1.0,
                              -1.7902603617497735E-17,
                              2.6755620373915542E-18,
                              1.7902603617497735E-17,
                              0.95630475596303544,
                              -0.29237170472273677,
                              2.6755620373915542E-18,
                              0.29237170472273677,
                              0.95630475596303544};
  static const real_T dv[4] = {0.98901586336191682, 0.14780941112961063, 0.0,
                               9.0507161111866418E-18};
  static const int8_T a[9] = {-1, 0, 0, 0, 1, 0, 0, 0, -1};
  static const int8_T b_iv[6] = {25, 5, 6, 7, 8, 9};
  static const int8_T iv1[6] = {26, 10, 11, 12, 13, 14};
  __m128d r;
  __m128d r1;
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack st;
  emxArray_real_T *Utemp1;
  emxArray_real_T *X_est;
  emxArray_real_T *X_model;
  emxArray_real_T *b_Utemp1;
  emxArray_real_T *b_dacs;
  emxArray_real_T *b_y;
  emxArray_real_T *c_dacs;
  emxArray_real_T *x_tmp;
  emxArray_real_T *y;
  real_T R0[9];
  real_T b_a[9];
  real_T proj_params_xGalvo[6];
  real_T proj_params_yGalvo[6];
  real_T proj_params_inputRay[5];
  real_T proj_params_xMirror[5];
  real_T proj_params_yMirror[5];
  real_T accumulatedData[3];
  real_T proj_params_x_cubic[3];
  real_T proj_params_y_cubic[3];
  const real_T *dacs_data;
  real_T alpha1;
  real_T b_error;
  real_T b_t;
  real_T beta1;
  real_T *Utemp1_data;
  real_T *X_est_data;
  real_T *X_model_data;
  real_T *b_dacs_data;
  real_T *x_tmp_data;
  int32_T ibtile;
  int32_T jtilecol;
  int32_T k;
  int32_T loop_ub;
  char_T TRANSA1;
  char_T TRANSB1;
  boolean_T overflow;
  (void)varargin_1;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  c_st.prev = &b_st;
  c_st.tls = b_st.tls;
  d_st.prev = &c_st;
  d_st.tls = c_st.tls;
  e_st.prev = &d_st;
  e_st.tls = d_st.tls;
  dacs_data = dacs->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  /*  This is a functional version of av.refine_transform. */
  /*  Convert the parameter vector to a struct for use in other functional calls
   */
  for (k = 0; k < 5; k++) {
    proj_params_inputRay[k] = params_vec[k];
  }
  for (k = 0; k < 6; k++) {
    proj_params_xGalvo[k] = params_vec[b_iv[k]];
    proj_params_yGalvo[k] = params_vec[iv1[k]];
  }
  for (k = 0; k < 5; k++) {
    proj_params_xMirror[k] = params_vec[k + 15];
    proj_params_yMirror[k] = params_vec[k + 20];
  }
  proj_params_x_cubic[0] = params_vec[35];
  proj_params_y_cubic[0] = params_vec[38];
  proj_params_x_cubic[1] = params_vec[36];
  proj_params_y_cubic[1] = params_vec[39];
  proj_params_x_cubic[2] = params_vec[37];
  proj_params_y_cubic[2] = params_vec[40];
  /*  Estimate model points */
  emxInit_real_T(sp, &b_dacs, 1, &r_emlrtRTEI);
  loop_ub = dacs->size[0];
  k = b_dacs->size[0];
  b_dacs->size[0] = dacs->size[0];
  emxEnsureCapacity_real_T(sp, b_dacs, k, &r_emlrtRTEI);
  X_est_data = b_dacs->data;
  emxInit_real_T(sp, &c_dacs, 1, &s_emlrtRTEI);
  k = c_dacs->size[0];
  c_dacs->size[0] = dacs->size[0];
  emxEnsureCapacity_real_T(sp, c_dacs, k, &s_emlrtRTEI);
  b_dacs_data = c_dacs->data;
  for (k = 0; k < loop_ub; k++) {
    X_est_data[k] = dacs_data[k];
    b_dacs_data[k] = dacs_data[k + dacs->size[0]];
  }
  emxInit_real_T(sp, &X_est, 2, &y_emlrtRTEI);
  emxInit_real_T(sp, &Utemp1, 2, &t_emlrtRTEI);
  st.site = &emlrtRSI;
  calc_rays(&st, proj_params_inputRay, proj_params_xGalvo, proj_params_yGalvo,
            proj_params_xMirror, proj_params_yMirror, proj_params_x_cubic,
            proj_params_y_cubic, b_dacs, c_dacs, Utemp1, X_est);
  X_est_data = X_est->data;
  emxFree_real_T(sp, &c_dacs);
  emxFree_real_T(sp, &b_dacs);
  st.site = &b_emlrtRSI;
  /* UNTITLED2 Summary of this function goes here */
  /*    Detailed explanation goes here */
  /*  Rotate upwards */
  b_st.site = &db_emlrtRSI;
  Rq(dv, R0);
  emxInit_real_T(&st, &y, 2, &hb_emlrtRTEI);
  b_dacs_data = y->data;
  b_st.site = &eb_emlrtRSI;
  c_st.site = &gb_emlrtRSI;
  if (X_est->size[0] == 0) {
    y->size[0] = 3;
    y->size[1] = 0;
  } else {
    d_st.site = &hb_emlrtRSI;
    e_st.site = &ib_emlrtRSI;
    TRANSB1 = 'T';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)3;
    n_t = (ptrdiff_t)X_est->size[0];
    k_t = (ptrdiff_t)3;
    lda_t = (ptrdiff_t)3;
    ldb_t = (ptrdiff_t)X_est->size[0];
    ldc_t = (ptrdiff_t)3;
    k = y->size[0] * y->size[1];
    y->size[0] = 3;
    y->size[1] = X_est->size[0];
    emxEnsureCapacity_real_T(&e_st, y, k, &v_emlrtRTEI);
    b_dacs_data = y->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A[0],
          &lda_t, &X_est_data[0], &ldb_t, &beta1, &b_dacs_data[0], &ldc_t);
  }
  loop_ub = y->size[1];
  k = Utemp1->size[0] * Utemp1->size[1];
  Utemp1->size[0] = y->size[1];
  Utemp1->size[1] = 3;
  emxEnsureCapacity_real_T(&st, Utemp1, k, &t_emlrtRTEI);
  Utemp1_data = Utemp1->data;
  for (k = 0; k < 3; k++) {
    for (ibtile = 0; ibtile < loop_ub; ibtile++) {
      Utemp1_data[ibtile + Utemp1->size[0] * k] = b_dacs_data[k + 3 * ibtile];
    }
  }
  /*  Project onto plane at z = 1 */
  b_st.site = &fb_emlrtRSI;
  c_st.site = &fb_emlrtRSI;
  emxInit_real_T(&c_st, &b_y, 2, &ib_emlrtRTEI);
  k = b_y->size[0] * b_y->size[1];
  b_y->size[0] = y->size[1];
  b_y->size[1] = 3;
  emxEnsureCapacity_real_T(&c_st, b_y, k, &u_emlrtRTEI);
  b_dacs_data = b_y->data;
  overflow = (Utemp1->size[0] > 2147483646);
  for (jtilecol = 0; jtilecol < 3; jtilecol++) {
    ibtile = jtilecol * loop_ub;
    d_st.site = &jb_emlrtRSI;
    if (overflow) {
      e_st.site = &cb_emlrtRSI;
      check_forloop_overflow_error(&e_st);
    }
    for (k = 0; k < loop_ub; k++) {
      b_dacs_data[ibtile + k] = Utemp1_data[k + Utemp1->size[0] * 2];
    }
  }
  c_st.site = &kb_emlrtRSI;
  d_st.site = &lb_emlrtRSI;
  if ((Utemp1->size[0] != 1) && (b_y->size[0] != 1) &&
      (Utemp1->size[0] != b_y->size[0])) {
    emlrtErrorWithMessageIdR2018a(&d_st, &c_emlrtRTEI,
                                  "MATLAB:sizeDimensionsMustMatch",
                                  "MATLAB:sizeDimensionsMustMatch", 0);
  }
  if (Utemp1->size[0] == b_y->size[0]) {
    ibtile = Utemp1->size[0] * 3;
    k = Utemp1->size[0] * Utemp1->size[1];
    Utemp1->size[1] = 3;
    emxEnsureCapacity_real_T(&c_st, Utemp1, k, &w_emlrtRTEI);
    Utemp1_data = Utemp1->data;
    loop_ub = (ibtile / 2) << 1;
    jtilecol = loop_ub - 2;
    for (k = 0; k <= jtilecol; k += 2) {
      r = _mm_loadu_pd(&Utemp1_data[k]);
      r1 = _mm_loadu_pd(&b_dacs_data[k]);
      _mm_storeu_pd(&Utemp1_data[k], _mm_div_pd(r, r1));
    }
    for (k = loop_ub; k < ibtile; k++) {
      Utemp1_data[k] /= b_dacs_data[k];
    }
  } else {
    d_st.site = &vi_emlrtRSI;
    rdivide(&d_st, Utemp1, b_y);
    Utemp1_data = Utemp1->data;
  }
  /*  */
  /*  Change to AGS Projector coordinates */
  /*  Allow the option of initializing variables */
  /*  av.pnp_solve is used here as it does not depend on the projector object
   * state. */
  emxInit_real_T(sp, &b_Utemp1, 2, &x_emlrtRTEI);
  loop_ub = Utemp1->size[0];
  k = b_Utemp1->size[0] * b_Utemp1->size[1];
  b_Utemp1->size[0] = Utemp1->size[0];
  b_Utemp1->size[1] = 2;
  emxEnsureCapacity_real_T(sp, b_Utemp1, k, &x_emlrtRTEI);
  X_est_data = b_Utemp1->data;
  for (k = 0; k < 2; k++) {
    for (ibtile = 0; ibtile < loop_ub; ibtile++) {
      X_est_data[ibtile + b_Utemp1->size[0] * k] =
          Utemp1_data[ibtile + Utemp1->size[0] * k];
    }
  }
  st.site = &c_emlrtRSI;
  pnp_solve(&st, points, b_Utemp1, R0, accumulatedData);
  emxFree_real_T(sp, &b_Utemp1);
  /*  Rotation and translation estimate in AGS frame */
  /*  Equivalent rotation matrix */
  alpha1 = accumulatedData[0];
  beta1 = accumulatedData[1];
  b_t = accumulatedData[2];
  for (k = 0; k < 3; k++) {
    accumulatedData[k] = ((real_T)a[k] * alpha1 + (real_T)a[k + 3] * beta1) +
                         (real_T)a[k + 6] * b_t;
  }
  /*  Equivalent translation vector */
  /*  First estimation of the points in AGS coordinates */
  st.site = &d_emlrtRSI;
  for (k = 0; k < 3; k++) {
    int8_T i;
    int8_T i1;
    int8_T i2;
    i = a[k];
    i1 = a[k + 3];
    i2 = a[k + 6];
    for (ibtile = 0; ibtile < 3; ibtile++) {
      b_a[k + 3 * ibtile] =
          ((real_T)i * R0[3 * ibtile] + (real_T)i1 * R0[3 * ibtile + 1]) +
          (real_T)i2 * R0[3 * ibtile + 2];
    }
  }
  b_st.site = &gb_emlrtRSI;
  l_mtimes(&b_st, b_a, points, y);
  b_dacs_data = y->data;
  loop_ub = y->size[1];
  k = X_est->size[0] * X_est->size[1];
  X_est->size[0] = y->size[1];
  X_est->size[1] = 3;
  emxEnsureCapacity_real_T(sp, X_est, k, &y_emlrtRTEI);
  X_est_data = X_est->data;
  for (k = 0; k < 3; k++) {
    for (ibtile = 0; ibtile < loop_ub; ibtile++) {
      X_est_data[ibtile + X_est->size[0] * k] =
          b_dacs_data[k + 3 * ibtile] + accumulatedData[k];
    }
  }
  /*  Estimate the points based on the model using the functional version */
  emxInit_real_T(sp, &X_model, 2, &gb_emlrtRTEI);
  st.site = &e_emlrtRSI;
  project_close_points(&st, proj_params_inputRay, proj_params_xGalvo,
                       proj_params_yGalvo, proj_params_xMirror,
                       proj_params_yMirror, proj_params_x_cubic,
                       proj_params_y_cubic, dacs, X_est, X_model);
  X_model_data = X_model->data;
  /*  Generate the transform */
  st.site = &f_emlrtRSI;
  solve_transform(&st, points, X_model, R, t);
  if ((X_model->size[0] != y->size[1]) &&
      ((y->size[1] != 1) && (X_model->size[0] != 1))) {
    emlrtDimSizeImpxCheckR2021b(y->size[1], X_model->size[0], &d_emlrtECI,
                                (emlrtConstCTX)sp);
  }
  st.site = &g_emlrtRSI;
  emxInit_real_T(&st, &x_tmp, 2, &ab_emlrtRTEI);
  if (X_est->size[0] == X_model->size[0]) {
    k = x_tmp->size[0] * x_tmp->size[1];
    x_tmp->size[0] = y->size[1];
    x_tmp->size[1] = 3;
    emxEnsureCapacity_real_T(&st, x_tmp, k, &ab_emlrtRTEI);
    x_tmp_data = x_tmp->data;
    ibtile = X_est->size[0] * 3;
    loop_ub = (ibtile / 2) << 1;
    jtilecol = loop_ub - 2;
    for (k = 0; k <= jtilecol; k += 2) {
      r = _mm_loadu_pd(&X_est_data[k]);
      r1 = _mm_loadu_pd(&X_model_data[k]);
      _mm_storeu_pd(&x_tmp_data[k], _mm_sub_pd(r, r1));
    }
    for (k = loop_ub; k < ibtile; k++) {
      x_tmp_data[k] = X_est_data[k] - X_model_data[k];
    }
  } else {
    b_st.site = &g_emlrtRSI;
    minus(&b_st, x_tmp, X_est, X_model);
    x_tmp_data = x_tmp->data;
  }
  if (x_tmp->size[0] == 1) {
    emlrtErrorWithMessageIdR2018a(&st, &b_emlrtRTEI,
                                  "Coder:toolbox:autoDimIncompatibility",
                                  "Coder:toolbox:autoDimIncompatibility", 0);
  }
  b_st.site = &bg_emlrtRSI;
  combineVectorElements(&b_st, x_tmp, accumulatedData);
  alpha1 = 3.3121686421112381E-170;
  beta1 = muDoubleScalarAbs(accumulatedData[0] / (real_T)x_tmp->size[0]);
  if (beta1 > 3.3121686421112381E-170) {
    b_error = 1.0;
    alpha1 = beta1;
  } else {
    b_t = beta1 / 3.3121686421112381E-170;
    b_error = b_t * b_t;
  }
  beta1 = muDoubleScalarAbs(accumulatedData[1] / (real_T)x_tmp->size[0]);
  if (beta1 > alpha1) {
    b_t = alpha1 / beta1;
    b_error = b_error * b_t * b_t + 1.0;
    alpha1 = beta1;
  } else {
    b_t = beta1 / alpha1;
    b_error += b_t * b_t;
  }
  beta1 = muDoubleScalarAbs(accumulatedData[2] / (real_T)x_tmp->size[0]);
  if (beta1 > alpha1) {
    b_t = alpha1 / beta1;
    b_error = b_error * b_t * b_t + 1.0;
    alpha1 = beta1;
  } else {
    b_t = beta1 / alpha1;
    b_error += b_t * b_t;
  }
  b_error = alpha1 * muDoubleScalarSqrt(b_error);
  overflow = ((X_est->size[0] != X_model->size[0]) &&
              ((X_est->size[0] != 1) && (X_model->size[0] != 1)));
  if (overflow) {
    emlrtDimSizeImpxCheckR2021b(X_est->size[0], X_model->size[0], &c_emlrtECI,
                                (emlrtConstCTX)sp);
  }
  st.site = &h_emlrtRSI;
  k = b_y->size[0] * b_y->size[1];
  b_y->size[0] = x_tmp->size[0];
  b_y->size[1] = 3;
  emxEnsureCapacity_real_T(&st, b_y, k, &bb_emlrtRTEI);
  b_dacs_data = b_y->data;
  ibtile = x_tmp->size[0] * 3;
  for (k = 0; k < ibtile; k++) {
    alpha1 = x_tmp_data[k];
    b_dacs_data[k] = alpha1 * alpha1;
  }
  b_st.site = &ti_emlrtRSI;
  c_st.site = &mg_emlrtRSI;
  if (b_y->size[0] == 1) {
    emlrtErrorWithMessageIdR2018a(&c_st, &emlrtRTEI,
                                  "Coder:toolbox:autoDimIncompatibility",
                                  "Coder:toolbox:autoDimIncompatibility", 0);
  }
  d_st.site = &ng_emlrtRSI;
  combineVectorElements(&d_st, b_y, accumulatedData);
  r = _mm_loadu_pd(&accumulatedData[0]);
  _mm_storeu_pd(&accumulatedData[0],
                _mm_div_pd(r, _mm_set1_pd(x_tmp->size[0])));
  accumulatedData[2] /= (real_T)x_tmp->size[0];
  b_st.site = &ti_emlrtRSI;
  c_sqrt(&b_st, accumulatedData);
  alpha1 = 3.3121686421112381E-170;
  beta1 = muDoubleScalarAbs(accumulatedData[0]);
  if (beta1 > 3.3121686421112381E-170) {
    *rmserror = 1.0;
    alpha1 = beta1;
  } else {
    b_t = beta1 / 3.3121686421112381E-170;
    *rmserror = b_t * b_t;
  }
  beta1 = muDoubleScalarAbs(accumulatedData[1]);
  if (beta1 > alpha1) {
    b_t = alpha1 / beta1;
    *rmserror = *rmserror * b_t * b_t + 1.0;
    alpha1 = beta1;
  } else {
    b_t = beta1 / alpha1;
    *rmserror += b_t * b_t;
  }
  beta1 = muDoubleScalarAbs(accumulatedData[2]);
  if (beta1 > alpha1) {
    b_t = alpha1 / beta1;
    *rmserror = *rmserror * b_t * b_t + 1.0;
    alpha1 = beta1;
  } else {
    b_t = beta1 / alpha1;
    *rmserror += b_t * b_t;
  }
  *rmserror = alpha1 * muDoubleScalarSqrt(*rmserror);
  if (X_est->size[0] == X_model->size[0]) {
    k = b_y->size[0] * b_y->size[1];
    b_y->size[0] = X_est->size[0];
    b_y->size[1] = 3;
    emxEnsureCapacity_real_T(sp, b_y, k, &cb_emlrtRTEI);
    b_dacs_data = b_y->data;
    ibtile = X_est->size[0] * 3;
    loop_ub = (ibtile / 2) << 1;
    jtilecol = loop_ub - 2;
    for (k = 0; k <= jtilecol; k += 2) {
      r = _mm_loadu_pd(&X_est_data[k]);
      r1 = _mm_loadu_pd(&X_model_data[k]);
      _mm_storeu_pd(&b_dacs_data[k], _mm_sub_pd(r, r1));
    }
    for (k = loop_ub; k < ibtile; k++) {
      b_dacs_data[k] = X_est_data[k] - X_model_data[k];
    }
    st.site = &i_emlrtRSI;
    *mag_error = d_norm(&st, b_y);
  } else {
    st.site = &i_emlrtRSI;
    *mag_error = binary_expand_op(&st, i_emlrtRSI, X_est, X_model);
  }
  emxFree_real_T(sp, &X_est);
  /*  Iteration */
  while (b_error > errorthres) {
    /*  New estimate */
    st.site = &j_emlrtRSI;
    b_st.site = &gb_emlrtRSI;
    l_mtimes(&b_st, R, points, y);
    b_dacs_data = y->data;
    loop_ub = y->size[1];
    k = Utemp1->size[0] * Utemp1->size[1];
    Utemp1->size[0] = y->size[1];
    Utemp1->size[1] = 3;
    emxEnsureCapacity_real_T(sp, Utemp1, k, &db_emlrtRTEI);
    Utemp1_data = Utemp1->data;
    for (k = 0; k < 3; k++) {
      for (ibtile = 0; ibtile < loop_ub; ibtile++) {
        Utemp1_data[ibtile + Utemp1->size[0] * k] =
            b_dacs_data[k + 3 * ibtile] + t[k];
      }
    }
    /*  Get the new set of points in AGS */
    st.site = &k_emlrtRSI;
    project_close_points(&st, proj_params_inputRay, proj_params_xGalvo,
                         proj_params_yGalvo, proj_params_xMirror,
                         proj_params_yMirror, proj_params_x_cubic,
                         proj_params_y_cubic, dacs, Utemp1, X_model);
    X_model_data = X_model->data;
    st.site = &l_emlrtRSI;
    solve_transform(&st, points, X_model, R, t);
    /*  Measure of convergence in terms of the mean error */
    if ((X_model->size[0] != y->size[1]) &&
        ((y->size[1] != 1) && (X_model->size[0] != 1))) {
      emlrtDimSizeImpxCheckR2021b(y->size[1], X_model->size[0], &b_emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    st.site = &m_emlrtRSI;
    if (Utemp1->size[0] == X_model->size[0]) {
      k = x_tmp->size[0] * x_tmp->size[1];
      x_tmp->size[0] = y->size[1];
      x_tmp->size[1] = 3;
      emxEnsureCapacity_real_T(&st, x_tmp, k, &eb_emlrtRTEI);
      x_tmp_data = x_tmp->data;
      ibtile = Utemp1->size[0] * 3;
      loop_ub = (ibtile / 2) << 1;
      jtilecol = loop_ub - 2;
      for (k = 0; k <= jtilecol; k += 2) {
        r = _mm_loadu_pd(&Utemp1_data[k]);
        r1 = _mm_loadu_pd(&X_model_data[k]);
        _mm_storeu_pd(&x_tmp_data[k], _mm_sub_pd(r, r1));
      }
      for (k = loop_ub; k < ibtile; k++) {
        x_tmp_data[k] = Utemp1_data[k] - X_model_data[k];
      }
    } else {
      b_st.site = &m_emlrtRSI;
      minus(&b_st, x_tmp, Utemp1, X_model);
      x_tmp_data = x_tmp->data;
    }
    if (x_tmp->size[0] == 1) {
      emlrtErrorWithMessageIdR2018a(&st, &b_emlrtRTEI,
                                    "Coder:toolbox:autoDimIncompatibility",
                                    "Coder:toolbox:autoDimIncompatibility", 0);
    }
    b_st.site = &bg_emlrtRSI;
    combineVectorElements(&b_st, x_tmp, accumulatedData);
    alpha1 = 3.3121686421112381E-170;
    beta1 = muDoubleScalarAbs(accumulatedData[0] / (real_T)x_tmp->size[0]);
    if (beta1 > 3.3121686421112381E-170) {
      b_error = 1.0;
      alpha1 = beta1;
    } else {
      b_t = beta1 / 3.3121686421112381E-170;
      b_error = b_t * b_t;
    }
    beta1 = muDoubleScalarAbs(accumulatedData[1] / (real_T)x_tmp->size[0]);
    if (beta1 > alpha1) {
      b_t = alpha1 / beta1;
      b_error = b_error * b_t * b_t + 1.0;
      alpha1 = beta1;
    } else {
      b_t = beta1 / alpha1;
      b_error += b_t * b_t;
    }
    beta1 = muDoubleScalarAbs(accumulatedData[2] / (real_T)x_tmp->size[0]);
    if (beta1 > alpha1) {
      b_t = alpha1 / beta1;
      b_error = b_error * b_t * b_t + 1.0;
      alpha1 = beta1;
    } else {
      b_t = beta1 / alpha1;
      b_error += b_t * b_t;
    }
    b_error = alpha1 * muDoubleScalarSqrt(b_error);
    overflow = ((Utemp1->size[0] != X_model->size[0]) &&
                ((Utemp1->size[0] != 1) && (X_model->size[0] != 1)));
    if (overflow) {
      emlrtDimSizeImpxCheckR2021b(Utemp1->size[0], X_model->size[0], &emlrtECI,
                                  (emlrtConstCTX)sp);
    }
    st.site = &n_emlrtRSI;
    k = b_y->size[0] * b_y->size[1];
    b_y->size[0] = x_tmp->size[0];
    b_y->size[1] = 3;
    emxEnsureCapacity_real_T(&st, b_y, k, &bb_emlrtRTEI);
    b_dacs_data = b_y->data;
    ibtile = x_tmp->size[0] * 3;
    for (k = 0; k < ibtile; k++) {
      alpha1 = x_tmp_data[k];
      b_dacs_data[k] = alpha1 * alpha1;
    }
    b_st.site = &ti_emlrtRSI;
    c_st.site = &mg_emlrtRSI;
    if (b_y->size[0] == 1) {
      emlrtErrorWithMessageIdR2018a(&c_st, &emlrtRTEI,
                                    "Coder:toolbox:autoDimIncompatibility",
                                    "Coder:toolbox:autoDimIncompatibility", 0);
    }
    d_st.site = &ng_emlrtRSI;
    combineVectorElements(&d_st, b_y, accumulatedData);
    r = _mm_loadu_pd(&accumulatedData[0]);
    _mm_storeu_pd(&accumulatedData[0],
                  _mm_div_pd(r, _mm_set1_pd(x_tmp->size[0])));
    accumulatedData[2] /= (real_T)x_tmp->size[0];
    b_st.site = &ti_emlrtRSI;
    c_sqrt(&b_st, accumulatedData);
    alpha1 = 3.3121686421112381E-170;
    beta1 = muDoubleScalarAbs(accumulatedData[0]);
    if (beta1 > 3.3121686421112381E-170) {
      *rmserror = 1.0;
      alpha1 = beta1;
    } else {
      b_t = beta1 / 3.3121686421112381E-170;
      *rmserror = b_t * b_t;
    }
    beta1 = muDoubleScalarAbs(accumulatedData[1]);
    if (beta1 > alpha1) {
      b_t = alpha1 / beta1;
      *rmserror = *rmserror * b_t * b_t + 1.0;
      alpha1 = beta1;
    } else {
      b_t = beta1 / alpha1;
      *rmserror += b_t * b_t;
    }
    beta1 = muDoubleScalarAbs(accumulatedData[2]);
    if (beta1 > alpha1) {
      b_t = alpha1 / beta1;
      *rmserror = *rmserror * b_t * b_t + 1.0;
      alpha1 = beta1;
    } else {
      b_t = beta1 / alpha1;
      *rmserror += b_t * b_t;
    }
    *rmserror = alpha1 * muDoubleScalarSqrt(*rmserror);
    if (Utemp1->size[0] == X_model->size[0]) {
      k = b_y->size[0] * b_y->size[1];
      b_y->size[0] = Utemp1->size[0];
      b_y->size[1] = 3;
      emxEnsureCapacity_real_T(sp, b_y, k, &fb_emlrtRTEI);
      b_dacs_data = b_y->data;
      ibtile = Utemp1->size[0] * 3;
      loop_ub = (ibtile / 2) << 1;
      jtilecol = loop_ub - 2;
      for (k = 0; k <= jtilecol; k += 2) {
        r = _mm_loadu_pd(&Utemp1_data[k]);
        r1 = _mm_loadu_pd(&X_model_data[k]);
        _mm_storeu_pd(&b_dacs_data[k], _mm_sub_pd(r, r1));
      }
      for (k = loop_ub; k < ibtile; k++) {
        b_dacs_data[k] = Utemp1_data[k] - X_model_data[k];
      }
      st.site = &o_emlrtRSI;
      *mag_error = d_norm(&st, b_y);
    } else {
      st.site = &o_emlrtRSI;
      *mag_error = binary_expand_op(&st, o_emlrtRSI, Utemp1, X_model);
    }
  }
  emxFree_real_T(sp, &x_tmp);
  emxFree_real_T(sp, &b_y);
  emxFree_real_T(sp, &y);
  emxFree_real_T(sp, &Utemp1);
  emxFree_real_T(sp, &X_model);
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
}

/* End of code generation (functional_register.c) */
