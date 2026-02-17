/*
 * svd.h
 *
 * Code generation for function 'svd'
 *
 */

#pragma once

/* Include files */
#include "rtwtypes.h"
#include "emlrt.h"
#include "mex.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Function Declarations */
void svd(const emlrtStack *sp, const real_T A[9], real_T U[9], real_T S[9],
         real_T V[9]);

/* End of code generation (svd.h) */
