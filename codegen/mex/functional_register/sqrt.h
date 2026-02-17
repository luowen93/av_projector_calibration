/*
 * sqrt.h
 *
 * Code generation for function 'sqrt'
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
void b_sqrt(const emlrtStack *sp, emxArray_real_T *x);

void c_sqrt(const emlrtStack *sp, real_T x[3]);

/* End of code generation (sqrt.h) */
