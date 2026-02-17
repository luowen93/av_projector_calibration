/*
 * _coder_functional_register_mex.c
 *
 * Code generation for function '_coder_functional_register_mex'
 *
 */

/* Include files */
#include "_coder_functional_register_mex.h"
#include "_coder_functional_register_api.h"
#include "functional_register_data.h"
#include "functional_register_initialize.h"
#include "functional_register_terminate.h"
#include "rt_nonfinite.h"

/* Function Definitions */
void functional_register_mexFunction(int32_T nlhs, mxArray *plhs[4],
                                     int32_T nrhs, const mxArray *prhs[5])
{
  emlrtStack st = {
      NULL, /* site */
      NULL, /* tls */
      NULL  /* prev */
  };
  const mxArray *outputs[4];
  int32_T i;
  st.tls = emlrtRootTLSGlobal;
  /* Check for proper number of arguments. */
  if (nrhs != 5) {
    emlrtErrMsgIdAndTxt(&st, "EMLRT:runTime:WrongNumberOfInputs", 5, 12, 5, 4,
                        19, "functional.register");
  }
  if (nlhs > 4) {
    emlrtErrMsgIdAndTxt(&st, "EMLRT:runTime:TooManyOutputArguments", 3, 4, 19,
                        "functional.register");
  }
  /* Call the function. */
  functional_register_api(prhs, nlhs, outputs);
  /* Copy over outputs to the caller. */
  if (nlhs < 1) {
    i = 1;
  } else {
    i = nlhs;
  }
  emlrtReturnArrays(i, &plhs[0], &outputs[0]);
}

void mexFunction(int32_T nlhs, mxArray *plhs[], int32_T nrhs,
                 const mxArray *prhs[])
{
  mexAtExit(&functional_register_atexit);
  functional_register_initialize();
  functional_register_mexFunction(nlhs, plhs, nrhs, prhs);
  functional_register_terminate();
}

emlrtCTX mexFunctionCreateRootTLS(void)
{
  emlrtCreateRootTLSR2022a(&emlrtRootTLSGlobal, &emlrtContextGlobal, NULL, 1,
                           NULL, "windows-1252", true);
  return emlrtRootTLSGlobal;
}

/* End of code generation (_coder_functional_register_mex.c) */
