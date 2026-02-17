/*
 * eig.c
 *
 * Code generation for function 'eig'
 *
 */

/* Include files */
#include "eig.h"
#include "anyNonFinite.h"
#include "functional_register_data.h"
#include "rt_nonfinite.h"
#include "warning.h"
#include "xgehrd.h"
#include "lapacke.h"
#include "mwmathutil.h"
#include <stddef.h>
#include <string.h>

/* Variable Definitions */
static emlrtRSInfo pc_emlrtRSI = {
    81,    /* lineNo */
    "eig", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\eig.m" /* pathName
                                                                       */
};

static emlrtRSInfo qc_emlrtRSI = {
    125,   /* lineNo */
    "eig", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\eig.m" /* pathName
                                                                       */
};

static emlrtRSInfo rc_emlrtRSI = {
    133,   /* lineNo */
    "eig", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\eig.m" /* pathName
                                                                       */
};

static emlrtRSInfo sc_emlrtRSI = {
    141,   /* lineNo */
    "eig", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\eig.m" /* pathName
                                                                       */
};

static emlrtRSInfo wc_emlrtRSI = {
    27,                     /* lineNo */
    "eigHermitianStandard", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\private\\eigHerm"
    "itianStandard.m" /* pathName */
};

static emlrtRSInfo xc_emlrtRSI = {
    40,                     /* lineNo */
    "eigHermitianStandard", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\private\\eigHerm"
    "itianStandard.m" /* pathName */
};

static emlrtRSInfo yc_emlrtRSI = {
    10,        /* lineNo */
    "xsyheev", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xsyheev.m" /* pathName */
};

static emlrtRSInfo ad_emlrtRSI = {
    61,              /* lineNo */
    "ceval_xsyheev", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xsyheev.m" /* pathName */
};

static emlrtRSInfo be_emlrtRSI = {
    12,                         /* lineNo */
    "eigSkewHermitianStandard", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\private\\eigSkew"
    "HermitianStandard.m" /* pathName */
};

static emlrtRSInfo ce_emlrtRSI = {
    22,                             /* lineNo */
    "eigRealSkewSymmetricStandard", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\private\\eigReal"
    "SkewSymmetricStandard.m" /* pathName */
};

static emlrtRSInfo de_emlrtRSI = {
    35,      /* lineNo */
    "schur", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\schur.m" /* pathName
                                                                         */
};

static emlrtRSInfo ee_emlrtRSI = {
    66,      /* lineNo */
    "schur", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\schur.m" /* pathName
                                                                         */
};

static emlrtRSInfo fe_emlrtRSI = {
    69,      /* lineNo */
    "schur", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\schur.m" /* pathName
                                                                         */
};

static emlrtRSInfo ge_emlrtRSI = {
    70,      /* lineNo */
    "schur", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\schur.m" /* pathName
                                                                         */
};

static emlrtRSInfo he_emlrtRSI = {
    83,      /* lineNo */
    "schur", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\schur.m" /* pathName
                                                                         */
};

static emlrtRSInfo pe_emlrtRSI = {
    72,                /* lineNo */
    "ceval_xungorghr", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xungorghr.m" /* pathName */
};

static emlrtRSInfo qe_emlrtRSI = {
    11,          /* lineNo */
    "xungorghr", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xungorghr.m" /* pathName */
};

static emlrtRSInfo re_emlrtRSI = {
    17,       /* lineNo */
    "xhseqr", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xhseqr.m" /* pathName */
};

static emlrtRSInfo se_emlrtRSI = {
    128,            /* lineNo */
    "ceval_xhseqr", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xhseqr.m" /* pathName */
};

static emlrtRSInfo te_emlrtRSI = {
    26,            /* lineNo */
    "eigStandard", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\private\\eigStan"
    "dard.m" /* pathName */
};

static emlrtRSInfo ue_emlrtRSI = {
    45,            /* lineNo */
    "eigStandard", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\private\\eigStan"
    "dard.m" /* pathName */
};

static emlrtRSInfo ve_emlrtRSI = {
    159,           /* lineNo */
    "ceval_xgeev", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgeev.m" /* pathName */
};

static emlrtRSInfo we_emlrtRSI = {
    40,      /* lineNo */
    "xgeev", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgeev.m" /* pathName */
};

/* Function Definitions */
void eig(const emlrtStack *sp, const real_T A[144], creal_T V[144],
         creal_T D[144])
{
  static const char_T b_fname[14] = {'L', 'A', 'P', 'A', 'C', 'K', 'E',
                                     '_', 'd', 'g', 'e', 'e', 'v', 'x'};
  static const char_T c_fname[14] = {'L', 'A', 'P', 'A', 'C', 'K', 'E',
                                     '_', 'd', 'o', 'r', 'g', 'h', 'r'};
  static const char_T d_fname[14] = {'L', 'A', 'P', 'A', 'C', 'K', 'E',
                                     '_', 'd', 'h', 's', 'e', 'q', 'r'};
  static const char_T fname[13] = {'L', 'A', 'P', 'A', 'C', 'K', 'E',
                                   '_', 'd', 's', 'y', 'e', 'v'};
  ptrdiff_t ihi_t;
  ptrdiff_t ilo_t;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack f_st;
  emlrtStack st;
  real_T b_A[144];
  real_T vright[144];
  real_T scale[12];
  real_T wimag[12];
  real_T wreal[12];
  real_T tau[11];
  real_T abnrm;
  real_T rconde;
  real_T rcondv;
  real_T vleft;
  int32_T b_i;
  int32_T i;
  int32_T istart;
  int32_T j;
  st.prev = sp;
  st.tls = sp->tls;
  st.site = &pc_emlrtRSI;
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
  if (anyNonFinite(A)) {
    for (i = 0; i < 144; i++) {
      V[i].re = rtNaN;
      V[i].im = 0.0;
      D[i].re = 0.0;
      D[i].im = 0.0;
    }
    for (istart = 0; istart < 12; istart++) {
      i = istart + 12 * istart;
      D[i].re = rtNaN;
      D[i].im = 0.0;
    }
  } else {
    int32_T exitg1;
    boolean_T exitg2;
    boolean_T p;
    p = true;
    j = 0;
    exitg2 = false;
    while ((!exitg2) && (j < 12)) {
      b_i = 0;
      do {
        exitg1 = 0;
        if (b_i <= j) {
          if (!(A[b_i + 12 * j] == A[j + 12 * b_i])) {
            p = false;
            exitg1 = 1;
          } else {
            b_i++;
          }
        } else {
          j++;
          exitg1 = 2;
        }
      } while (exitg1 == 0);
      if (exitg1 == 1) {
        exitg2 = true;
      }
    }
    if (p) {
      ptrdiff_t info_t;
      st.site = &qc_emlrtRSI;
      b_st.site = &wc_emlrtRSI;
      memcpy(&b_A[0], &A[0], 144U * sizeof(real_T));
      c_st.site = &yc_emlrtRSI;
      ilo_t = (ptrdiff_t)12;
      info_t = LAPACKE_dsyev(102, 'V', 'L', ilo_t, &b_A[0], ilo_t, &scale[0]);
      d_st.site = &ad_emlrtRSI;
      if ((int32_T)info_t < 0) {
        if ((int32_T)info_t == -1010) {
          emlrtErrorWithMessageIdR2018a(&d_st, &g_emlrtRTEI, "MATLAB:nomem",
                                        "MATLAB:nomem", 0);
        } else {
          emlrtErrorWithMessageIdR2018a(&d_st, &h_emlrtRTEI,
                                        "Coder:toolbox:LAPACKCallErrorInfo",
                                        "Coder:toolbox:LAPACKCallErrorInfo", 5,
                                        4, 13, &fname[0], 12, (int32_T)info_t);
        }
      }
      memset(&D[0], 0, 144U * sizeof(creal_T));
      for (b_i = 0; b_i < 12; b_i++) {
        i = b_i + 12 * b_i;
        D[i].re = scale[b_i];
        D[i].im = 0.0;
      }
      for (i = 0; i < 144; i++) {
        V[i].re = b_A[i];
        V[i].im = 0.0;
      }
      if ((int32_T)info_t != 0) {
        b_st.site = &xc_emlrtRSI;
        warning(&b_st);
      }
    } else {
      p = true;
      j = 0;
      exitg2 = false;
      while ((!exitg2) && (j < 12)) {
        b_i = 0;
        do {
          exitg1 = 0;
          if (b_i <= j) {
            if (!(A[b_i + 12 * j] == -A[j + 12 * b_i])) {
              p = false;
              exitg1 = 1;
            } else {
              b_i++;
            }
          } else {
            j++;
            exitg1 = 2;
          }
        } while (exitg1 == 0);
        if (exitg1 == 1) {
          exitg2 = true;
        }
      }
      if (p) {
        st.site = &rc_emlrtRSI;
        b_st.site = &be_emlrtRSI;
        c_st.site = &ce_emlrtRSI;
        d_st.site = &de_emlrtRSI;
        if (anyNonFinite(A)) {
          for (i = 0; i < 144; i++) {
            vright[i] = rtNaN;
          }
          istart = 2;
          for (j = 0; j < 11; j++) {
            if (istart <= 12) {
              memset(&vright[(j * 12 + istart) + -1], 0,
                     (uint32_T)(-istart + 13) * sizeof(real_T));
            }
            istart++;
          }
          for (i = 0; i < 144; i++) {
            b_A[i] = rtNaN;
          }
        } else {
          ptrdiff_t info_t;
          boolean_T b_p;
          memcpy(&b_A[0], &A[0], 144U * sizeof(real_T));
          d_st.site = &ee_emlrtRSI;
          xgehrd(&d_st, b_A, tau);
          d_st.site = &fe_emlrtRSI;
          memcpy(&vright[0], &b_A[0], 144U * sizeof(real_T));
          e_st.site = &qe_emlrtRSI;
          info_t =
              LAPACKE_dorghr(102, (ptrdiff_t)12, (ptrdiff_t)1, (ptrdiff_t)12,
                             &vright[0], (ptrdiff_t)12, &tau[0]);
          f_st.site = &pe_emlrtRSI;
          if ((int32_T)info_t != 0) {
            p = true;
            b_p = false;
            if ((int32_T)info_t == -5) {
              b_p = true;
            } else if ((int32_T)info_t == -7) {
              b_p = true;
            }
            if (!b_p) {
              if ((int32_T)info_t == -1010) {
                emlrtErrorWithMessageIdR2018a(
                    &f_st, &g_emlrtRTEI, "MATLAB:nomem", "MATLAB:nomem", 0);
              } else {
                emlrtErrorWithMessageIdR2018a(
                    &f_st, &h_emlrtRTEI, "Coder:toolbox:LAPACKCallErrorInfo",
                    "Coder:toolbox:LAPACKCallErrorInfo", 5, 4, 14, &c_fname[0],
                    12, (int32_T)info_t);
              }
            }
          } else {
            p = false;
          }
          if (p) {
            for (i = 0; i < 144; i++) {
              vright[i] = rtNaN;
            }
          }
          d_st.site = &ge_emlrtRSI;
          e_st.site = &re_emlrtRSI;
          ilo_t = (ptrdiff_t)12;
          info_t = LAPACKE_dhseqr(102, 'S', 'V', ilo_t, (ptrdiff_t)1,
                                  (ptrdiff_t)12, &b_A[0], ilo_t, &scale[0],
                                  &wreal[0], &vright[0], (ptrdiff_t)12);
          f_st.site = &se_emlrtRSI;
          if ((int32_T)info_t < 0) {
            p = true;
            b_p = false;
            if ((int32_T)info_t == -7) {
              b_p = true;
            } else if ((int32_T)info_t == -11) {
              b_p = true;
            }
            if (!b_p) {
              if ((int32_T)info_t == -1010) {
                emlrtErrorWithMessageIdR2018a(
                    &f_st, &g_emlrtRTEI, "MATLAB:nomem", "MATLAB:nomem", 0);
              } else {
                emlrtErrorWithMessageIdR2018a(
                    &f_st, &h_emlrtRTEI, "Coder:toolbox:LAPACKCallErrorInfo",
                    "Coder:toolbox:LAPACKCallErrorInfo", 5, 4, 14, &d_fname[0],
                    12, (int32_T)info_t);
              }
            }
          } else {
            p = false;
          }
          if (p) {
            for (i = 0; i < 144; i++) {
              b_A[i] = rtNaN;
              vright[i] = rtNaN;
            }
          }
          if ((int32_T)info_t != 0) {
            d_st.site = &he_emlrtRSI;
            b_warning(&d_st);
          }
        }
        memset(&D[0], 0, 144U * sizeof(creal_T));
        b_i = 1;
        do {
          exitg1 = 0;
          if (b_i <= 12) {
            if (b_i != 12) {
              i = b_i + 12 * (b_i - 1);
              vleft = b_A[i];
              if (vleft != 0.0) {
                vleft = muDoubleScalarAbs(vleft);
                D[i - 1].re = 0.0;
                D[i - 1].im = vleft;
                i = b_i + 12 * b_i;
                D[i].re = 0.0;
                D[i].im = -vleft;
                b_i += 2;
              } else {
                b_i++;
              }
            } else {
              b_i++;
            }
          } else {
            exitg1 = 1;
          }
        } while (exitg1 == 0);
        for (i = 0; i < 144; i++) {
          V[i].re = vright[i];
          V[i].im = 0.0;
        }
        j = 1;
        do {
          exitg1 = 0;
          if (j <= 12) {
            if (j != 12) {
              i = 12 * (j - 1);
              vleft = b_A[j + i];
              if (vleft != 0.0) {
                if (vleft < 0.0) {
                  istart = 1;
                } else {
                  istart = -1;
                }
                for (b_i = 0; b_i < 12; b_i++) {
                  int32_T i1;
                  int32_T im_tmp;
                  im_tmp = b_i + i;
                  vleft = V[im_tmp].re;
                  i1 = b_i + 12 * j;
                  abnrm = (real_T)istart * V[i1].re;
                  if (abnrm == 0.0) {
                    V[im_tmp].re = vleft / 1.4142135623730951;
                    V[im_tmp].im = 0.0;
                  } else if (vleft == 0.0) {
                    V[im_tmp].re = 0.0;
                    V[im_tmp].im = abnrm / 1.4142135623730951;
                  } else {
                    V[im_tmp].re = vleft / 1.4142135623730951;
                    V[im_tmp].im = abnrm / 1.4142135623730951;
                  }
                  V[i1].re = V[im_tmp].re;
                  V[i1].im = -V[im_tmp].im;
                }
                j += 2;
              } else {
                j++;
              }
            } else {
              j++;
            }
          } else {
            exitg1 = 1;
          }
        } while (exitg1 == 0);
      } else {
        ptrdiff_t info_t;
        creal_T W[12];
        st.site = &sc_emlrtRSI;
        b_st.site = &te_emlrtRSI;
        c_st.site = &we_emlrtRSI;
        memcpy(&b_A[0], &A[0], 144U * sizeof(real_T));
        info_t = LAPACKE_dgeevx(102, 'B', 'N', 'V', 'N', (ptrdiff_t)12, &b_A[0],
                                (ptrdiff_t)12, &wreal[0], &wimag[0], &vleft,
                                (ptrdiff_t)1, &vright[0], (ptrdiff_t)12, &ilo_t,
                                &ihi_t, &scale[0], &abnrm, &rconde, &rcondv);
        d_st.site = &ve_emlrtRSI;
        if ((int32_T)info_t < 0) {
          if ((int32_T)info_t == -1010) {
            emlrtErrorWithMessageIdR2018a(&d_st, &g_emlrtRTEI, "MATLAB:nomem",
                                          "MATLAB:nomem", 0);
          } else {
            emlrtErrorWithMessageIdR2018a(
                &d_st, &h_emlrtRTEI, "Coder:toolbox:LAPACKCallErrorInfo",
                "Coder:toolbox:LAPACKCallErrorInfo", 5, 4, 14, &b_fname[0], 12,
                (int32_T)info_t);
          }
        }
        for (b_i = 0; b_i < 12; b_i++) {
          W[b_i].re = wreal[b_i];
          W[b_i].im = wimag[b_i];
        }
        for (i = 0; i < 144; i++) {
          V[i].re = vright[i];
          V[i].im = 0.0;
        }
        for (b_i = 0; b_i < 11; b_i++) {
          if ((wimag[b_i] > 0.0) && (wimag[b_i + 1] < 0.0)) {
            for (j = 0; j < 12; j++) {
              int32_T im_tmp;
              istart = j + 12 * b_i;
              im_tmp = j + 12 * (b_i + 1);
              vleft = V[im_tmp].re;
              V[istart].im = vleft;
              V[im_tmp].re = V[istart].re;
              V[im_tmp].im = -vleft;
            }
          }
        }
        memset(&D[0], 0, 144U * sizeof(creal_T));
        for (istart = 0; istart < 12; istart++) {
          D[istart + 12 * istart] = W[istart];
        }
        if ((int32_T)info_t != 0) {
          b_st.site = &ue_emlrtRSI;
          warning(&b_st);
        }
      }
    }
  }
}

/* End of code generation (eig.c) */
