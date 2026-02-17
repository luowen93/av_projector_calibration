/*
 * eig.h
 *
 * Code generation for function 'eig'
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
void eig(const emlrtStack *sp, const real_T A[144], creal_T V[144],
         creal_T D[144]);

/* End of code generation (eig.h) */
