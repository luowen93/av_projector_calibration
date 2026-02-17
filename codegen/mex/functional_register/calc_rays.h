/*
 * calc_rays.h
 *
 * Code generation for function 'calc_rays'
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
void calc_rays(const emlrtStack *sp, const real_T proj_params_inputRay[5],
               const real_T proj_params_xGalvo[6],
               const real_T proj_params_yGalvo[6],
               const real_T proj_params_xMirror[5],
               const real_T proj_params_yMirror[5],
               const real_T proj_params_x_cubic[3],
               const real_T proj_params_y_cubic[3], const emxArray_real_T *xDAC,
               const emxArray_real_T *yDAC, emxArray_real_T *x_arr,
               emxArray_real_T *u_arr);

/* End of code generation (calc_rays.h) */
