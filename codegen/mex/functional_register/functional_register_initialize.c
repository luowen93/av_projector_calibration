/*
 * functional_register_initialize.c
 *
 * Code generation for function 'functional_register_initialize'
 *
 */

/* Include files */
#include "functional_register_initialize.h"
#include "_coder_functional_register_mex.h"
#include "functional_register_data.h"
#include "rt_nonfinite.h"

/* Function Declarations */
static void functional_register_once(void);

/* Function Definitions */
static void functional_register_once(void)
{
  mex_InitInfAndNan();
}

void functional_register_initialize(void)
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
    functional_register_once();
  }
}

/* End of code generation (functional_register_initialize.c) */
