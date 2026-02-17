/*
 * _coder_functional_solve_projection_mex.c
 *
 * Code generation for function '_coder_functional_solve_projection_mex'
 *
 */

/* Include files */
#include "_coder_functional_solve_projection_mex.h"
#include "_coder_functional_solve_projection_api.h"
#include "functional_solve_projection_data.h"
#include "functional_solve_projection_initialize.h"
#include "functional_solve_projection_terminate.h"
#include "rt_nonfinite.h"

/* Function Definitions */
void functional_solve_projection_mexFunction(int32_T nlhs, mxArray *plhs[2],
                                             int32_T nrhs,
                                             const mxArray *prhs[4])
{
  emlrtStack st = {
      NULL, /* site */
      NULL, /* tls */
      NULL  /* prev */
  };
  const mxArray *outputs[2];
  int32_T i;
  st.tls = emlrtRootTLSGlobal;
  /* Check for proper number of arguments. */
  if (nrhs != 4) {
    emlrtErrMsgIdAndTxt(&st, "EMLRT:runTime:WrongNumberOfInputs", 5, 12, 4, 4,
                        27, "functional.solve_projection");
  }
  if (nlhs > 2) {
    emlrtErrMsgIdAndTxt(&st, "EMLRT:runTime:TooManyOutputArguments", 3, 4, 27,
                        "functional.solve_projection");
  }
  /* Call the function. */
  functional_solve_projection_api(prhs, nlhs, outputs);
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
  mexAtExit(&functional_solve_projection_atexit);
  functional_solve_projection_initialize();
  functional_solve_projection_mexFunction(nlhs, plhs, nrhs, prhs);
  functional_solve_projection_terminate();
}

emlrtCTX mexFunctionCreateRootTLS(void)
{
  emlrtCreateRootTLSR2022a(&emlrtRootTLSGlobal, &emlrtContextGlobal, NULL, 1,
                           NULL, "windows-1252", true);
  return emlrtRootTLSGlobal;
}

/* End of code generation (_coder_functional_solve_projection_mex.c) */
