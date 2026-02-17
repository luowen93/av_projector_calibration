/*
 * rand.c
 *
 * Code generation for function 'rand'
 *
 */

/* Include files */
#include "rand.h"
#include "rt_nonfinite.h"
#include "mwmathutil.h"

/* Variable Definitions */
static emlrtRSInfo xe_emlrtRSI = {
    103,    /* lineNo */
    "rand", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\randfun\\rand.m" /* pathName
                                                                         */
};

static emlrtRSInfo ye_emlrtRSI = {
    104,    /* lineNo */
    "rand", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\randfun\\rand.m" /* pathName
                                                                         */
};

static emlrtRSInfo af_emlrtRSI = {
    20,                /* lineNo */
    "zerosWithChecks", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
    "internal\\zerosWithChecks.m" /* pathName */
};

static emlrtRTEInfo i_emlrtRTEI = {
    13,              /* lineNo */
    27,              /* colNo */
    "mustBeInteger", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\validators\\mustBeIntege"
    "r.m" /* pName */
};

/* Function Definitions */
int32_T b_rand(const emlrtStack *sp, real_T varargin_1, real_T r_data[])
{
  emlrtStack b_st;
  emlrtStack st;
  int32_T r_size;
  st.prev = sp;
  st.tls = sp->tls;
  st.site = &xe_emlrtRSI;
  b_st.prev = &st;
  b_st.tls = st.tls;
  b_st.site = &af_emlrtRSI;
  if (muDoubleScalarIsInf(varargin_1) || muDoubleScalarIsNaN(varargin_1) ||
      (!(varargin_1 == varargin_1))) {
    emlrtErrorWithMessageIdR2018a(&b_st, &i_emlrtRTEI,
                                  "MATLAB:validators:mustBeInteger",
                                  "MATLAB:validators:mustBeInteger", 0);
  }
  r_size = (int32_T)varargin_1;
  st.site = &ye_emlrtRSI;
  emlrtRandu(&r_data[0], (int32_T)varargin_1);
  return r_size;
}

/* End of code generation (rand.c) */
