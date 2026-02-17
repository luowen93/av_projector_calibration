/*
 * xgehrd.c
 *
 * Code generation for function 'xgehrd'
 *
 */

/* Include files */
#include "xgehrd.h"
#include "eml_int_forloop_overflow_check.h"
#include "functional_register_data.h"
#include "rt_nonfinite.h"
#include "xnrm2.h"
#include "xscal.h"
#include "xzlarf.h"
#include "mwmathutil.h"
#include <emmintrin.h>
#include <string.h>

/* Variable Definitions */
static emlrtRSInfo bd_emlrtRSI = {
    20,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo cd_emlrtRSI = {
    41,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo dd_emlrtRSI = {
    53,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo ed_emlrtRSI = {
    68,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo fd_emlrtRSI = {
    71,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo gd_emlrtRSI = {
    81,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo ie_emlrtRSI = {
    18,       /* lineNo */
    "xgehrd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgehrd.m" /* pathName */
};

static emlrtRSInfo je_emlrtRSI = {
    46,        /* lineNo */
    "xzgehrd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgehrd.m" /* pathName */
};

static emlrtRSInfo ke_emlrtRSI = {
    50,        /* lineNo */
    "xzgehrd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgehrd.m" /* pathName */
};

static emlrtRSInfo le_emlrtRSI = {
    58,        /* lineNo */
    "xzgehrd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgehrd.m" /* pathName */
};

static emlrtRSInfo me_emlrtRSI = {
    84,       /* lineNo */
    "xzlarf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarf.m" /* pathName */
};

static emlrtRSInfo ne_emlrtRSI = {
    91,       /* lineNo */
    "xzlarf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarf.m" /* pathName */
};

static emlrtRSInfo oe_emlrtRSI = {
    58,      /* lineNo */
    "xgemv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "refblas\\xgemv.m" /* pathName */
};

/* Function Definitions */
void xgehrd(const emlrtStack *sp, real_T a[144], real_T tau[11])
{
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack f_st;
  emlrtStack g_st;
  emlrtStack h_st;
  emlrtStack st;
  real_T work[12];
  int32_T i;
  int32_T ia;
  int32_T j;
  int32_T k;
  int32_T vectorUB;
  st.prev = sp;
  st.tls = sp->tls;
  st.site = &ie_emlrtRSI;
  b_st.prev = &st;
  b_st.tls = st.tls;
  c_st.prev = &b_st;
  c_st.tls = b_st.tls;
  d_st.prev = &c_st;
  d_st.tls = c_st.tls;
  e_st.prev = &d_st;
  e_st.tls = d_st.tls;
  f_st.prev = &e_st;
  f_st.tls = e_st.tls;
  g_st.prev = &f_st;
  g_st.tls = f_st.tls;
  h_st.prev = &g_st;
  h_st.tls = g_st.tls;
  memset(&work[0], 0, 12U * sizeof(real_T));
  for (i = 0; i < 11; i++) {
    __m128d r;
    real_T b_alpha1_tmp;
    real_T xnorm;
    int32_T alpha1_tmp;
    int32_T b_i;
    int32_T in;
    int32_T knt;
    int32_T lastc;
    int32_T lastv;
    int32_T scalarLB;
    in = (i + 1) * 12;
    alpha1_tmp = (i + 12 * i) + 1;
    b_alpha1_tmp = a[alpha1_tmp];
    b_i = i + 3;
    b_i = muIntScalarMin_sint32(b_i, 12) + i * 12;
    b_st.site = &je_emlrtRSI;
    tau[i] = 0.0;
    c_st.site = &bd_emlrtRSI;
    xnorm = xnrm2(&c_st, 10 - i, a, b_i);
    if (xnorm != 0.0) {
      xnorm = muDoubleScalarHypot(a[alpha1_tmp], xnorm);
      if (b_alpha1_tmp >= 0.0) {
        xnorm = -xnorm;
      }
      if (muDoubleScalarAbs(xnorm) < 1.0020841800044864E-292) {
        knt = 0;
        j = (b_i - i) + 9;
        do {
          knt++;
          c_st.site = &cd_emlrtRSI;
          d_st.site = &jd_emlrtRSI;
          e_st.site = &kd_emlrtRSI;
          scalarLB = ((j - b_i) + 1) / 2 * 2 + b_i;
          vectorUB = scalarLB - 2;
          for (k = b_i; k <= vectorUB; k += 2) {
            r = _mm_loadu_pd(&a[k - 1]);
            r = _mm_mul_pd(_mm_set1_pd(9.9792015476736E+291), r);
            _mm_storeu_pd(&a[k - 1], r);
          }
          for (k = scalarLB; k <= j; k++) {
            a[k - 1] *= 9.9792015476736E+291;
          }
          xnorm *= 9.9792015476736E+291;
          b_alpha1_tmp *= 9.9792015476736E+291;
        } while ((muDoubleScalarAbs(xnorm) < 1.0020841800044864E-292) &&
                 (knt < 20));
        c_st.site = &dd_emlrtRSI;
        xnorm = xnrm2(&c_st, 10 - i, a, b_i);
        xnorm = muDoubleScalarHypot(b_alpha1_tmp, xnorm);
        if (b_alpha1_tmp >= 0.0) {
          xnorm = -xnorm;
        }
        tau[i] = (xnorm - b_alpha1_tmp) / xnorm;
        c_st.site = &ed_emlrtRSI;
        xscal(&c_st, 10 - i, 1.0 / (b_alpha1_tmp - xnorm), a, b_i);
        c_st.site = &fd_emlrtRSI;
        for (k = 0; k < knt; k++) {
          xnorm *= 1.0020841800044864E-292;
        }
        b_alpha1_tmp = xnorm;
      } else {
        tau[i] = (xnorm - b_alpha1_tmp) / xnorm;
        c_st.site = &gd_emlrtRSI;
        xscal(&c_st, 10 - i, 1.0 / (b_alpha1_tmp - xnorm), a, b_i);
        b_alpha1_tmp = xnorm;
      }
    }
    a[alpha1_tmp] = 1.0;
    scalarLB = in + 1;
    b_st.site = &ke_emlrtRSI;
    if (tau[i] != 0.0) {
      boolean_T exitg2;
      lastv = 10 - i;
      b_i = (alpha1_tmp - i) + 10;
      while ((lastv + 1 > 0) && (a[b_i] == 0.0)) {
        lastv--;
        b_i--;
      }
      lastc = 12;
      exitg2 = false;
      while ((!exitg2) && (lastc > 0)) {
        int32_T exitg1;
        b_i = in + lastc;
        ia = b_i;
        do {
          exitg1 = 0;
          if (ia <= b_i + lastv * 12) {
            if (a[ia - 1] != 0.0) {
              exitg1 = 1;
            } else {
              ia += 12;
            }
          } else {
            lastc--;
            exitg1 = 2;
          }
        } while (exitg1 == 0);
        if (exitg1 == 1) {
          exitg2 = true;
        }
      }
    } else {
      lastv = -1;
      lastc = 0;
    }
    if (lastv + 1 > 0) {
      c_st.site = &me_emlrtRSI;
      d_st.site = &sd_emlrtRSI;
      if (lastc != 0) {
        e_st.site = &ud_emlrtRSI;
        memset(&work[0], 0, (uint32_T)lastc * sizeof(real_T));
        b_i = alpha1_tmp;
        j = (in + 12 * lastv) + 1;
        for (vectorUB = scalarLB; vectorUB <= j; vectorUB += 12) {
          knt = vectorUB + lastc;
          e_st.site = &oe_emlrtRSI;
          for (ia = vectorUB; ia < knt; ia++) {
            k = ia - vectorUB;
            work[k] += a[ia - 1] * a[b_i];
          }
          b_i++;
        }
      }
      c_st.site = &ne_emlrtRSI;
      d_st.site = &vd_emlrtRSI;
      e_st.site = &wd_emlrtRSI;
      f_st.site = &xd_emlrtRSI;
      if (!(-tau[i] == 0.0)) {
        b_i = in;
        g_st.site = &yd_emlrtRSI;
        for (j = 0; j <= lastv; j++) {
          xnorm = a[alpha1_tmp + j];
          if (xnorm != 0.0) {
            xnorm *= -tau[i];
            knt = b_i + 1;
            k = lastc + b_i;
            g_st.site = &ae_emlrtRSI;
            if ((b_i + 1 <= k) && (k > 2147483646)) {
              h_st.site = &cb_emlrtRSI;
              check_forloop_overflow_error(&h_st);
            }
            scalarLB = ((k - knt) + 1) / 2 * 2 + knt;
            vectorUB = scalarLB - 2;
            for (ia = knt; ia <= vectorUB; ia += 2) {
              __m128d r1;
              r = _mm_loadu_pd(&work[(ia - b_i) - 1]);
              r = _mm_mul_pd(r, _mm_set1_pd(xnorm));
              r1 = _mm_loadu_pd(&a[ia - 1]);
              r = _mm_add_pd(r1, r);
              _mm_storeu_pd(&a[ia - 1], r);
            }
            for (ia = scalarLB; ia <= k; ia++) {
              a[ia - 1] += work[(ia - b_i) - 1] * xnorm;
            }
          }
          b_i += 12;
        }
      }
    }
    b_st.site = &le_emlrtRSI;
    xzlarf(&b_st, 11 - i, 11 - i, alpha1_tmp + 1, tau[i], a, (i + in) + 2,
           work);
    a[alpha1_tmp] = b_alpha1_tmp;
  }
}

/* End of code generation (xgehrd.c) */
