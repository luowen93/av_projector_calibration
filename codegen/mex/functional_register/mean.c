/*
 * mean.c
 *
 * Code generation for function 'mean'
 *
 */

/* Include files */
#include "mean.h"
#include "combineVectorElements.h"
#include "functional_register_data.h"
#include "functional_register_types.h"
#include "rt_nonfinite.h"
#include <emmintrin.h>

/* Function Definitions */
void mean(const emlrtStack *sp, const emxArray_real_T *x, real_T y[3])
{
  __m128d r;
  emlrtStack st;
  st.prev = sp;
  st.tls = sp->tls;
  if (x->size[0] == 1) {
    emlrtErrorWithMessageIdR2018a(sp, &b_emlrtRTEI,
                                  "Coder:toolbox:autoDimIncompatibility",
                                  "Coder:toolbox:autoDimIncompatibility", 0);
  }
  st.site = &bg_emlrtRSI;
  combineVectorElements(&st, x, y);
  r = _mm_loadu_pd(&y[0]);
  _mm_storeu_pd(&y[0], _mm_div_pd(r, _mm_set1_pd(x->size[0])));
  y[2] /= (real_T)x->size[0];
}

/* End of code generation (mean.c) */
