/*
 * norm.c
 *
 * Code generation for function 'norm'
 *
 */

/* Include files */
#include "norm.h"
#include "eml_int_forloop_overflow_check.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "rt_nonfinite.h"
#include "blas.h"
#include "lapacke.h"
#include "mwmathutil.h"
#include <stddef.h>

/* Variable Definitions */
static emlrtRSInfo bi_emlrtRSI = {
    119,    /* lineNo */
    "norm", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\norm.m" /* pathName
                                                                        */
};

static emlrtRSInfo ci_emlrtRSI = {
    148,        /* lineNo */
    "mat2norm", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\norm.m" /* pathName
                                                                        */
};

static emlrtRSInfo di_emlrtRSI = {
    156,        /* lineNo */
    "mat2norm", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\norm.m" /* pathName
                                                                        */
};

static emlrtRSInfo ei_emlrtRSI = {
    28,    /* lineNo */
    "svd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\svd.m" /* pathName
                                                                          */
};

static emlrtRTEInfo sc_emlrtRTEI = {
    31,       /* lineNo */
    33,       /* colNo */
    "xgesvd", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgesvd.m" /* pName */
};

/* Function Definitions */
real_T b_norm(const real_T x[3])
{
  real_T absxk;
  real_T scale;
  real_T t;
  real_T y;
  scale = 3.3121686421112381E-170;
  absxk = muDoubleScalarAbs(x[0]);
  if (absxk > 3.3121686421112381E-170) {
    y = 1.0;
    scale = absxk;
  } else {
    t = absxk / 3.3121686421112381E-170;
    y = t * t;
  }
  absxk = muDoubleScalarAbs(x[1]);
  if (absxk > scale) {
    t = scale / absxk;
    y = y * t * t + 1.0;
    scale = absxk;
  } else {
    t = absxk / scale;
    y += t * t;
  }
  absxk = muDoubleScalarAbs(x[2]);
  if (absxk > scale) {
    t = scale / absxk;
    y = y * t * t + 1.0;
    scale = absxk;
  } else {
    t = absxk / scale;
    y += t * t;
  }
  return scale * muDoubleScalarSqrt(y);
}

real_T c_norm(const emlrtStack *sp, const emxArray_real_T *x)
{
  ptrdiff_t incx_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack f_st;
  emlrtStack st;
  emxArray_real_T *A;
  real_T s_data[2];
  const real_T *x_data;
  real_T absx;
  real_T y;
  real_T *A_data;
  int32_T i;
  int32_T j;
  boolean_T MATRIX_INPUT_AND_P_IS_TWO;
  boolean_T VECTOR_INPUT_AND_P_IS_NUMERIC;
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
  f_st.prev = &e_st;
  f_st.tls = e_st.tls;
  x_data = x->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  VECTOR_INPUT_AND_P_IS_NUMERIC = false;
  MATRIX_INPUT_AND_P_IS_TWO = false;
  if (x->size[0] == 1) {
    VECTOR_INPUT_AND_P_IS_NUMERIC = true;
  } else {
    MATRIX_INPUT_AND_P_IS_TWO = true;
  }
  if (x->size[0] == 0) {
    y = 0.0;
  } else if (MATRIX_INPUT_AND_P_IS_TWO) {
    int32_T n_tmp;
    st.site = &bi_emlrtRSI;
    n_tmp = x->size[0];
    y = 0.0;
    VECTOR_INPUT_AND_P_IS_NUMERIC = (x->size[0] > 2147483646);
    for (j = 0; j < 2; j++) {
      b_st.site = &ci_emlrtRSI;
      if (VECTOR_INPUT_AND_P_IS_NUMERIC) {
        c_st.site = &cb_emlrtRSI;
        check_forloop_overflow_error(&c_st);
      }
      for (i = 0; i < n_tmp; i++) {
        absx = muDoubleScalarAbs(x_data[i + x->size[0] * j]);
        if (muDoubleScalarIsNaN(absx) || (absx > y)) {
          y = absx;
        }
      }
    }
    if ((!muDoubleScalarIsInf(y)) && (!muDoubleScalarIsNaN(y))) {
      b_st.site = &di_emlrtRSI;
      c_st.site = &ei_emlrtRSI;
      d_st.site = &ch_emlrtRSI;
      e_st.site = &of_emlrtRSI;
      emxInit_real_T(&e_st, &A, 2, &sc_emlrtRTEI);
      j = A->size[0] * A->size[1];
      A->size[0] = x->size[0];
      A->size[1] = 2;
      emxEnsureCapacity_real_T(&e_st, A, j, &sc_emlrtRTEI);
      A_data = A->data;
      n_tmp = x->size[0] << 1;
      for (j = 0; j < n_tmp; j++) {
        A_data[j] = x_data[j];
      }
      n_t = LAPACKE_dgesvd(102, 'N', 'N', (ptrdiff_t)x->size[0], (ptrdiff_t)2,
                           &A_data[0], (ptrdiff_t)x->size[0], &s_data[0], NULL,
                           (ptrdiff_t)1, NULL, (ptrdiff_t)1, &absx);
      emxFree_real_T(&e_st, &A);
      f_st.site = &pf_emlrtRSI;
      if ((int32_T)n_t < 0) {
        if ((int32_T)n_t == -1010) {
          emlrtErrorWithMessageIdR2018a(&f_st, &g_emlrtRTEI, "MATLAB:nomem",
                                        "MATLAB:nomem", 0);
        } else {
          emlrtErrorWithMessageIdR2018a(&f_st, &h_emlrtRTEI,
                                        "Coder:toolbox:LAPACKCallErrorInfo",
                                        "Coder:toolbox:LAPACKCallErrorInfo", 5,
                                        4, 14, &cv[0], 12, (int32_T)n_t);
        }
      }
      if ((int32_T)n_t > 0) {
        emlrtErrorWithMessageIdR2018a(&c_st, &j_emlrtRTEI,
                                      "Coder:MATLAB:svd_NoConvergence",
                                      "Coder:MATLAB:svd_NoConvergence", 0);
      }
      y = s_data[0];
    }
  } else if (VECTOR_INPUT_AND_P_IS_NUMERIC) {
    int32_T n_tmp;
    n_tmp = x->size[0] << 1;
    if (n_tmp < 1) {
      y = 0.0;
    } else {
      n_t = (ptrdiff_t)n_tmp;
      incx_t = (ptrdiff_t)1;
      y = dnrm2(&n_t, (real_T *)&x_data[0], &incx_t);
    }
  } else {
    y = rtNaN;
  }
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
  return y;
}

real_T d_norm(const emlrtStack *sp, const emxArray_real_T *x)
{
  ptrdiff_t incx_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack f_st;
  emlrtStack st;
  emxArray_real_T *A;
  real_T s_data[3];
  real_T superb_data[2];
  const real_T *x_data;
  real_T y;
  real_T *A_data;
  int32_T i;
  int32_T n_tmp;
  boolean_T MATRIX_INPUT_AND_P_IS_TWO;
  boolean_T VECTOR_INPUT_AND_P_IS_NUMERIC;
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
  f_st.prev = &e_st;
  f_st.tls = e_st.tls;
  x_data = x->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  VECTOR_INPUT_AND_P_IS_NUMERIC = false;
  MATRIX_INPUT_AND_P_IS_TWO = false;
  if (x->size[0] == 1) {
    VECTOR_INPUT_AND_P_IS_NUMERIC = true;
  } else {
    MATRIX_INPUT_AND_P_IS_TWO = true;
  }
  if (x->size[0] == 0) {
    y = 0.0;
  } else if (MATRIX_INPUT_AND_P_IS_TWO) {
    int32_T m_tmp;
    st.site = &bi_emlrtRSI;
    m_tmp = x->size[0];
    y = 0.0;
    VECTOR_INPUT_AND_P_IS_NUMERIC = (x->size[0] > 2147483646);
    for (n_tmp = 0; n_tmp < 3; n_tmp++) {
      b_st.site = &ci_emlrtRSI;
      if (VECTOR_INPUT_AND_P_IS_NUMERIC) {
        c_st.site = &cb_emlrtRSI;
        check_forloop_overflow_error(&c_st);
      }
      for (i = 0; i < m_tmp; i++) {
        real_T absx;
        absx = muDoubleScalarAbs(x_data[i + x->size[0] * n_tmp]);
        if (muDoubleScalarIsNaN(absx) || (absx > y)) {
          y = absx;
        }
      }
    }
    if ((!muDoubleScalarIsInf(y)) && (!muDoubleScalarIsNaN(y))) {
      b_st.site = &di_emlrtRSI;
      c_st.site = &ei_emlrtRSI;
      d_st.site = &ch_emlrtRSI;
      e_st.site = &of_emlrtRSI;
      emxInit_real_T(&e_st, &A, 2, &sc_emlrtRTEI);
      i = A->size[0] * A->size[1];
      A->size[0] = x->size[0];
      A->size[1] = 3;
      emxEnsureCapacity_real_T(&e_st, A, i, &sc_emlrtRTEI);
      A_data = A->data;
      n_tmp = x->size[0] * 3;
      for (i = 0; i < n_tmp; i++) {
        A_data[i] = x_data[i];
      }
      n_t = LAPACKE_dgesvd(102, 'N', 'N', (ptrdiff_t)x->size[0], (ptrdiff_t)3,
                           &A_data[0], (ptrdiff_t)x->size[0], &s_data[0], NULL,
                           (ptrdiff_t)1, NULL, (ptrdiff_t)1, &superb_data[0]);
      emxFree_real_T(&e_st, &A);
      f_st.site = &pf_emlrtRSI;
      if ((int32_T)n_t < 0) {
        if ((int32_T)n_t == -1010) {
          emlrtErrorWithMessageIdR2018a(&f_st, &g_emlrtRTEI, "MATLAB:nomem",
                                        "MATLAB:nomem", 0);
        } else {
          emlrtErrorWithMessageIdR2018a(&f_st, &h_emlrtRTEI,
                                        "Coder:toolbox:LAPACKCallErrorInfo",
                                        "Coder:toolbox:LAPACKCallErrorInfo", 5,
                                        4, 14, &cv[0], 12, (int32_T)n_t);
        }
      }
      if ((int32_T)n_t > 0) {
        emlrtErrorWithMessageIdR2018a(&c_st, &j_emlrtRTEI,
                                      "Coder:MATLAB:svd_NoConvergence",
                                      "Coder:MATLAB:svd_NoConvergence", 0);
      }
      y = s_data[0];
    }
  } else if (VECTOR_INPUT_AND_P_IS_NUMERIC) {
    n_tmp = x->size[0] * 3;
    if (n_tmp < 1) {
      y = 0.0;
    } else {
      n_t = (ptrdiff_t)n_tmp;
      incx_t = (ptrdiff_t)1;
      y = dnrm2(&n_t, (real_T *)&x_data[0], &incx_t);
    }
  } else {
    y = rtNaN;
  }
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
  return y;
}

/* End of code generation (norm.c) */
