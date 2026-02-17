/*
 * norm.h
 *
 * Code generation for function 'norm'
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
real_T b_norm(const real_T x[3]);

real_T c_norm(const emlrtStack *sp, const emxArray_real_T *x);

real_T d_norm(const emlrtStack *sp, const emxArray_real_T *x);

/* End of code generation (norm.h) */
