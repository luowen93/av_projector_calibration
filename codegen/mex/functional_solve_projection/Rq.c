/*
 * Rq.c
 *
 * Code generation for function 'Rq'
 *
 */

/* Include files */
#include "Rq.h"
#include "rt_nonfinite.h"

/* Function Definitions */
void Rq(const real_T q[4], real_T R[9])
{
  real_T R_tmp;
  real_T b_R_tmp;
  real_T c_R_tmp;
  real_T d_R_tmp;
  real_T e_R_tmp;
  real_T f_R_tmp;
  /*  Generates 3x3 rotation matrix that is applied to 1x3 vector to get */
  /*  another 1x3 rotated vector */
  /*  Suppose that x is the 1x3 then x*R is the rotate vector in 1x3 format */
  /*  Using the rotation convention of right multiply */
  R_tmp = q[3] * q[3];
  b_R_tmp = q[2] * q[2];
  R[0] = 1.0 - 2.0 * (b_R_tmp + R_tmp);
  c_R_tmp = q[1] * q[2];
  d_R_tmp = q[0] * q[3];
  R[3] = 2.0 * (c_R_tmp + d_R_tmp);
  e_R_tmp = q[1] * q[3];
  f_R_tmp = q[0] * q[2];
  R[6] = 2.0 * (e_R_tmp - f_R_tmp);
  R[1] = 2.0 * (c_R_tmp - d_R_tmp);
  c_R_tmp = q[1] * q[1];
  R[4] = 1.0 - 2.0 * (c_R_tmp + R_tmp);
  R_tmp = q[2] * q[3];
  d_R_tmp = q[0] * q[1];
  R[7] = 2.0 * (R_tmp + d_R_tmp);
  R[2] = 2.0 * (e_R_tmp + f_R_tmp);
  R[5] = 2.0 * (R_tmp - d_R_tmp);
  R[8] = 1.0 - 2.0 * (c_R_tmp + b_R_tmp);
}

/* End of code generation (Rq.c) */
