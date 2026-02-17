/*
 * mldivide.c
 *
 * Code generation for function 'mldivide'
 *
 */

/* Include files */
#include "mldivide.h"
#include "rt_nonfinite.h"
#include "warning.h"
#include "xnrm2.h"
#include "xscal.h"
#include "xzlarf.h"
#include "mwmathutil.h"
#include <emmintrin.h>

/* Variable Definitions */
static emlrtRSInfo gd_emlrtRSI = {
    20,         /* lineNo */
    "mldivide", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\ops\\mldivide.m" /* pathName
                                                                         */
};

static emlrtRSInfo hd_emlrtRSI = {
    44,      /* lineNo */
    "mldiv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\ops\\mldivide.m" /* pathName
                                                                         */
};

static emlrtRSInfo
    id_emlrtRSI =
        {
            61,        /* lineNo */
            "qrsolve", /* fcnName */
            "C:\\Program "
            "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
            "internal\\qrsolve.m" /* pathName */
};

static emlrtRSInfo
    jd_emlrtRSI =
        {
            72,        /* lineNo */
            "qrsolve", /* fcnName */
            "C:\\Program "
            "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
            "internal\\qrsolve.m" /* pathName */
};

static emlrtRSInfo
    kd_emlrtRSI =
        {
            85,        /* lineNo */
            "qrsolve", /* fcnName */
            "C:\\Program "
            "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
            "internal\\qrsolve.m" /* pathName */
};

static emlrtRSInfo ld_emlrtRSI = {
    67,       /* lineNo */
    "xgeqp3", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgeqp3.m" /* pathName */
};

static emlrtRSInfo md_emlrtRSI = {
    119,       /* lineNo */
    "xzgeqp3", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgeqp3.m" /* pathName */
};

static emlrtRSInfo nd_emlrtRSI = {
    255,    /* lineNo */
    "qrpf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgeqp3.m" /* pathName */
};

static emlrtRSInfo od_emlrtRSI = {
    248,    /* lineNo */
    "qrpf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgeqp3.m" /* pathName */
};

static emlrtRSInfo pd_emlrtRSI = {
    229,    /* lineNo */
    "qrpf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgeqp3.m" /* pathName */
};

static emlrtRSInfo qd_emlrtRSI = {
    214,    /* lineNo */
    "qrpf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgeqp3.m" /* pathName */
};

static emlrtRSInfo rd_emlrtRSI = {
    186,    /* lineNo */
    "qrpf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgeqp3.m" /* pathName */
};

static emlrtRSInfo sd_emlrtRSI = {
    174,    /* lineNo */
    "qrpf", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzgeqp3.m" /* pathName */
};

static emlrtRSInfo td_emlrtRSI = {
    20,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo vd_emlrtRSI = {
    53,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo wd_emlrtRSI = {
    68,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo yd_emlrtRSI = {
    81,        /* lineNo */
    "xzlarfg", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "reflapack\\xzlarfg.m" /* pathName */
};

static emlrtRSInfo
    ie_emlrtRSI =
        {
            173,          /* lineNo */
            "rankFromQR", /* fcnName */
            "C:\\Program "
            "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
            "internal\\qrsolve.m" /* pathName */
};

static emlrtRSInfo
    je_emlrtRSI =
        {
            172,          /* lineNo */
            "rankFromQR", /* fcnName */
            "C:\\Program "
            "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
            "internal\\qrsolve.m" /* pathName */
};

static emlrtRSInfo
    ke_emlrtRSI =
        {
            128,         /* lineNo */
            "LSQFromQR", /* fcnName */
            "C:\\Program "
            "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
            "internal\\qrsolve.m" /* pathName */
};

static emlrtRSInfo
    le_emlrtRSI =
        {
            138,         /* lineNo */
            "LSQFromQR", /* fcnName */
            "C:\\Program "
            "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
            "internal\\qrsolve.m" /* pathName */
};

static emlrtMCInfo emlrtMCI = {
    53,        /* lineNo */
    19,        /* colNo */
    "flt2str", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\shared\\coder\\coder\\lib\\+coder\\+"
    "internal\\flt2str.m" /* pName */
};

static emlrtRSInfo me_emlrtRSI = {
    53,        /* lineNo */
    "flt2str", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\shared\\coder\\coder\\lib\\+coder\\+"
    "internal\\flt2str.m" /* pathName */
};

/* Function Declarations */
static void b_emlrt_marshallIn(const emlrtStack *sp, const mxArray *u,
                               const emlrtMsgIdentifier *parentId,
                               char_T y[14]);

static const mxArray *b_sprintf(const emlrtStack *sp, const mxArray *m1,
                                const mxArray *m2, emlrtMCInfo *location);

static void emlrt_marshallIn(const emlrtStack *sp,
                             const mxArray *a__output_of_sprintf_,
                             const char_T *identifier, char_T y[14]);

static void k_emlrt_marshallIn(const emlrtStack *sp, const mxArray *src,
                               const emlrtMsgIdentifier *msgId, char_T ret[14]);

/* Function Definitions */
static void b_emlrt_marshallIn(const emlrtStack *sp, const mxArray *u,
                               const emlrtMsgIdentifier *parentId, char_T y[14])
{
  k_emlrt_marshallIn(sp, emlrtAlias(u), parentId, y);
  emlrtDestroyArray(&u);
}

static const mxArray *b_sprintf(const emlrtStack *sp, const mxArray *m1,
                                const mxArray *m2, emlrtMCInfo *location)
{
  const mxArray *pArrays[2];
  const mxArray *m;
  pArrays[0] = m1;
  pArrays[1] = m2;
  return emlrtCallMATLABR2012b((emlrtConstCTX)sp, 1, &m, 2, &pArrays[0],
                               "sprintf", true, location);
}

static void emlrt_marshallIn(const emlrtStack *sp,
                             const mxArray *a__output_of_sprintf_,
                             const char_T *identifier, char_T y[14])
{
  emlrtMsgIdentifier thisId;
  thisId.fIdentifier = (const char_T *)identifier;
  thisId.fParent = NULL;
  thisId.bParentIsCell = false;
  b_emlrt_marshallIn(sp, emlrtAlias(a__output_of_sprintf_), &thisId, y);
  emlrtDestroyArray(&a__output_of_sprintf_);
}

static void k_emlrt_marshallIn(const emlrtStack *sp, const mxArray *src,
                               const emlrtMsgIdentifier *msgId, char_T ret[14])
{
  static const int32_T dims[2] = {1, 14};
  emlrtCheckBuiltInR2012b((emlrtConstCTX)sp, msgId, src, "char", false, 2U,
                          (const void *)&dims[0]);
  emlrtImportCharArrayR2015b((emlrtConstCTX)sp, src, &ret[0], 14);
  emlrtDestroyArray(&src);
}

void mldivide(const emlrtStack *sp, const real_T A[6], const real_T B[3],
              real_T Y[2])
{
  static const int32_T iv[2] = {1, 6};
  static const char_T rfmt[6] = {'%', '1', '4', '.', '6', 'e'};
  __m128d r;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack f_st;
  emlrtStack g_st;
  emlrtStack st;
  const mxArray *b_y;
  const mxArray *m;
  const mxArray *y;
  real_T b_A[6];
  real_T b_B[3];
  real_T tau[2];
  real_T vn1[2];
  real_T vn2[2];
  real_T work[2];
  real_T scale;
  real_T temp;
  int32_T b_i;
  int32_T i;
  int32_T ii;
  int32_T iy;
  int32_T kend;
  int32_T pvt;
  int32_T scalarLB;
  int32_T vectorUB;
  int8_T jpvt[2];
  st.prev = sp;
  st.tls = sp->tls;
  st.site = &gd_emlrtRSI;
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
  b_st.site = &hd_emlrtRSI;
  c_st.site = &id_emlrtRSI;
  for (i = 0; i < 6; i++) {
    b_A[i] = A[i];
  }
  d_st.site = &ld_emlrtRSI;
  jpvt[0] = 1;
  jpvt[1] = 2;
  e_st.site = &md_emlrtRSI;
  f_st.site = &sd_emlrtRSI;
  work[0] = 0.0;
  work[1] = 0.0;
  for (ii = 0; ii < 2; ii++) {
    f_st.site = &rd_emlrtRSI;
    iy = ii * 3;
    temp = 0.0;
    scale = 3.3121686421112381E-170;
    kend = iy + 3;
    for (pvt = iy + 1; pvt <= kend; pvt++) {
      real_T absxk;
      absxk = muDoubleScalarAbs(A[pvt - 1]);
      if (absxk > scale) {
        real_T t;
        t = scale / absxk;
        temp = temp * t * t + 1.0;
        scale = absxk;
      } else {
        real_T t;
        t = absxk / scale;
        temp += t * t;
      }
    }
    temp = scale * muDoubleScalarSqrt(temp);
    vn1[ii] = temp;
    vn2[ii] = temp;
  }
  for (b_i = 0; b_i < 2; b_i++) {
    int32_T ip1;
    ip1 = b_i + 2;
    ii = b_i * 3 + b_i;
    kend = 0;
    if ((2 - b_i > 1) &&
        (muDoubleScalarAbs(vn1[1]) > muDoubleScalarAbs(vn1[b_i]))) {
      kend = 1;
    }
    pvt = b_i + kend;
    if (pvt != b_i) {
      kend = pvt * 3;
      iy = b_i * 3;
      temp = b_A[kend];
      b_A[kend] = b_A[iy];
      b_A[iy] = temp;
      temp = b_A[kend + 1];
      b_A[kend + 1] = b_A[iy + 1];
      b_A[iy + 1] = temp;
      temp = b_A[kend + 2];
      b_A[kend + 2] = b_A[iy + 2];
      b_A[iy + 2] = temp;
      kend = jpvt[pvt];
      jpvt[pvt] = jpvt[b_i];
      jpvt[b_i] = (int8_T)kend;
      vn1[pvt] = vn1[b_i];
      vn2[pvt] = vn2[b_i];
    }
    scale = b_A[ii];
    f_st.site = &qd_emlrtRSI;
    iy = ii + 2;
    tau[b_i] = 0.0;
    g_st.site = &td_emlrtRSI;
    temp = b_xnrm2(&g_st, 2 - b_i, b_A, ii + 2);
    if (temp != 0.0) {
      temp = muDoubleScalarHypot(b_A[ii], temp);
      if (b_A[ii] >= 0.0) {
        temp = -temp;
      }
      if (muDoubleScalarAbs(temp) < 1.0020841800044864E-292) {
        kend = 0;
        i = (ii - b_i) + 3;
        do {
          kend++;
          scalarLB = (((((i - ii) - 1) / 2) << 1) + ii) + 2;
          vectorUB = scalarLB - 2;
          for (pvt = iy; pvt <= vectorUB; pvt += 2) {
            r = _mm_loadu_pd(&b_A[pvt - 1]);
            _mm_storeu_pd(&b_A[pvt - 1],
                          _mm_mul_pd(_mm_set1_pd(9.9792015476736E+291), r));
          }
          for (pvt = scalarLB; pvt <= i; pvt++) {
            b_A[pvt - 1] *= 9.9792015476736E+291;
          }
          temp *= 9.9792015476736E+291;
          scale *= 9.9792015476736E+291;
        } while ((muDoubleScalarAbs(temp) < 1.0020841800044864E-292) &&
                 (kend < 20));
        g_st.site = &vd_emlrtRSI;
        temp = b_xnrm2(&g_st, 2 - b_i, b_A, ii + 2);
        temp = muDoubleScalarHypot(scale, temp);
        if (scale >= 0.0) {
          temp = -temp;
        }
        tau[b_i] = (temp - scale) / temp;
        g_st.site = &wd_emlrtRSI;
        d_xscal(&g_st, 2 - b_i, 1.0 / (scale - temp), b_A, ii + 2);
        for (pvt = 0; pvt < kend; pvt++) {
          temp *= 1.0020841800044864E-292;
        }
        scale = temp;
      } else {
        tau[b_i] = (temp - b_A[ii]) / temp;
        g_st.site = &yd_emlrtRSI;
        d_xscal(&g_st, 2 - b_i, 1.0 / (b_A[ii] - temp), b_A, ii + 2);
        scale = temp;
      }
    }
    b_A[ii] = scale;
    if (b_i + 1 < 2) {
      b_A[ii] = 1.0;
      f_st.site = &pd_emlrtRSI;
      xzlarf(&f_st, ii + 1, tau[0], b_A, ii + 4, work);
      b_A[ii] = scale;
    }
    for (ii = ip1; ii < 3; ii++) {
      if (vn1[1] != 0.0) {
        temp = muDoubleScalarAbs(b_A[b_i + 3]) / vn1[1];
        temp = 1.0 - temp * temp;
        if (temp < 0.0) {
          temp = 0.0;
        }
        scale = vn1[1] / vn2[1];
        scale = temp * (scale * scale);
        if (scale <= 1.4901161193847656E-8) {
          f_st.site = &od_emlrtRSI;
          temp = b_xnrm2(&f_st, 2 - b_i, b_A, b_i + 5);
          vn1[1] = temp;
          vn2[1] = temp;
        } else {
          f_st.site = &nd_emlrtRSI;
          vn1[1] *= muDoubleScalarSqrt(temp);
        }
      }
    }
  }
  c_st.site = &jd_emlrtRSI;
  pvt = 0;
  temp = 6.6613381477509392E-15 * muDoubleScalarAbs(b_A[0]);
  while ((pvt < 2) && (!(muDoubleScalarAbs(b_A[pvt + 3 * pvt]) <= temp))) {
    pvt++;
  }
  if (pvt < 2) {
    char_T str[14];
    d_st.site = &ie_emlrtRSI;
    y = NULL;
    m = emlrtCreateCharArray(2, &iv[0]);
    emlrtInitCharArrayR2013a(&d_st, 6, m, &rfmt[0]);
    emlrtAssign(&y, m);
    b_y = NULL;
    m = emlrtCreateDoubleScalar(temp);
    emlrtAssign(&b_y, m);
    e_st.site = &me_emlrtRSI;
    emlrt_marshallIn(&e_st, b_sprintf(&e_st, y, b_y, &emlrtMCI),
                     "<output of sprintf>", str);
    d_st.site = &je_emlrtRSI;
    warning(&d_st, pvt, str);
  }
  c_st.site = &kd_emlrtRSI;
  b_B[0] = B[0];
  b_B[1] = B[1];
  b_B[2] = B[2];
  for (ii = 0; ii < 2; ii++) {
    Y[ii] = 0.0;
    if (tau[ii] != 0.0) {
      temp = b_B[ii];
      i = ii + 2;
      for (b_i = i; b_i < 4; b_i++) {
        temp += b_A[(b_i + 3 * ii) - 1] * b_B[b_i - 1];
      }
      temp *= tau[ii];
      if (temp != 0.0) {
        b_B[ii] -= temp;
        scalarLB = ((((2 - ii) / 2) << 1) + ii) + 2;
        vectorUB = scalarLB - 2;
        for (b_i = i; b_i <= vectorUB; b_i += 2) {
          __m128d r1;
          r = _mm_loadu_pd(&b_A[(b_i + 3 * ii) - 1]);
          r1 = _mm_loadu_pd(&b_B[b_i - 1]);
          _mm_storeu_pd(&b_B[b_i - 1],
                        _mm_sub_pd(r1, _mm_mul_pd(r, _mm_set1_pd(temp))));
        }
        for (b_i = scalarLB; b_i < 4; b_i++) {
          b_B[b_i - 1] -= b_A[(b_i + 3 * ii) - 1] * temp;
        }
      }
    }
  }
  d_st.site = &ke_emlrtRSI;
  for (b_i = 0; b_i < pvt; b_i++) {
    Y[jpvt[b_i] - 1] = b_B[b_i];
  }
  for (ii = pvt; ii >= 1; ii--) {
    kend = jpvt[ii - 1] - 1;
    iy = 3 * (ii - 1);
    Y[kend] /= b_A[(ii + iy) - 1];
    d_st.site = &le_emlrtRSI;
    for (b_i = 0; b_i <= ii - 2; b_i++) {
      Y[jpvt[0] - 1] -= Y[kend] * b_A[iy];
    }
  }
}

/* End of code generation (mldivide.c) */
