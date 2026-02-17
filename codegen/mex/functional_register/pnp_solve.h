/*
 * pnp_solve.h
 *
 * Code generation for function 'pnp_solve'
 *
 */

#pragma once

/* Include files */
#include "functional_register_types.h"
#include "rtwtypes.h"
#include "emlrt.h"
#include "mex.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Function Declarations */
void pnp_solve(const emlrtStack *sp, const emxArray_real_T *X,
               const emxArray_real_T *U, real_T R[9], real_T t[3]);

/* End of code generation (pnp_solve.h) */
