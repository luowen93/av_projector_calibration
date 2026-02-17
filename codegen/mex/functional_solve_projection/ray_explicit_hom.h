/*
 * ray_explicit_hom.h
 *
 * Code generation for function 'ray_explicit_hom'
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
void ray_explicit_hom(const real_T proj_params_inputRay[5],
                      const real_T proj_params_xGalvo[6],
                      const real_T proj_params_yGalvo[6],
                      const real_T proj_params_xMirror[5],
                      const real_T proj_params_yMirror[5],
                      const real_T proj_params_x_cubic[3],
                      const real_T proj_params_y_cubic[3], const real_T xd[2],
                      const real_T xi[3], real_T f[3]);

/* End of code generation (ray_explicit_hom.h) */
