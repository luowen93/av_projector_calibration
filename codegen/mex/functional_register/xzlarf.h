/*
 * xzlarf.h
 *
 * Code generation for function 'xzlarf'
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
void xzlarf(const emlrtStack *sp, int32_T m, int32_T n, int32_T iv0, real_T tau,
            real_T C[144], int32_T ic0, real_T work[12]);

/* End of code generation (xzlarf.h) */
