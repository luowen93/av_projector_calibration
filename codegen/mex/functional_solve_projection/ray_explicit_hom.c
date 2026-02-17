/*
 * ray_explicit_hom.c
 *
 * Code generation for function 'ray_explicit_hom'
 *
 */

/* Include files */
#include "ray_explicit_hom.h"
#include "Rq.h"
#include "rt_nonfinite.h"
#include "blas.h"
#include "mwmathutil.h"
#include <emmintrin.h>
#include <stddef.h>

/* Function Definitions */
void ray_explicit_hom(const real_T proj_params_inputRay[5],
                      const real_T proj_params_xGalvo[6],
                      const real_T proj_params_yGalvo[6],
                      const real_T proj_params_xMirror[5],
                      const real_T proj_params_yMirror[5],
                      const real_T proj_params_x_cubic[3],
                      const real_T proj_params_y_cubic[3], const real_T xd[2],
                      const real_T xi[3], real_T f[3])
{
  ptrdiff_t incx_t;
  ptrdiff_t incy_t;
  ptrdiff_t n_t;
  real_T RTx[12];
  real_T RTy[12];
  real_T dv[9];
  real_T d_n_tmp[4];
  real_T n2_r[3];
  real_T u[3];
  real_T ux[3];
  real_T uy[3];
  real_T x1[3];
  real_T b_n_tmp;
  real_T c_n_tmp;
  real_T lambda;
  real_T n_tmp;
  real_T scale;
  real_T t;
  real_T xnorm;
  real_T ynorm;
  int32_T RTx_tmp;
  int32_T i;
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  lambda = muDoubleScalarSin(proj_params_xGalvo[2]);
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  n_tmp = muDoubleScalarSin(proj_params_yGalvo[2]);
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  b_n_tmp = muDoubleScalarSin(proj_params_xMirror[1]);
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  c_n_tmp = muDoubleScalarSin(proj_params_yMirror[1]);
  /*  Based on two spherical coordinate angles, generates a 1x3 unit vector */
  scale = muDoubleScalarSin(proj_params_inputRay[1]);
  u[0] = scale * muDoubleScalarCos(proj_params_inputRay[0]);
  u[1] = scale * muDoubleScalarSin(proj_params_inputRay[0]);
  u[2] = muDoubleScalarCos(proj_params_inputRay[1]);
  xnorm = xd[0] / 32768.0;
  ynorm = xd[1] / 32768.0;
  t = ((proj_params_x_cubic[0] * xnorm +
        proj_params_x_cubic[1] * (xnorm * xnorm)) +
       proj_params_x_cubic[2] * muDoubleScalarPower(xnorm, 3.0)) *
      32768.0 * proj_params_xGalvo[0];
  scale = ((proj_params_y_cubic[0] * ynorm +
            proj_params_y_cubic[1] * (ynorm * ynorm)) +
           proj_params_y_cubic[2] * muDoubleScalarPower(ynorm, 3.0)) *
          32768.0 * proj_params_yGalvo[0];
  xnorm = muDoubleScalarSin(t / 2.0);
  d_n_tmp[0] = muDoubleScalarCos(t / 2.0);
  d_n_tmp[1] = lambda * muDoubleScalarCos(proj_params_xGalvo[1]) * xnorm;
  d_n_tmp[2] = lambda * muDoubleScalarSin(proj_params_xGalvo[1]) * xnorm;
  d_n_tmp[3] = muDoubleScalarCos(proj_params_xGalvo[2]) * xnorm;
  Rq(d_n_tmp, dv);
  for (i = 0; i < 3; i++) {
    RTx_tmp = i << 2;
    RTx[RTx_tmp] = dv[3 * i];
    RTx[RTx_tmp + 1] = dv[3 * i + 1];
    RTx[RTx_tmp + 2] = dv[3 * i + 2];
    RTx[RTx_tmp + 3] = proj_params_xGalvo[i + 3];
  }
  xnorm = muDoubleScalarSin(scale / 2.0);
  d_n_tmp[0] = muDoubleScalarCos(scale / 2.0);
  d_n_tmp[1] = n_tmp * muDoubleScalarCos(proj_params_yGalvo[1]) * xnorm;
  d_n_tmp[2] = n_tmp * muDoubleScalarSin(proj_params_yGalvo[1]) * xnorm;
  d_n_tmp[3] = muDoubleScalarCos(proj_params_yGalvo[2]) * xnorm;
  Rq(d_n_tmp, dv);
  lambda = b_n_tmp * muDoubleScalarCos(proj_params_xMirror[0]);
  scale = b_n_tmp * muDoubleScalarSin(proj_params_xMirror[0]);
  xnorm = muDoubleScalarCos(proj_params_xMirror[1]);
  for (i = 0; i < 3; i++) {
    RTx_tmp = i << 2;
    RTy[RTx_tmp] = dv[3 * i];
    RTy[RTx_tmp + 1] = dv[3 * i + 1];
    RTy[RTx_tmp + 2] = dv[3 * i + 2];
    RTy[RTx_tmp + 3] = proj_params_yGalvo[i + 3];
    uy[i] = ((lambda * RTx[RTx_tmp] + scale * RTx[RTx_tmp + 1]) +
             xnorm * RTx[RTx_tmp + 2]) +
            0.0 * RTx[RTx_tmp + 3];
  }
  lambda = c_n_tmp * muDoubleScalarCos(proj_params_yMirror[0]);
  scale = c_n_tmp * muDoubleScalarSin(proj_params_yMirror[0]);
  xnorm = muDoubleScalarCos(proj_params_yMirror[1]);
  for (i = 0; i < 3; i++) {
    RTx_tmp = i << 2;
    n2_r[i] = ((lambda * RTy[RTx_tmp] + scale * RTy[RTx_tmp + 1]) +
               xnorm * RTy[RTx_tmp + 2]) +
              0.0 * RTy[RTx_tmp + 3];
  }
  _mm_storeu_pd(&d_n_tmp[0], _mm_sub_pd(_mm_loadu_pd(&proj_params_xMirror[2]),
                                        _mm_loadu_pd(&proj_params_xGalvo[3])));
  lambda = d_n_tmp[0];
  scale = d_n_tmp[1];
  xnorm = proj_params_xMirror[4] - proj_params_xGalvo[5];
  for (i = 0; i < 3; i++) {
    RTx_tmp = i << 2;
    ux[i] = ((lambda * RTx[RTx_tmp] + scale * RTx[RTx_tmp + 1]) +
             xnorm * RTx[RTx_tmp + 2]) +
            RTx[RTx_tmp + 3];
  }
  _mm_storeu_pd(&d_n_tmp[0], _mm_sub_pd(_mm_loadu_pd(&proj_params_yMirror[2]),
                                        _mm_loadu_pd(&proj_params_yGalvo[3])));
  /*  Calculate intersection of line and plane */
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  ynorm = ddot(&n_t, &ux[0], &incx_t, &uy[0], &incy_t);
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  scale =
      ddot(&n_t, (real_T *)&proj_params_inputRay[2], &incx_t, &uy[0], &incy_t);
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  xnorm = ddot(&n_t, &u[0], &incx_t, &uy[0], &incy_t);
  t = (ynorm - scale) / xnorm;
  /*  Reflect vector across normal n */
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  ynorm = ddot(&n_t, &u[0], &incx_t, &uy[0], &incy_t);
  c_n_tmp = 2.0 * ynorm;
  lambda = d_n_tmp[0];
  scale = d_n_tmp[1];
  xnorm = proj_params_yMirror[4] - proj_params_yGalvo[5];
  for (i = 0; i < 3; i++) {
    RTx_tmp = i << 2;
    ux[i] = ((lambda * RTy[RTx_tmp] + scale * RTy[RTx_tmp + 1]) +
             xnorm * RTy[RTx_tmp + 2]) +
            RTy[RTx_tmp + 3];
    ynorm = u[i];
    x1[i] = proj_params_inputRay[i + 2] + t * ynorm;
    ynorm -= c_n_tmp * uy[i];
    u[i] = ynorm;
  }
  __m128d r;
  __m128d r1;
  /*  Calculate intersection of line and plane */
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  ynorm = ddot(&n_t, &ux[0], &incx_t, &n2_r[0], &incy_t);
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  scale = ddot(&n_t, &x1[0], &incx_t, &n2_r[0], &incy_t);
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  xnorm = ddot(&n_t, &u[0], &incx_t, &n2_r[0], &incy_t);
  t = (ynorm - scale) / xnorm;
  /*  Reflect vector across normal n */
  n_t = (ptrdiff_t)3;
  incx_t = (ptrdiff_t)1;
  incy_t = (ptrdiff_t)1;
  ynorm = ddot(&n_t, &u[0], &incx_t, &n2_r[0], &incy_t);
  c_n_tmp = 2.0 * ynorm;
  r = _mm_loadu_pd(&u[0]);
  r1 = _mm_loadu_pd(&x1[0]);
  _mm_storeu_pd(&x1[0], _mm_add_pd(r1, _mm_mul_pd(_mm_set1_pd(t), r)));
  r1 = _mm_loadu_pd(&n2_r[0]);
  _mm_storeu_pd(&u[0], _mm_sub_pd(r, _mm_mul_pd(_mm_set1_pd(c_n_tmp), r1)));
  x1[2] += t * u[2];
  scale = 3.3121686421112381E-170;
  xnorm = xi[0] - x1[0];
  ynorm = muDoubleScalarAbs(xnorm);
  if (ynorm > 3.3121686421112381E-170) {
    lambda = 1.0;
    scale = ynorm;
  } else {
    t = ynorm / 3.3121686421112381E-170;
    lambda = t * t;
  }
  n_tmp = xi[1] - x1[1];
  ynorm = muDoubleScalarAbs(n_tmp);
  if (ynorm > scale) {
    t = scale / ynorm;
    lambda = lambda * t * t + 1.0;
    scale = ynorm;
  } else {
    t = ynorm / scale;
    lambda += t * t;
  }
  b_n_tmp = xi[2] - x1[2];
  ynorm = muDoubleScalarAbs(b_n_tmp);
  if (ynorm > scale) {
    t = scale / ynorm;
    lambda = lambda * t * t + 1.0;
    scale = ynorm;
  } else {
    t = ynorm / scale;
    lambda += t * t;
  }
  lambda = scale * muDoubleScalarSqrt(lambda);
  f[0] = xnorm - lambda * u[0];
  f[1] = n_tmp - lambda * u[1];
  f[2] = b_n_tmp - lambda * (u[2] - c_n_tmp * n2_r[2]);
}

/* End of code generation (ray_explicit_hom.c) */
