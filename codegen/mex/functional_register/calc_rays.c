/*
 * calc_rays.c
 *
 * Code generation for function 'calc_rays'
 *
 */

/* Include files */
#include "calc_rays.h"
#include "Rq.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "rt_nonfinite.h"
#include "blas.h"
#include "mwmathutil.h"
#include <emmintrin.h>
#include <stddef.h>

/* Variable Definitions */
static emlrtBCInfo emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    37,          /* lineNo */
    15,          /* colNo */
    "x_arr",     /* aName */
    "calc_rays", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\calc_"
    "rays.m", /* pName */
    0         /* checkKind */
};

static emlrtBCInfo b_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    38,          /* lineNo */
    15,          /* colNo */
    "u_arr",     /* aName */
    "calc_rays", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\calc_"
    "rays.m", /* pName */
    0         /* checkKind */
};

static emlrtBCInfo c_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    18,          /* lineNo */
    26,          /* colNo */
    "rawx",      /* aName */
    "calc_rays", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\calc_"
    "rays.m", /* pName */
    0         /* checkKind */
};

static emlrtBCInfo d_emlrtBCI = {
    -1,          /* iFirst */
    -1,          /* iLast */
    19,          /* lineNo */
    26,          /* colNo */
    "rawy",      /* aName */
    "calc_rays", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\calc_"
    "rays.m", /* pName */
    0         /* checkKind */
};

static emlrtRTEInfo jb_emlrtRTEI = {
    9,           /* lineNo */
    13,          /* colNo */
    "calc_rays", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\calc_"
    "rays.m" /* pName */
};

/* Function Definitions */
void calc_rays(const emlrtStack *sp, const real_T proj_params_inputRay[5],
               const real_T proj_params_xGalvo[6],
               const real_T proj_params_yGalvo[6],
               const real_T proj_params_xMirror[5],
               const real_T proj_params_yMirror[5],
               const real_T proj_params_x_cubic[3],
               const real_T proj_params_y_cubic[3], const emxArray_real_T *xDAC,
               const emxArray_real_T *yDAC, emxArray_real_T *x_arr,
               emxArray_real_T *u_arr)
{
  ptrdiff_t b_incx_t;
  ptrdiff_t b_incy_t;
  ptrdiff_t b_n_t;
  ptrdiff_t c_incx_t;
  ptrdiff_t c_incy_t;
  ptrdiff_t c_n_t;
  ptrdiff_t d_incx_t;
  ptrdiff_t d_incy_t;
  ptrdiff_t d_n_t;
  ptrdiff_t e_incx_t;
  ptrdiff_t e_incy_t;
  ptrdiff_t e_n_t;
  ptrdiff_t f_incx_t;
  ptrdiff_t f_incy_t;
  ptrdiff_t f_n_t;
  ptrdiff_t g_incx_t;
  ptrdiff_t g_incy_t;
  ptrdiff_t g_n_t;
  ptrdiff_t h_incx_t;
  ptrdiff_t h_incy_t;
  ptrdiff_t h_n_t;
  ptrdiff_t incx_t;
  ptrdiff_t incy_t;
  ptrdiff_t n_t;
  real_T b_n1[4];
  real_T n1[3];
  real_T n1_r[3];
  real_T n2_r[3];
  real_T pX_r[3];
  real_T pY_r[3];
  real_T u[3];
  const real_T *xDAC_data;
  const real_T *yDAC_data;
  real_T d;
  real_T d1;
  real_T d2;
  real_T d3;
  real_T n2_idx_0;
  real_T n2_idx_1;
  real_T n2_idx_2;
  real_T n_tmp = 0.0;
  real_T ux_idx_0;
  real_T ux_idx_1;
  real_T uy_idx_0;
  real_T uy_idx_1;
  real_T xnorm;
  real_T *u_arr_data;
  real_T *x_arr_data;
  int32_T b_i;
  int32_T i;
  int32_T i1;
  yDAC_data = yDAC->data;
  xDAC_data = xDAC->data;
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  xnorm = muDoubleScalarSin(proj_params_xGalvo[2]);
  d = muDoubleScalarCos(proj_params_xGalvo[2]);
  ux_idx_0 = xnorm * muDoubleScalarCos(proj_params_xGalvo[1]);
  ux_idx_1 = xnorm * muDoubleScalarSin(proj_params_xGalvo[1]);
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  xnorm = muDoubleScalarSin(proj_params_yGalvo[2]);
  d1 = muDoubleScalarCos(proj_params_yGalvo[2]);
  uy_idx_0 = xnorm * muDoubleScalarCos(proj_params_yGalvo[1]);
  uy_idx_1 = xnorm * muDoubleScalarSin(proj_params_yGalvo[1]);
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  xnorm = muDoubleScalarSin(proj_params_xMirror[1]);
  n1[0] = xnorm * muDoubleScalarCos(proj_params_xMirror[0]);
  n1[1] = xnorm * muDoubleScalarSin(proj_params_xMirror[0]);
  n1[2] = muDoubleScalarCos(proj_params_xMirror[1]);
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  xnorm = muDoubleScalarSin(proj_params_yMirror[1]);
  n2_idx_0 = xnorm * muDoubleScalarCos(proj_params_yMirror[0]);
  n2_idx_1 = xnorm * muDoubleScalarSin(proj_params_yMirror[0]);
  n2_idx_2 = muDoubleScalarCos(proj_params_yMirror[1]);
  i = xDAC->size[0];
  i1 = x_arr->size[0] * x_arr->size[1];
  x_arr->size[0] = xDAC->size[0];
  x_arr->size[1] = 3;
  emxEnsureCapacity_real_T(sp, x_arr, i1, &jb_emlrtRTEI);
  x_arr_data = x_arr->data;
  i1 = u_arr->size[0] * u_arr->size[1];
  u_arr->size[0] = xDAC->size[0];
  u_arr->size[1] = 3;
  emxEnsureCapacity_real_T(sp, u_arr, i1, &jb_emlrtRTEI);
  u_arr_data = u_arr->data;
  if (i - 1 >= 0) {
    n_tmp = muDoubleScalarSin(proj_params_inputRay[1]);
    d2 = proj_params_xMirror[4] - proj_params_xGalvo[5];
    n_t = (ptrdiff_t)3;
    incx_t = (ptrdiff_t)1;
    incy_t = (ptrdiff_t)1;
    b_n_t = (ptrdiff_t)3;
    b_incx_t = (ptrdiff_t)1;
    b_incy_t = (ptrdiff_t)1;
    c_n_t = (ptrdiff_t)3;
    c_incx_t = (ptrdiff_t)1;
    c_incy_t = (ptrdiff_t)1;
    d_n_t = (ptrdiff_t)3;
    d_incx_t = (ptrdiff_t)1;
    d_incy_t = (ptrdiff_t)1;
    d3 = proj_params_yMirror[4] - proj_params_yGalvo[5];
    e_n_t = (ptrdiff_t)3;
    e_incx_t = (ptrdiff_t)1;
    e_incy_t = (ptrdiff_t)1;
    f_n_t = (ptrdiff_t)3;
    f_incx_t = (ptrdiff_t)1;
    f_incy_t = (ptrdiff_t)1;
    g_n_t = (ptrdiff_t)3;
    g_incx_t = (ptrdiff_t)1;
    g_incy_t = (ptrdiff_t)1;
    h_n_t = (ptrdiff_t)3;
    h_incx_t = (ptrdiff_t)1;
    h_incy_t = (ptrdiff_t)1;
  }
  for (b_i = 0; b_i < i; b_i++) {
    real_T RTx[12];
    real_T RTy[12];
    real_T dv[9];
    real_T a;
    real_T b_a;
    real_T theta;
    real_T ynorm;
    int32_T RTx_tmp;
    /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
    u[0] = n_tmp * muDoubleScalarCos(proj_params_inputRay[0]);
    u[1] = n_tmp * muDoubleScalarSin(proj_params_inputRay[0]);
    u[2] = muDoubleScalarCos(proj_params_inputRay[1]);
    if (b_i + 1 > i) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, i, &c_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    xnorm = xDAC_data[b_i] / 32768.0;
    if (b_i + 1 > yDAC->size[0]) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, yDAC->size[0], &d_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    ynorm = yDAC_data[b_i] / 32768.0;
    theta = ((proj_params_x_cubic[0] * xnorm +
              proj_params_x_cubic[1] * (xnorm * xnorm)) +
             proj_params_x_cubic[2] * muDoubleScalarPower(xnorm, 3.0)) *
            32768.0 * proj_params_xGalvo[0];
    xnorm = ((proj_params_y_cubic[0] * ynorm +
              proj_params_y_cubic[1] * (ynorm * ynorm)) +
             proj_params_y_cubic[2] * muDoubleScalarPower(ynorm, 3.0)) *
            32768.0 * proj_params_yGalvo[0];
    ynorm = muDoubleScalarSin(theta / 2.0);
    b_n1[0] = muDoubleScalarCos(theta / 2.0);
    b_n1[1] = ux_idx_0 * ynorm;
    b_n1[2] = ux_idx_1 * ynorm;
    b_n1[3] = d * ynorm;
    Rq(b_n1, dv);
    for (i1 = 0; i1 < 3; i1++) {
      RTx_tmp = i1 << 2;
      RTx[RTx_tmp] = dv[3 * i1];
      RTx[RTx_tmp + 1] = dv[3 * i1 + 1];
      RTx[RTx_tmp + 2] = dv[3 * i1 + 2];
      RTx[RTx_tmp + 3] = proj_params_xGalvo[i1 + 3];
    }
    ynorm = muDoubleScalarSin(xnorm / 2.0);
    b_n1[0] = muDoubleScalarCos(xnorm / 2.0);
    b_n1[1] = uy_idx_0 * ynorm;
    b_n1[2] = uy_idx_1 * ynorm;
    b_n1[3] = d1 * ynorm;
    Rq(b_n1, dv);
    for (i1 = 0; i1 < 3; i1++) {
      RTx_tmp = i1 << 2;
      RTy[RTx_tmp] = dv[3 * i1];
      RTy[RTx_tmp + 1] = dv[3 * i1 + 1];
      RTy[RTx_tmp + 2] = dv[3 * i1 + 2];
      RTy[RTx_tmp + 3] = proj_params_yGalvo[i1 + 3];
      b_n1[i1] = n1[i1];
    }
    xnorm = b_n1[0];
    ynorm = b_n1[1];
    theta = b_n1[2];
    for (i1 = 0; i1 < 3; i1++) {
      RTx_tmp = i1 << 2;
      n1_r[i1] = ((xnorm * RTx[RTx_tmp] + ynorm * RTx[RTx_tmp + 1]) +
                  theta * RTx[RTx_tmp + 2]) +
                 0.0 * RTx[RTx_tmp + 3];
    }
    _mm_storeu_pd(&b_n1[0], _mm_sub_pd(_mm_loadu_pd(&proj_params_xMirror[2]),
                                       _mm_loadu_pd(&proj_params_xGalvo[3])));
    xnorm = b_n1[0];
    ynorm = b_n1[1];
    for (i1 = 0; i1 < 3; i1++) {
      RTx_tmp = i1 << 2;
      n2_r[i1] = ((n2_idx_0 * RTy[RTx_tmp] + n2_idx_1 * RTy[RTx_tmp + 1]) +
                  n2_idx_2 * RTy[RTx_tmp + 2]) +
                 0.0 * RTy[RTx_tmp + 3];
      pX_r[i1] = ((xnorm * RTx[RTx_tmp] + ynorm * RTx[RTx_tmp + 1]) +
                  d2 * RTx[RTx_tmp + 2]) +
                 RTx[RTx_tmp + 3];
    }
    _mm_storeu_pd(&b_n1[0], _mm_sub_pd(_mm_loadu_pd(&proj_params_yMirror[2]),
                                       _mm_loadu_pd(&proj_params_yGalvo[3])));
    /*  Calculate intersection of line and plane */
    theta = ddot(&n_t, &pX_r[0], &incx_t, &n1_r[0], &incy_t);
    xnorm = ddot(&b_n_t, (real_T *)&proj_params_inputRay[2], &b_incx_t,
                 &n1_r[0], &b_incy_t);
    ynorm = ddot(&c_n_t, &u[0], &c_incx_t, &n1_r[0], &c_incy_t);
    a = (theta - xnorm) / ynorm;
    /*  Reflect vector across normal n */
    theta = ddot(&d_n_t, &u[0], &d_incx_t, &n1_r[0], &d_incy_t);
    b_a = 2.0 * theta;
    xnorm = b_n1[0];
    ynorm = b_n1[1];
    for (i1 = 0; i1 < 3; i1++) {
      RTx_tmp = i1 << 2;
      pY_r[i1] = ((xnorm * RTy[RTx_tmp] + ynorm * RTy[RTx_tmp + 1]) +
                  d3 * RTy[RTx_tmp + 2]) +
                 RTy[RTx_tmp + 3];
      theta = u[i1];
      pX_r[i1] = proj_params_inputRay[i1 + 2] + a * theta;
      theta -= b_a * n1_r[i1];
      u[i1] = theta;
    }
    /*  Calculate intersection of line and plane */
    theta = ddot(&e_n_t, &pY_r[0], &e_incx_t, &n2_r[0], &e_incy_t);
    xnorm = ddot(&f_n_t, &pX_r[0], &f_incx_t, &n2_r[0], &f_incy_t);
    ynorm = ddot(&g_n_t, &u[0], &g_incx_t, &n2_r[0], &g_incy_t);
    a = (theta - xnorm) / ynorm;
    if (b_i + 1 > i) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, i, &emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    x_arr_data[b_i] = pX_r[0] + a * u[0];
    x_arr_data[b_i + x_arr->size[0]] = pX_r[1] + a * u[1];
    x_arr_data[b_i + x_arr->size[0] * 2] = pX_r[2] + a * u[2];
    /*  Reflect vector across normal n */
    theta = ddot(&h_n_t, &u[0], &h_incx_t, &n2_r[0], &h_incy_t);
    a = 2.0 * theta;
    if (b_i + 1 > i) {
      emlrtDynamicBoundsCheckR2012b(b_i + 1, 1, i, &b_emlrtBCI,
                                    (emlrtConstCTX)sp);
    }
    u_arr_data[b_i] = u[0] - a * n2_r[0];
    u_arr_data[b_i + u_arr->size[0]] = u[1] - a * n2_r[1];
    u_arr_data[b_i + u_arr->size[0] * 2] = u[2] - a * n2_r[2];
    if (*emlrtBreakCheckR2012bFlagVar != 0) {
      emlrtBreakCheckR2012b((emlrtConstCTX)sp);
    }
  }
}

/* End of code generation (calc_rays.c) */
