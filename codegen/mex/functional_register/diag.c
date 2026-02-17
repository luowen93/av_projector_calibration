/*
 * diag.c
 *
 * Code generation for function 'diag'
 *
 */

/* Include files */
#include "diag.h"
#include "eml_int_forloop_overflow_check.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "rt_nonfinite.h"

/* Variable Definitions */
static emlrtRSInfo yg_emlrtRSI = {
    90,     /* lineNo */
    "diag", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\elmat\\diag.m" /* pathName
                                                                       */
};

static emlrtRTEInfo rc_emlrtRTEI = {
    82,     /* lineNo */
    5,      /* colNo */
    "diag", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\elmat\\diag.m" /* pName
                                                                       */
};

/* Function Definitions */
void diag(const emlrtStack *sp, const emxArray_real_T *v, emxArray_real_T *d)
{
  emlrtStack b_st;
  emlrtStack st;
  real_T *d_data;
  int32_T i;
  int32_T loop_ub_tmp;
  int32_T nv_tmp;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  nv_tmp = v->size[0];
  i = d->size[0] * d->size[1];
  d->size[0] = v->size[0];
  d->size[1] = v->size[0];
  emxEnsureCapacity_real_T(sp, d, i, &rc_emlrtRTEI);
  d_data = d->data;
  loop_ub_tmp = v->size[0] * v->size[0];
  for (i = 0; i < loop_ub_tmp; i++) {
    d_data[i] = 0.0;
  }
  st.site = &yg_emlrtRSI;
  if (v->size[0] > 2147483646) {
    b_st.site = &cb_emlrtRSI;
    check_forloop_overflow_error(&b_st);
  }
  for (loop_ub_tmp = 0; loop_ub_tmp < nv_tmp; loop_ub_tmp++) {
    d_data[loop_ub_tmp + d->size[0] * loop_ub_tmp] = 1.0;
  }
}

/* End of code generation (diag.c) */
