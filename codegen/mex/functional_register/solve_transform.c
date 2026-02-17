/*
 * solve_transform.c
 *
 * Code generation for function 'solve_transform'
 *
 */

/* Include files */
#include "solve_transform.h"
#include "combineVectorElements.h"
#include "det.h"
#include "diag.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "mtimes.h"
#include "rt_nonfinite.h"
#include "svd.h"
#include <emmintrin.h>

/* Variable Definitions */
static emlrtRSInfo qi_emlrtRSI = {
    8,                 /* lineNo */
    "solve_transform", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pathName */
};

static emlrtRSInfo ri_emlrtRSI = {
    9,                 /* lineNo */
    "solve_transform", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pathName */
};

static emlrtRSInfo si_emlrtRSI = {
    14,                /* lineNo */
    "solve_transform", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pathName */
};

static emlrtRTEInfo ed_emlrtRTEI = {
    11,                /* lineNo */
    6,                 /* colNo */
    "solve_transform", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pName */
};

static emlrtRTEInfo fd_emlrtRTEI = {
    12,                /* lineNo */
    1,                 /* colNo */
    "solve_transform", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pName */
};

static emlrtRTEInfo gd_emlrtRTEI = {
    14,                /* lineNo */
    12,                /* colNo */
    "solve_transform", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pName */
};

static emlrtRTEInfo hd_emlrtRTEI = {
    14,                /* lineNo */
    5,                 /* colNo */
    "solve_transform", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pName */
};

static emlrtRTEInfo id_emlrtRTEI = {
    14,                /* lineNo */
    7,                 /* colNo */
    "solve_transform", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pName */
};

/* Function Definitions */
void solve_transform(const emlrtStack *sp, const emxArray_real_T *X,
                     const emxArray_real_T *Xp, real_T R[9], real_T t[3])
{
  __m128d r;
  emlrtStack b_st;
  emlrtStack st;
  emxArray_real_T *Q;
  emxArray_real_T *b;
  emxArray_real_T *r1;
  emxArray_real_T *r2;
  emxArray_real_T *y;
  real_T S[9];
  real_T a__1[9];
  real_T u[9];
  real_T v[9];
  real_T accumulatedData[3];
  real_T b_accumulatedData[3];
  const real_T *X_data;
  const real_T *Xp_data;
  real_T d;
  real_T d1;
  real_T d2;
  real_T *Q_data;
  int32_T i;
  int32_T i1;
  int32_T loop_ub;
  int32_T scalarLB;
  int32_T vectorUB;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  Xp_data = Xp->data;
  X_data = X->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  /*  Assumed nx3 lists */
  /*  w = ones(n,1);  % Weights for points, ones makes it unweighted */
  st.site = &qi_emlrtRSI;
  if (X->size[0] == 1) {
    emlrtErrorWithMessageIdR2018a(&st, &b_emlrtRTEI,
                                  "Coder:toolbox:autoDimIncompatibility",
                                  "Coder:toolbox:autoDimIncompatibility", 0);
  }
  b_st.site = &bg_emlrtRSI;
  combineVectorElements(&b_st, X, accumulatedData);
  r = _mm_loadu_pd(&accumulatedData[0]);
  _mm_storeu_pd(&accumulatedData[0], _mm_div_pd(r, _mm_set1_pd(X->size[0])));
  accumulatedData[2] /= (real_T)X->size[0];
  st.site = &ri_emlrtRSI;
  if (Xp->size[0] == 1) {
    emlrtErrorWithMessageIdR2018a(&st, &b_emlrtRTEI,
                                  "Coder:toolbox:autoDimIncompatibility",
                                  "Coder:toolbox:autoDimIncompatibility", 0);
  }
  b_st.site = &bg_emlrtRSI;
  combineVectorElements(&b_st, Xp, b_accumulatedData);
  r = _mm_loadu_pd(&b_accumulatedData[0]);
  _mm_storeu_pd(&b_accumulatedData[0], _mm_div_pd(r, _mm_set1_pd(Xp->size[0])));
  b_accumulatedData[2] /= (real_T)Xp->size[0];
  emxInit_real_T(sp, &r1, 2, &ed_emlrtRTEI);
  loop_ub = X->size[0];
  i = r1->size[0] * r1->size[1];
  r1->size[0] = X->size[0];
  r1->size[1] = 3;
  emxEnsureCapacity_real_T(sp, r1, i, &ed_emlrtRTEI);
  Q_data = r1->data;
  scalarLB = (loop_ub / 2) << 1;
  vectorUB = scalarLB - 2;
  for (i = 0; i < 3; i++) {
    for (i1 = 0; i1 <= vectorUB; i1 += 2) {
      _mm_storeu_pd(&Q_data[i1 + r1->size[0] * i],
                    _mm_sub_pd(_mm_loadu_pd(&X_data[i1 + X->size[0] * i]),
                               _mm_set1_pd(accumulatedData[i])));
    }
    for (i1 = scalarLB; i1 < loop_ub; i1++) {
      Q_data[i1 + r1->size[0] * i] =
          X_data[i1 + X->size[0] * i] - accumulatedData[i];
    }
  }
  emxInit_real_T(sp, &Q, 2, &fd_emlrtRTEI);
  i = Q->size[0] * Q->size[1];
  Q->size[0] = 3;
  scalarLB = Xp->size[0];
  Q->size[1] = Xp->size[0];
  emxEnsureCapacity_real_T(sp, Q, i, &fd_emlrtRTEI);
  Q_data = Q->data;
  for (i = 0; i < scalarLB; i++) {
    Q_data[3 * i] = Xp_data[i] - b_accumulatedData[0];
    Q_data[3 * i + 1] = Xp_data[i + Xp->size[0]] - b_accumulatedData[1];
    Q_data[3 * i + 2] = Xp_data[i + Xp->size[0] * 2] - b_accumulatedData[2];
  }
  /*  Compute the centered vectors */
  emxInit_real_T(sp, &y, 2, &hd_emlrtRTEI);
  st.site = &si_emlrtRSI;
  emxInit_real_T(&st, &r2, 1, &gd_emlrtRTEI);
  i = r2->size[0];
  r2->size[0] = X->size[0];
  emxEnsureCapacity_real_T(&st, r2, i, &gd_emlrtRTEI);
  Q_data = r2->data;
  for (i = 0; i < loop_ub; i++) {
    Q_data[i] = 1.0;
  }
  emxInit_real_T(&st, &b, 2, &id_emlrtRTEI);
  b_st.site = &si_emlrtRSI;
  diag(&b_st, r2, b);
  emxFree_real_T(&st, &r2);
  b_st.site = &oc_emlrtRSI;
  if (r1->size[0] != b->size[0]) {
    if ((b->size[0] == 1) && (b->size[1] == 1)) {
      emlrtErrorWithMessageIdR2018a(
          &b_st, &f_emlrtRTEI, "Coder:toolbox:mtimes_noDynamicScalarExpansion",
          "Coder:toolbox:mtimes_noDynamicScalarExpansion", 0);
    } else {
      emlrtErrorWithMessageIdR2018a(&b_st, &d_emlrtRTEI, "MATLAB:innerdim",
                                    "MATLAB:innerdim", 0);
    }
  }
  b_st.site = &gb_emlrtRSI;
  i_mtimes(&b_st, r1, b, y);
  emxFree_real_T(&st, &b);
  emxFree_real_T(&st, &r1);
  st.site = &si_emlrtRSI;
  b_st.site = &oc_emlrtRSI;
  if (y->size[1] != Q->size[1]) {
    emlrtErrorWithMessageIdR2018a(&b_st, &d_emlrtRTEI, "MATLAB:innerdim",
                                  "MATLAB:innerdim", 0);
  }
  j_mtimes(y, Q, S);
  emxFree_real_T(&st, &y);
  emxFree_real_T(&st, &Q);
  st.site = &oi_emlrtRSI;
  svd(&st, S, u, a__1, v);
  /*  Store answers in the array */
  /*  Determinant correction */
  for (i = 0; i < 9; i++) {
    S[i] = iv[i];
  }
  for (i = 0; i < 3; i++) {
    a__1[3 * i] = u[i];
    a__1[3 * i + 1] = u[i + 3];
    a__1[3 * i + 2] = u[i + 6];
  }
  for (i = 0; i < 3; i++) {
    d = v[i];
    d1 = v[i + 3];
    d2 = v[i + 6];
    for (i1 = 0; i1 < 3; i1++) {
      u[i + 3 * i1] =
          (d * a__1[3 * i1] + d1 * a__1[3 * i1 + 1]) + d2 * a__1[3 * i1 + 2];
    }
  }
  st.site = &pi_emlrtRSI;
  S[8] = det(&st, u);
  for (i = 0; i < 3; i++) {
    real_T d3;
    d = v[i];
    d1 = v[i + 3];
    d2 = v[i + 6];
    for (i1 = 0; i1 < 3; i1++) {
      u[i + 3 * i1] = (d * S[3 * i1] + d1 * S[3 * i1 + 1]) + d2 * S[3 * i1 + 2];
    }
    d = 0.0;
    d1 = u[i];
    d2 = u[i + 3];
    d3 = u[i + 6];
    for (i1 = 0; i1 < 3; i1++) {
      real_T d4;
      d4 = (d1 * a__1[3 * i1] + d2 * a__1[3 * i1 + 1]) + d3 * a__1[3 * i1 + 2];
      R[i + 3 * i1] = d4;
      d += d4 * accumulatedData[i1];
    }
    t[i] = b_accumulatedData[i] - d;
  }
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
}

/* End of code generation (solve_transform.c) */
