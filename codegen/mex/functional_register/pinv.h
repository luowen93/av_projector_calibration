/*
 * pinv.h
 *
 * Code generation for function 'pinv'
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
void pinv(const emlrtStack *sp, const real_T A_data[], const int32_T A_size[2],
          real_T X_data[], int32_T X_size[2]);

/* End of code generation (pinv.h) */
