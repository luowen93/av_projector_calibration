/*
 * sum.c
 *
 * Code generation for function 'sum'
 *
 */

/* Include files */
#include "sum.h"
#include "eml_int_forloop_overflow_check.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "rt_nonfinite.h"
#include <emmintrin.h>

/* Variable Definitions */
static emlrtRSInfo og_emlrtRSI = {
    112,                /* lineNo */
    "blockedSummation", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\datafun\\private\\blocke"
    "dSummation.m" /* pathName */
};

static emlrtRSInfo pg_emlrtRSI = {
    173,                /* lineNo */
    "colMajorFlatIter", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\datafun\\private\\blocke"
    "dSummation.m" /* pathName */
};

static emlrtRSInfo qg_emlrtRSI = {
    192,                /* lineNo */
    "colMajorFlatIter", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\datafun\\private\\blocke"
    "dSummation.m" /* pathName */
};

static emlrtRTEInfo oc_emlrtRTEI = {
    146,                /* lineNo */
    24,                 /* colNo */
    "blockedSummation", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\datafun\\private\\blocke"
    "dSummation.m" /* pName */
};

/* Function Definitions */
void sum(const emlrtStack *sp, const emxArray_real_T *x, emxArray_real_T *y)
{
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack f_st;
  emlrtStack st;
  const real_T *x_data;
  real_T *y_data;
  int32_T k;
  int32_T xj;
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
  st.site = &mg_emlrtRSI;
  b_st.site = &ng_emlrtRSI;
  c_st.site = &cg_emlrtRSI;
  if (x->size[0] == 0) {
    y->size[0] = 0;
  } else {
    int32_T scalarLB;
    int32_T vectorUB;
    int32_T vstride_tmp;
    d_st.site = &og_emlrtRSI;
    vstride_tmp = x->size[0];
    scalarLB = y->size[0];
    y->size[0] = x->size[0];
    emxEnsureCapacity_real_T(&d_st, y, scalarLB, &oc_emlrtRTEI);
    y_data = y->data;
    e_st.site = &pg_emlrtRSI;
    if (x->size[0] > 2147483646) {
      f_st.site = &cb_emlrtRSI;
      check_forloop_overflow_error(&f_st);
    }
    for (xj = 0; xj < vstride_tmp; xj++) {
      y_data[xj] = x_data[xj];
    }
    scalarLB = (vstride_tmp / 2) << 1;
    vectorUB = scalarLB - 2;
    for (k = 0; k < 2; k++) {
      int32_T xoffset;
      xoffset = (k + 1) * vstride_tmp;
      e_st.site = &qg_emlrtRSI;
      for (xj = 0; xj <= vectorUB; xj += 2) {
        __m128d r;
        r = _mm_loadu_pd(&y_data[xj]);
        _mm_storeu_pd(&y_data[xj],
                      _mm_add_pd(r, _mm_loadu_pd(&x_data[xoffset + xj])));
      }
      for (xj = scalarLB; xj < vstride_tmp; xj++) {
        y_data[xj] += x_data[xoffset + xj];
      }
    }
  }
}

/* End of code generation (sum.c) */
