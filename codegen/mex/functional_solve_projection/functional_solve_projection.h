/*
 * functional_solve_projection.h
 *
 * Code generation for function 'functional_solve_projection'
 *
 */

#pragma once

/* Include files */
#include "functional_solve_projection_types.h"
#include "rtwtypes.h"
#include "emlrt.h"
#include "mex.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Function Declarations */
void functional_solve_projection(const emlrtStack *sp,
                                 const real_T params_vec[41],
                                 emxArray_real_T *xi, real_T max_iters,
                                 boolean_T output_in_radians,
                                 emxArray_real_T *dacs, struct0_T *flag);

/* End of code generation (functional_solve_projection.h) */
