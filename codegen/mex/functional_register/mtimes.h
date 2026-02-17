/*
 * mtimes.h
 *
 * Code generation for function 'mtimes'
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
void b_mtimes(const emxArray_real_T *A, const emxArray_real_T *B,
              real_T C[144]);

void c_mtimes(const real_T A_data[], int32_T A_size, const real_T B_data[],
              const int32_T B_size[2], real_T C_data[], int32_T C_size[2]);

void d_mtimes(const real_T A_data[], const int32_T A_size[2],
              const real_T B_data[], const int32_T B_size[2], real_T C_data[],
              int32_T C_size[2]);

void e_mtimes(const real_T A_data[], const int32_T A_size[2],
              const real_T B_data[], real_T C_data[], int32_T C_size[2]);

int32_T f_mtimes(const real_T A_data[], const int32_T A_size[2],
                 const real_T B[6], real_T C_data[]);

void g_mtimes(const emlrtStack *sp, const emxArray_real_T *A,
              const real_T B[12], emxArray_real_T *C);

real_T h_mtimes(const emxArray_real_T *A, const emxArray_real_T *B);

void i_mtimes(const emlrtStack *sp, const emxArray_real_T *A,
              const emxArray_real_T *B, emxArray_real_T *C);

void j_mtimes(const emxArray_real_T *A, const emxArray_real_T *B, real_T C[9]);

void k_mtimes(const emlrtStack *sp, const real_T A[12],
              const emxArray_real_T *B, emxArray_real_T *C);

void l_mtimes(const emlrtStack *sp, const real_T A[9], const emxArray_real_T *B,
              emxArray_real_T *C);

void mtimes(const emlrtStack *sp, const emxArray_real_T *B, emxArray_real_T *C);

/* End of code generation (mtimes.h) */
