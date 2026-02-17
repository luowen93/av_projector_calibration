/*
 * functional_solve_projection_initialize.c
 *
 * Code generation for function 'functional_solve_projection_initialize'
 *
 */

/* Include files */
#include "functional_solve_projection_initialize.h"
#include "_coder_functional_solve_projection_mex.h"
#include "functional_solve_projection_data.h"
#include "rt_nonfinite.h"

/* Function Declarations */
static void functional_solve_projection_once(void);

/* Function Definitions */
static void functional_solve_projection_once(void)
{
  mex_InitInfAndNan();
}

void functional_solve_projection_initialize(void)
{
  emlrtStack st = {
      NULL, /* site */
      NULL, /* tls */
      NULL  /* prev */
  };
  mexFunctionCreateRootTLS();
  st.tls = emlrtRootTLSGlobal;
  emlrtBreakCheckR2012bFlagVar = emlrtGetBreakCheckFlagAddressR2022b(&st);
  emlrtClearAllocCountR2012b(&st, false, 0U, NULL);
  emlrtEnterRtStackR2012b(&st);
  if (emlrtFirstTimeR2012b(emlrtRootTLSGlobal)) {
    functional_solve_projection_once();
  }
}

/* End of code generation (functional_solve_projection_initialize.c) */
