/*
 * functional_register.h
 *
 * Code generation for function 'functional_register'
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
void functional_register(const emlrtStack *sp, const emxArray_real_T *dacs,
                         const emxArray_real_T *points,
                         const real_T params_vec[41], real_T errorthres,
                         real_T varargin_1, real_T R[9], real_T t[3],
                         real_T *rmserror, real_T *mag_error);

/* End of code generation (functional_register.h) */
