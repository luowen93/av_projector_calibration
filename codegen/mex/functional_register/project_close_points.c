/*
 * project_close_points.c
 *
 * Code generation for function 'project_close_points'
 *
 */

/* Include files */
#include "project_close_points.h"
#include "Rq.h"
#include "calc_rays.h"
#include "det.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "mtimes.h"
#include "rt_nonfinite.h"
#include "sumMatrixIncludeNaN.h"
#include "svd.h"
#include "blas.h"
#include <emmintrin.h>
#include <stddef.h>

/* Variable Definitions */
static emlrtRSInfo fi_emlrtRSI = {
    19,                     /* lineNo */
    "project_close_points", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pathName */
};

static emlrtRSInfo gi_emlrtRSI = {
    22,                     /* lineNo */
    "project_close_points", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pathName */
};

static emlrtRSInfo hi_emlrtRSI = {
    35,                     /* lineNo */
    "project_close_points", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pathName */
};

static emlrtRSInfo ii_emlrtRSI =
    {
        5,        /* lineNo */
        "ags2ei", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pathName */
};

static emlrtRSInfo ji_emlrtRSI =
    {
        6,        /* lineNo */
        "ags2ei", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pathName */
};

static emlrtRSInfo ki_emlrtRSI =
    {
        8,        /* lineNo */
        "ags2ei", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pathName */
};

static emlrtRSInfo li_emlrtRSI =
    {
        3,        /* lineNo */
        "ei2ags", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pathName */
};

static emlrtRSInfo mi_emlrtRSI =
    {
        4,        /* lineNo */
        "ei2ags", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pathName */
};

static emlrtRSInfo ni_emlrtRSI =
    {
        6,        /* lineNo */
        "ei2ags", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pathName */
};

static emlrtBCInfo p_emlrtBCI = {
    -1,                     /* iFirst */
    -1,                     /* iLast */
    29,                     /* lineNo */
    25,                     /* colNo */
    "ei_pts",               /* aName */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m", /* pName */
    0                 /* checkKind */
};

static emlrtBCInfo q_emlrtBCI = {
    -1,                     /* iFirst */
    -1,                     /* iLast */
    29,                     /* lineNo */
    34,                     /* colNo */
    "x",                    /* aName */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m", /* pName */
    0                 /* checkKind */
};

static emlrtBCInfo r_emlrtBCI = {
    -1,                     /* iFirst */
    -1,                     /* iLast */
    29,                     /* lineNo */
    42,                     /* colNo */
    "u",                    /* aName */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m", /* pName */
    0                 /* checkKind */
};

static emlrtBCInfo s_emlrtBCI = {
    -1,                     /* iFirst */
    -1,                     /* iLast */
    30,                     /* lineNo */
    16,                     /* colNo */
    "x",                    /* aName */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m", /* pName */
    0                 /* checkKind */
};

static emlrtBCInfo t_emlrtBCI = {
    -1,                     /* iFirst */
    -1,                     /* iLast */
    30,                     /* lineNo */
    34,                     /* colNo */
    "u",                    /* aName */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m", /* pName */
    0                 /* checkKind */
};

static emlrtBCInfo u_emlrtBCI = {
    -1,                     /* iFirst */
    -1,                     /* iLast */
    30,                     /* lineNo */
    7,                      /* colNo */
    "X",                    /* aName */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m", /* pName */
    0                 /* checkKind */
};

static emlrtRTEInfo tc_emlrtRTEI = {
    11,                     /* lineNo */
    9,                      /* colNo */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pName */
};

static emlrtRTEInfo uc_emlrtRTEI = {
    12,                     /* lineNo */
    9,                      /* colNo */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pName */
};

static emlrtRTEInfo vc_emlrtRTEI =
    {
        2,        /* lineNo */
        5,        /* colNo */
        "ags2ei", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pName */
};

static emlrtRTEInfo wc_emlrtRTEI = {
    22,                     /* lineNo */
    1,                      /* colNo */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pName */
};

static emlrtRTEInfo xc_emlrtRTEI = {
    25,                     /* lineNo */
    5,                      /* colNo */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pName */
};

static emlrtRTEInfo yc_emlrtRTEI =
    {
        5,        /* lineNo */
        5,        /* colNo */
        "ei2ags", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pName */
};

static emlrtRTEInfo ad_emlrtRTEI = {
    35,                     /* lineNo */
    1,                      /* colNo */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pName */
};

static emlrtRTEInfo bd_emlrtRTEI = {
    1,                      /* lineNo */
    14,                     /* colNo */
    "project_close_points", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\project_"
    "close_points.m" /* pName */
};

static emlrtRTEInfo cd_emlrtRTEI =
    {
        8,        /* lineNo */
        14,       /* colNo */
        "ags2ei", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pName */
};

static emlrtRTEInfo dd_emlrtRTEI =
    {
        6,        /* lineNo */
        15,       /* colNo */
        "ei2ags", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pName */
};

/* Function Definitions */
void project_close_points(
    const emlrtStack *sp, const real_T proj_params_inputRay[5],
    const real_T proj_params_xGalvo[6], const real_T proj_params_yGalvo[6],
    const real_T proj_params_xMirror[5], const real_T proj_params_yMirror[5],
    const real_T proj_params_x_cubic[3], const real_T proj_params_y_cubic[3],
    const emxArray_real_T *dacs, const emxArray_real_T *points_av,
    emxArray_real_T *X)
{
  static const real_T c_y[12] = {-25.4,
                                 0.0,
                                 -3.1106028698342769E-15,
                                 0.0,
                                 -9.0945226376888474E-16,
                                 24.2901408014611,
                                 7.4262412999575131,
                                 0.0,
                                 2.9746843183347857E-15,
                                 7.4262412999575131,
                                 -24.2901408014611,
                                 0.0};
  static const real_T dv2[12] = {0.75,  -0.25, -0.25, -0.25, -0.25, 0.75,
                                 -0.25, -0.25, -0.25, -0.25, 0.75,  -0.25};
  static const real_T B[9] = {-1.0, -0.0, -1.2246467991473532E-16, 0.0,
                              1.0,  -0.0, 1.2246467991473532E-16,  0.0,
                              -1.0};
  static const real_T b_B[9] = {1.0,
                                0.0,
                                0.0,
                                0.0,
                                0.95630475596303544,
                                -0.29237170472273677,
                                0.0,
                                0.29237170472273677,
                                0.95630475596303544};
  static const real_T dv[4] = {6.123233995736766E-17, 0.0, -1.0, 0.0};
  static const real_T dv1[4] = {0.98901586336191682, 0.14780941112961063, 0.0,
                                0.0};
  static const int8_T b_b[16] = {1, 0, 0, 0, 0, 1, 0, 0,
                                 0, 0, 1, 0, 0, 0, 0, 1};
  __m128d r;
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
  emxArray_real_T *b_dacs;
  emxArray_real_T *b_y;
  emxArray_real_T *c_dacs;
  emxArray_real_T *d_y;
  emxArray_real_T *ei_pts;
  emxArray_real_T *u;
  emxArray_real_T *x;
  emxArray_real_T *y;
  real_T Y_ei[12];
  real_T b_Y_ei[12];
  real_T a__1[9];
  real_T b_u[9];
  real_T unusedExpr[9];
  real_T v[9];
  real_T y_tmp[9];
  real_T accumulatedData[3];
  real_T b[3];
  const real_T *dacs_data;
  const real_T *points_av_data;
  real_T alpha1;
  real_T beta1;
  real_T d;
  real_T d1;
  real_T *X_data;
  real_T *b_dacs_data;
  real_T *ei_pts_data;
  real_T *u_data;
  real_T *x_data;
  int32_T b_ei_pts;
  int32_T i;
  int32_T i1;
  int32_T loop_ub;
  int32_T loop_ub_tmp;
  int32_T scalarLB;
  int32_T scalarLB_tmp;
  int32_T vectorUB;
  int32_T vectorUB_tmp;
  char_T TRANSA1;
  char_T TRANSB1;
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
  points_av_data = points_av->data;
  dacs_data = dacs->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  /*  This function is a functional equivalent of av.project_close_points. */
  /*  It estimates the location of points in the AGS projector space. */
  /*  Note: The 'corrbool' feature for DAC correction is not implemented in this
   * version */
  /*  as it relies on projector-specific state not available in the functional
   * parameters. */
  /*  Generate rays using the functional version of calc_rays */
  emxInit_real_T(sp, &b_dacs, 1, &tc_emlrtRTEI);
  loop_ub = dacs->size[0];
  i = b_dacs->size[0];
  b_dacs->size[0] = dacs->size[0];
  emxEnsureCapacity_real_T(sp, b_dacs, i, &tc_emlrtRTEI);
  X_data = b_dacs->data;
  emxInit_real_T(sp, &c_dacs, 1, &uc_emlrtRTEI);
  i = c_dacs->size[0];
  c_dacs->size[0] = dacs->size[0];
  emxEnsureCapacity_real_T(sp, c_dacs, i, &uc_emlrtRTEI);
  b_dacs_data = c_dacs->data;
  for (i = 0; i < loop_ub; i++) {
    X_data[i] = dacs_data[i];
    b_dacs_data[i] = dacs_data[i + dacs->size[0]];
  }
  emxInit_real_T(sp, &x, 2, &bd_emlrtRTEI);
  emxInit_real_T(sp, &u, 2, &bd_emlrtRTEI);
  st.site = &fi_emlrtRSI;
  calc_rays(&st, proj_params_inputRay, proj_params_xGalvo, proj_params_yGalvo,
            proj_params_xMirror, proj_params_yMirror, proj_params_x_cubic,
            proj_params_y_cubic, b_dacs, c_dacs, x, u);
  u_data = u->data;
  x_data = x->data;
  emxFree_real_T(sp, &c_dacs);
  emxFree_real_T(sp, &b_dacs);
  /*  Convert AGS points (in) to EI points (mm) */
  st.site = &gi_emlrtRSI;
  emxInit_real_T(&st, &ei_pts, 2, &wc_emlrtRTEI);
  b_ei_pts = points_av->size[0];
  i = ei_pts->size[0] * ei_pts->size[1];
  ei_pts->size[0] = points_av->size[0];
  ei_pts->size[1] = 3;
  emxEnsureCapacity_real_T(&st, ei_pts, i, &vc_emlrtRTEI);
  ei_pts_data = ei_pts->data;
  loop_ub_tmp = points_av->size[0] * 3;
  scalarLB_tmp = (loop_ub_tmp / 2) << 1;
  vectorUB_tmp = scalarLB_tmp - 2;
  for (i = 0; i <= vectorUB_tmp; i += 2) {
    _mm_storeu_pd(&ei_pts_data[i], _mm_mul_pd(_mm_loadu_pd(&points_av_data[i]),
                                              _mm_set1_pd(25.4)));
  }
  for (i = scalarLB_tmp; i < loop_ub_tmp; i++) {
    ei_pts_data[i] = points_av_data[i] * 25.4;
  }
  /*  Convert to mm */
  b_st.site = &ii_emlrtRSI;
  Rq(dv, unusedExpr);
  b_st.site = &ji_emlrtRSI;
  Rq(dv1, unusedExpr);
  emxInit_real_T(&st, &y, 2, &cd_emlrtRTEI);
  b_dacs_data = y->data;
  b_st.site = &ki_emlrtRSI;
  c_st.site = &gb_emlrtRSI;
  if (ei_pts->size[0] == 0) {
    y->size[0] = 0;
    y->size[1] = 3;
  } else {
    d_st.site = &hb_emlrtRSI;
    e_st.site = &ib_emlrtRSI;
    TRANSB1 = 'N';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)ei_pts->size[0];
    n_t = (ptrdiff_t)3;
    k_t = (ptrdiff_t)3;
    lda_t = (ptrdiff_t)ei_pts->size[0];
    ldb_t = (ptrdiff_t)3;
    ldc_t = (ptrdiff_t)ei_pts->size[0];
    i = y->size[0] * y->size[1];
    y->size[0] = ei_pts->size[0];
    y->size[1] = 3;
    emxEnsureCapacity_real_T(&e_st, y, i, &v_emlrtRTEI);
    b_dacs_data = y->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, &ei_pts_data[0],
          &lda_t, (real_T *)&B[0], &ldb_t, &beta1, &b_dacs_data[0], &ldc_t);
  }
  emxInit_real_T(&st, &b_y, 2, &cd_emlrtRTEI);
  X_data = b_y->data;
  b_st.site = &ki_emlrtRSI;
  c_st.site = &gb_emlrtRSI;
  if (y->size[0] == 0) {
    b_y->size[0] = 0;
    b_y->size[1] = 3;
  } else {
    d_st.site = &hb_emlrtRSI;
    e_st.site = &ib_emlrtRSI;
    TRANSB1 = 'N';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)y->size[0];
    n_t = (ptrdiff_t)3;
    k_t = (ptrdiff_t)3;
    lda_t = (ptrdiff_t)y->size[0];
    ldb_t = (ptrdiff_t)3;
    ldc_t = (ptrdiff_t)y->size[0];
    i = b_y->size[0] * b_y->size[1];
    b_y->size[0] = y->size[0];
    b_y->size[1] = 3;
    emxEnsureCapacity_real_T(&e_st, b_y, i, &v_emlrtRTEI);
    X_data = b_y->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, &b_dacs_data[0],
          &lda_t, (real_T *)&b_B[0], &ldb_t, &beta1, &X_data[0], &ldc_t);
  }
  emxFree_real_T(&c_st, &y);
  loop_ub = b_y->size[0];
  i = ei_pts->size[0] * ei_pts->size[1];
  ei_pts->size[0] = b_y->size[0];
  ei_pts->size[1] = 3;
  emxEnsureCapacity_real_T(&st, ei_pts, i, &wc_emlrtRTEI);
  ei_pts_data = ei_pts->data;
  scalarLB = (loop_ub / 2) << 1;
  vectorUB = scalarLB - 2;
  for (i = 0; i < 3; i++) {
    for (i1 = 0; i1 <= vectorUB; i1 += 2) {
      r = _mm_loadu_pd(&X_data[i1 + b_y->size[0] * i]);
      _mm_storeu_pd(&ei_pts_data[i1 + ei_pts->size[0] * i],
                    _mm_add_pd(r, _mm_set1_pd(proj_params_yMirror[i + 2])));
    }
    for (i1 = scalarLB; i1 < loop_ub; i1++) {
      ei_pts_data[i1 + ei_pts->size[0] * i] =
          X_data[i1 + b_y->size[0] * i] + proj_params_yMirror[i + 2];
    }
  }
  emxFree_real_T(&st, &b_y);
  i = X->size[0] * X->size[1];
  X->size[0] = points_av->size[0];
  X->size[1] = 3;
  emxEnsureCapacity_real_T(sp, X, i, &xc_emlrtRTEI);
  X_data = X->data;
  for (loop_ub = 0; loop_ub < b_ei_pts; loop_ub++) {
    /*  Project points onto the calculated rays */
    if (loop_ub + 1 > ei_pts->size[0]) {
      emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, ei_pts->size[0],
                                    &p_emlrtBCI, (emlrtConstCTX)sp);
    }
    if (loop_ub + 1 > x->size[0]) {
      emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, x->size[0], &q_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    accumulatedData[0] = ei_pts_data[loop_ub] - x_data[loop_ub];
    accumulatedData[1] =
        ei_pts_data[loop_ub + ei_pts->size[0]] - x_data[loop_ub + x->size[0]];
    accumulatedData[2] = ei_pts_data[loop_ub + ei_pts->size[0] * 2] -
                         x_data[loop_ub + x->size[0] * 2];
    if (loop_ub + 1 > u->size[0]) {
      emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, u->size[0], &r_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    b[0] = u_data[loop_ub];
    b[1] = u_data[loop_ub + u->size[0]];
    b[2] = u_data[loop_ub + u->size[0] * 2];
    n_t = (ptrdiff_t)3;
    m_t = (ptrdiff_t)1;
    k_t = (ptrdiff_t)1;
    alpha1 = ddot(&n_t, &accumulatedData[0], &m_t, &b[0], &k_t);
    if (loop_ub + 1 > u->size[0]) {
      emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, u->size[0], &t_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    if (loop_ub + 1 > x->size[0]) {
      emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, x->size[0], &s_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    if (loop_ub + 1 > b_ei_pts) {
      emlrtDynamicBoundsCheckR2012b(loop_ub + 1, 1, b_ei_pts, &u_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    X_data[loop_ub] = x_data[loop_ub] + alpha1 * u_data[loop_ub];
    X_data[loop_ub + X->size[0]] =
        x_data[loop_ub + x->size[0]] + alpha1 * u_data[loop_ub + u->size[0]];
    X_data[loop_ub + X->size[0] * 2] =
        x_data[loop_ub + x->size[0] * 2] +
        alpha1 * u_data[loop_ub + u->size[0] * 2];
    if (*emlrtBreakCheckR2012bFlagVar != 0) {
      emlrtBreakCheckR2012b((emlrtConstCTX)sp);
    }
  }
  emxFree_real_T(sp, &u);
  emxFree_real_T(sp, &x);
  emxFree_real_T(sp, &ei_pts);
  /*  The calculated points 'X' are in EI space (in mm). */
  /*  Now, transform them back to AGS frame in inches. */
  st.site = &hi_emlrtRSI;
  b_st.site = &li_emlrtRSI;
  /*  Convert to mm */
  c_st.site = &ii_emlrtRSI;
  Rq(dv, unusedExpr);
  c_st.site = &ji_emlrtRSI;
  Rq(dv1, unusedExpr);
  r = _mm_set1_pd(25.4);
  for (i = 0; i < 3; i++) {
    __m128d r1;
    i1 = i << 2;
    r1 = _mm_set1_pd(proj_params_yMirror[i + 2]);
    _mm_storeu_pd(&Y_ei[i1],
                  _mm_div_pd(_mm_add_pd(r1, _mm_loadu_pd(&c_y[i1])), r));
    _mm_storeu_pd(&Y_ei[i1 + 2],
                  _mm_div_pd(_mm_add_pd(r1, _mm_loadu_pd(&c_y[i1 + 2])), r));
  }
  b_st.site = &mi_emlrtRSI;
  /*  Assumed nx3 lists */
  /*  w = ones(n,1);  % Weights for points, ones makes it unweighted */
  accumulatedData[0] = c_sumColumnB(Y_ei, 1) / 4.0;
  accumulatedData[1] = c_sumColumnB(Y_ei, 2) / 4.0;
  accumulatedData[2] = c_sumColumnB(Y_ei, 3) / 4.0;
  /*  Compute the centered vectors */
  alpha1 = accumulatedData[0];
  beta1 = accumulatedData[1];
  d = accumulatedData[2];
  for (i = 0; i < 4; i++) {
    b_Y_ei[3 * i] = Y_ei[i] - alpha1;
    b_Y_ei[3 * i + 1] = Y_ei[i + 4] - beta1;
    b_Y_ei[3 * i + 2] = Y_ei[i + 8] - d;
  }
  for (i = 0; i < 3; i++) {
    alpha1 = b_Y_ei[i];
    beta1 = b_Y_ei[i + 3];
    d = b_Y_ei[i + 6];
    d1 = b_Y_ei[i + 9];
    for (i1 = 0; i1 < 4; i1++) {
      loop_ub = i1 << 2;
      Y_ei[i + 3 * i1] =
          ((alpha1 * (real_T)b_b[loop_ub] + beta1 * (real_T)b_b[loop_ub + 1]) +
           d * (real_T)b_b[loop_ub + 2]) +
          d1 * (real_T)b_b[loop_ub + 3];
    }
    alpha1 = Y_ei[i];
    beta1 = Y_ei[i + 3];
    d = Y_ei[i + 6];
    d1 = Y_ei[i + 9];
    for (i1 = 0; i1 < 3; i1++) {
      loop_ub = i1 << 2;
      unusedExpr[i + 3 * i1] =
          ((alpha1 * dv2[loop_ub] + beta1 * dv2[loop_ub + 1]) +
           d * dv2[loop_ub + 2]) +
          d1 * dv2[loop_ub + 3];
    }
  }
  c_st.site = &oi_emlrtRSI;
  svd(&c_st, unusedExpr, b_u, a__1, v);
  /*  Store answers in the array */
  /*  Determinant correction */
  for (i = 0; i < 9; i++) {
    unusedExpr[i] = iv[i];
  }
  for (i = 0; i < 3; i++) {
    y_tmp[3 * i] = b_u[i];
    y_tmp[3 * i + 1] = b_u[i + 3];
    y_tmp[3 * i + 2] = b_u[i + 6];
  }
  for (i = 0; i < 3; i++) {
    alpha1 = v[i];
    beta1 = v[i + 3];
    d = v[i + 6];
    for (i1 = 0; i1 < 3; i1++) {
      b_u[i + 3 * i1] = (alpha1 * y_tmp[3 * i1] + beta1 * y_tmp[3 * i1 + 1]) +
                        d * y_tmp[3 * i1 + 2];
    }
  }
  c_st.site = &pi_emlrtRSI;
  unusedExpr[8] = det(&c_st, b_u);
  for (i = 0; i < 3; i++) {
    alpha1 = v[i];
    beta1 = v[i + 3];
    d = v[i + 6];
    for (i1 = 0; i1 < 3; i1++) {
      b_u[i + 3 * i1] =
          (alpha1 * unusedExpr[3 * i1] + beta1 * unusedExpr[3 * i1 + 1]) +
          d * unusedExpr[3 * i1 + 2];
    }
    alpha1 = 0.0;
    beta1 = b_u[i];
    d = b_u[i + 3];
    d1 = b_u[i + 6];
    for (i1 = 0; i1 < 3; i1++) {
      real_T d2;
      d2 = (beta1 * y_tmp[3 * i1] + d * y_tmp[3 * i1 + 1]) +
           d1 * y_tmp[3 * i1 + 2];
      a__1[i + 3 * i1] = d2;
      alpha1 += d2 * accumulatedData[i1];
    }
    b[i] = 0.25 - alpha1;
  }
  i = X->size[0] * X->size[1];
  X->size[1] = 3;
  emxEnsureCapacity_real_T(&st, X, i, &yc_emlrtRTEI);
  X_data = X->data;
  for (i = 0; i <= vectorUB_tmp; i += 2) {
    r = _mm_loadu_pd(&X_data[i]);
    _mm_storeu_pd(&X_data[i], _mm_div_pd(r, _mm_set1_pd(25.4)));
  }
  for (i = scalarLB_tmp; i < loop_ub_tmp; i++) {
    X_data[i] /= 25.4;
  }
  emxInit_real_T(&st, &d_y, 2, &dd_emlrtRTEI);
  b_st.site = &ni_emlrtRSI;
  c_st.site = &gb_emlrtRSI;
  l_mtimes(&c_st, a__1, X, d_y);
  b_dacs_data = d_y->data;
  loop_ub = d_y->size[1];
  i = X->size[0] * X->size[1];
  X->size[0] = d_y->size[1];
  X->size[1] = 3;
  emxEnsureCapacity_real_T(&st, X, i, &ad_emlrtRTEI);
  X_data = X->data;
  for (i = 0; i < 3; i++) {
    for (i1 = 0; i1 < loop_ub; i1++) {
      X_data[i1 + X->size[0] * i] = b_dacs_data[i + 3 * i1] + b[i];
    }
  }
  emxFree_real_T(&st, &d_y);
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
}

/* End of code generation (project_close_points.c) */
