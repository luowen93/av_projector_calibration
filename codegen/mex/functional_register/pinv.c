/*
 * pinv.c
 *
 * Code generation for function 'pinv'
 *
 */

/* Include files */
#include "pinv.h"
#include "eml_int_forloop_overflow_check.h"
#include "functional_register_data.h"
#include "rt_nonfinite.h"
#include "blas.h"
#include "lapacke.h"
#include "mwmathutil.h"
#include <math.h>
#include <stddef.h>
#include <string.h>

/* Variable Definitions */
static emlrtRSInfo vc_emlrtRSI =
    {
        103,                  /* lineNo */
        "flatVectorAllOrAny", /* fcnName */
        "C:\\Program "
        "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
        "internal\\vAllOrAny.m" /* pathName */
};

static emlrtRSInfo bf_emlrtRSI = {
    19,     /* lineNo */
    "pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo cf_emlrtRSI = {
    21,     /* lineNo */
    "pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo df_emlrtRSI = {
    73,         /* lineNo */
    "eml_pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo ef_emlrtRSI = {
    70,         /* lineNo */
    "eml_pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo ff_emlrtRSI = {
    69,         /* lineNo */
    "eml_pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo gf_emlrtRSI = {
    58,         /* lineNo */
    "eml_pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo hf_emlrtRSI = {
    46,         /* lineNo */
    "eml_pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo if_emlrtRSI = {
    42,         /* lineNo */
    "eml_pinv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\pinv.m" /* pathName
                                                                        */
};

static emlrtRSInfo kf_emlrtRSI = {
    93,           /* lineNo */
    "callLAPACK", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\svd.m" /* pathName
                                                                          */
};

static emlrtRSInfo lf_emlrtRSI = {
    89,           /* lineNo */
    "callLAPACK", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\svd.m" /* pathName
                                                                          */
};

static emlrtRSInfo mf_emlrtRSI = {
    81,           /* lineNo */
    "callLAPACK", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\svd.m" /* pathName
                                                                          */
};

static emlrtRSInfo nf_emlrtRSI = {
    209,      /* lineNo */
    "xgesdd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgesdd.m" /* pathName */
};

static emlrtRSInfo rf_emlrtRSI = {
    220,    /* lineNo */
    "getv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgesvd.m" /* pathName */
};

static emlrtRSInfo sf_emlrtRSI = {
    221,    /* lineNo */
    "getv", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgesvd.m" /* pathName */
};

static emlrtRSInfo wf_emlrtRSI = {
    37,      /* lineNo */
    "xscal", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+blas\\xscal."
    "m" /* pathName */
};

static emlrtRSInfo xf_emlrtRSI = {
    49,           /* lineNo */
    "xscal_blas", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+blas\\xscal."
    "m" /* pathName */
};

static emlrtRSInfo yf_emlrtRSI = {
    75,      /* lineNo */
    "xgemm", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+blas\\xgemm."
    "m" /* pathName */
};

static emlrtRSInfo ag_emlrtRSI = {
    92,           /* lineNo */
    "xgemm_blas", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+blas\\xgemm."
    "m" /* pathName */
};

/* Function Declarations */
static void eml_pinv(const emlrtStack *sp, const real_T A_data[],
                     const int32_T A_size[2], real_T X_data[],
                     int32_T X_size[2]);

/* Function Definitions */
static void eml_pinv(const emlrtStack *sp, const real_T A_data[],
                     const int32_T A_size[2], real_T X_data[],
                     int32_T X_size[2])
{
  static const char_T fname[14] = {'L', 'A', 'P', 'A', 'C', 'K', 'E',
                                   '_', 'd', 'g', 'e', 's', 'd', 'd'};
  ptrdiff_t info_t;
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack st;
  real_T U_data[16];
  real_T V_data[16];
  real_T Vt_data[16];
  real_T b_A_data[16];
  real_T S_data[4];
  real_T superb_data[3];
  real_T absx;
  real_T beta1;
  int32_T V_size_idx_0;
  int32_T exponent;
  int32_T i;
  int32_T info;
  int32_T j;
  int32_T r;
  char_T TRANSA1;
  char_T TRANSB1;
  boolean_T p;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  c_st.prev = &b_st;
  c_st.tls = b_st.tls;
  d_st.prev = &c_st;
  d_st.tls = c_st.tls;
  e_st.prev = &d_st;
  e_st.tls = d_st.tls;
  V_size_idx_0 = A_size[1];
  X_size[0] = A_size[1];
  X_size[1] = A_size[0];
  r = A_size[0] * A_size[1];
  if (r - 1 >= 0) {
    memset(&X_data[0], 0, (uint32_T)r * sizeof(real_T));
  }
  st.site = &if_emlrtRSI;
  b_st.site = &tc_emlrtRSI;
  c_st.site = &uc_emlrtRSI;
  p = true;
  d_st.site = &vc_emlrtRSI;
  for (info = 0; info < r; info++) {
    if (p) {
      absx = A_data[info];
      if (muDoubleScalarIsInf(absx) || muDoubleScalarIsNaN(absx)) {
        p = false;
      }
    } else {
      p = false;
    }
  }
  if (!p) {
    for (info = 0; info < r; info++) {
      X_data[info] = rtNaN;
    }
  } else {
    boolean_T exitg1;
    st.site = &hf_emlrtRSI;
    b_st.site = &jf_emlrtRSI;
    if (r - 1 >= 0) {
      memcpy(&V_data[0], &A_data[0], (uint32_T)r * sizeof(real_T));
    }
    c_st.site = &mf_emlrtRSI;
    if (r - 1 >= 0) {
      memcpy(&b_A_data[0], &A_data[0], (uint32_T)r * sizeof(real_T));
    }
    r = muIntScalarMin_sint32(A_size[1], A_size[0]);
    info_t = LAPACKE_dgesdd(102, 'S', (ptrdiff_t)A_size[0],
                            (ptrdiff_t)A_size[1], &b_A_data[0],
                            (ptrdiff_t)A_size[0], &S_data[0], &U_data[0],
                            (ptrdiff_t)A_size[0], &Vt_data[0], (ptrdiff_t)r);
    d_st.site = &nf_emlrtRSI;
    if ((int32_T)info_t < 0) {
      if ((int32_T)info_t == -1010) {
        emlrtErrorWithMessageIdR2018a(&d_st, &g_emlrtRTEI, "MATLAB:nomem",
                                      "MATLAB:nomem", 0);
      } else {
        emlrtErrorWithMessageIdR2018a(&d_st, &h_emlrtRTEI,
                                      "Coder:toolbox:LAPACKCallErrorInfo",
                                      "Coder:toolbox:LAPACKCallErrorInfo", 5, 4,
                                      14, &fname[0], 12, (int32_T)info_t);
      }
    }
    info = (int32_T)info_t;
    if ((int32_T)info_t > 0) {
      int32_T minmn;
      c_st.site = &lf_emlrtRSI;
      d_st.site = &of_emlrtRSI;
      info_t = LAPACKE_dgesvd(
          102, 'S', 'S', (ptrdiff_t)A_size[0], (ptrdiff_t)A_size[1], &V_data[0],
          (ptrdiff_t)A_size[0], &S_data[0], &U_data[0], (ptrdiff_t)A_size[0],
          &Vt_data[0], (ptrdiff_t)r, &superb_data[0]);
      minmn = muIntScalarMin_sint32(A_size[0], A_size[1]);
      for (j = 0; j < minmn; j++) {
        for (i = 0; i < V_size_idx_0; i++) {
          V_data[i + V_size_idx_0 * j] = Vt_data[j + r * i];
        }
      }
      e_st.site = &pf_emlrtRSI;
      if ((int32_T)info_t < 0) {
        if ((int32_T)info_t == -1010) {
          emlrtErrorWithMessageIdR2018a(&e_st, &g_emlrtRTEI, "MATLAB:nomem",
                                        "MATLAB:nomem", 0);
        } else {
          emlrtErrorWithMessageIdR2018a(&e_st, &h_emlrtRTEI,
                                        "Coder:toolbox:LAPACKCallErrorInfo",
                                        "Coder:toolbox:LAPACKCallErrorInfo", 5,
                                        4, 14, &cv[0], 12, (int32_T)info_t);
        }
      }
      info = (int32_T)info_t;
    } else {
      int32_T minmn;
      c_st.site = &kf_emlrtRSI;
      minmn = muIntScalarMin_sint32(A_size[0], A_size[1]);
      d_st.site = &rf_emlrtRSI;
      for (j = 0; j < minmn; j++) {
        d_st.site = &sf_emlrtRSI;
        for (i = 0; i < V_size_idx_0; i++) {
          V_data[i + V_size_idx_0 * j] = Vt_data[j + r * i];
        }
      }
    }
    if (info > 0) {
      emlrtErrorWithMessageIdR2018a(&b_st, &j_emlrtRTEI,
                                    "Coder:MATLAB:svd_NoConvergence",
                                    "Coder:MATLAB:svd_NoConvergence", 0);
    }
    absx = muDoubleScalarAbs(S_data[0]);
    if (muDoubleScalarIsInf(absx) || muDoubleScalarIsNaN(absx)) {
      absx = rtNaN;
    } else if (absx < 4.4501477170144028E-308) {
      absx = 4.94065645841247E-324;
    } else {
      frexp(absx, &exponent);
      absx = ldexp(1.0, exponent - 53);
    }
    absx *= (real_T)A_size[0];
    i = 0;
    exitg1 = false;
    while ((!exitg1) && (i <= r - 1)) {
      if (muDoubleScalarIsInf(S_data[i]) || muDoubleScalarIsNaN(S_data[i])) {
        absx = 1.7976931348623157E+308;
        exitg1 = true;
      } else {
        i++;
      }
    }
    r = 0;
    st.site = &gf_emlrtRSI;
    info = 0;
    while ((info <= V_size_idx_0 - 1) && (S_data[info] > absx)) {
      r++;
      info++;
    }
    if (r > 0) {
      st.site = &ff_emlrtRSI;
      if (r > 2147483646) {
        b_st.site = &cb_emlrtRSI;
        check_forloop_overflow_error(&b_st);
      }
      n_t = (ptrdiff_t)A_size[1];
      info_t = (ptrdiff_t)1;
      for (j = 0; j < r; j++) {
        absx = 1.0 / S_data[j];
        st.site = &ef_emlrtRSI;
        b_st.site = &wf_emlrtRSI;
        c_st.site = &xf_emlrtRSI;
        dscal(&n_t, &absx, &V_data[j * V_size_idx_0], &info_t);
      }
      st.site = &df_emlrtRSI;
      b_st.site = &yf_emlrtRSI;
      c_st.site = &ag_emlrtRSI;
      absx = 1.0;
      beta1 = 0.0;
      TRANSB1 = 'C';
      TRANSA1 = 'N';
      info_t = (ptrdiff_t)A_size[1];
      n_t = (ptrdiff_t)A_size[0];
      k_t = (ptrdiff_t)r;
      lda_t = (ptrdiff_t)A_size[1];
      ldb_t = (ptrdiff_t)A_size[0];
      ldc_t = (ptrdiff_t)A_size[1];
      dgemm(&TRANSA1, &TRANSB1, &info_t, &n_t, &k_t, &absx, &V_data[0], &lda_t,
            &U_data[0], &ldb_t, &beta1, &X_data[0], &ldc_t);
    }
  }
}

void pinv(const emlrtStack *sp, const real_T A_data[], const int32_T A_size[2],
          real_T X_data[], int32_T X_size[2])
{
  emlrtStack st;
  real_T tmp_data[16];
  int32_T b_A_size[2];
  int32_T i;
  int32_T i1;
  st.prev = sp;
  st.tls = sp->tls;
  if (A_size[0] < A_size[1]) {
    real_T b_A_data[16];
    int32_T tmp_size[2];
    int32_T b_loop_ub;
    int32_T loop_ub;
    loop_ub = A_size[1];
    b_A_size[0] = A_size[1];
    b_loop_ub = A_size[0];
    b_A_size[1] = A_size[0];
    for (i = 0; i < b_loop_ub; i++) {
      for (i1 = 0; i1 < loop_ub; i1++) {
        b_A_data[i1 + b_A_size[0] * i] = A_data[i + A_size[0] * i1];
      }
    }
    st.site = &bf_emlrtRSI;
    eml_pinv(&st, b_A_data, b_A_size, tmp_data, tmp_size);
    loop_ub = tmp_size[1];
    X_size[0] = tmp_size[1];
    b_loop_ub = tmp_size[0];
    X_size[1] = tmp_size[0];
    for (i = 0; i < b_loop_ub; i++) {
      for (i1 = 0; i1 < loop_ub; i1++) {
        X_data[i1 + X_size[0] * i] = tmp_data[i + tmp_size[0] * i1];
      }
    }
  } else {
    st.site = &cf_emlrtRSI;
    eml_pinv(&st, A_data, A_size, X_data, X_size);
  }
}

/* End of code generation (pinv.c) */
