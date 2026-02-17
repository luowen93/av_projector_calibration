/*
 * mtimes.c
 *
 * Code generation for function 'mtimes'
 *
 */

/* Include files */
#include "mtimes.h"
#include "functional_register_data.h"
#include "functional_register_emxutil.h"
#include "functional_register_types.h"
#include "rt_nonfinite.h"
#include "blas.h"
#include <stddef.h>
#include <string.h>

/* Variable Definitions */
static emlrtRTEInfo nc_emlrtRTEI = {
    140,      /* lineNo */
    5,        /* colNo */
    "mtimes", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "blas\\mtimes.m" /* pName */
};

/* Function Definitions */
void b_mtimes(const emxArray_real_T *A, const emxArray_real_T *B, real_T C[144])
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  const real_T *A_data;
  const real_T *B_data;
  real_T alpha1;
  real_T beta1;
  char_T TRANSA1;
  char_T TRANSB1;
  B_data = B->data;
  A_data = A->data;
  if ((A->size[0] == 0) || (B->size[0] == 0)) {
    memset(&C[0], 0, 144U * sizeof(real_T));
  } else {
    TRANSB1 = 'N';
    TRANSA1 = 'T';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)12;
    n_t = (ptrdiff_t)12;
    k_t = (ptrdiff_t)A->size[0];
    lda_t = (ptrdiff_t)A->size[0];
    ldb_t = (ptrdiff_t)B->size[0];
    ldc_t = (ptrdiff_t)12;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
          &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C[0], &ldc_t);
  }
}

void c_mtimes(const real_T A_data[], int32_T A_size, const real_T B_data[],
              const int32_T B_size[2], real_T C_data[], int32_T C_size[2])
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  real_T alpha1;
  real_T beta1;
  char_T TRANSA1;
  char_T TRANSB1;
  if (A_size == 0) {
    int32_T loop_ub;
    C_size[0] = 1;
    loop_ub = B_size[1];
    C_size[1] = B_size[1];
    if (loop_ub - 1 >= 0) {
      memset(&C_data[0], 0, (uint32_T)loop_ub * sizeof(real_T));
    }
  } else {
    TRANSB1 = 'N';
    TRANSA1 = 'T';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)1;
    n_t = (ptrdiff_t)B_size[1];
    k_t = (ptrdiff_t)A_size;
    lda_t = (ptrdiff_t)A_size;
    ldb_t = (ptrdiff_t)B_size[0];
    ldc_t = (ptrdiff_t)1;
    C_size[0] = 1;
    C_size[1] = B_size[1];
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
          &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
  }
}

void d_mtimes(const real_T A_data[], const int32_T A_size[2],
              const real_T B_data[], const int32_T B_size[2], real_T C_data[],
              int32_T C_size[2])
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  real_T alpha1;
  real_T beta1;
  char_T TRANSA1;
  char_T TRANSB1;
  TRANSB1 = 'N';
  TRANSA1 = 'T';
  alpha1 = 1.0;
  beta1 = 0.0;
  m_t = (ptrdiff_t)A_size[1];
  n_t = (ptrdiff_t)B_size[1];
  k_t = (ptrdiff_t)6;
  lda_t = (ptrdiff_t)6;
  ldb_t = (ptrdiff_t)6;
  ldc_t = (ptrdiff_t)A_size[1];
  C_size[0] = A_size[1];
  C_size[1] = B_size[1];
  dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
        &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
}

void e_mtimes(const real_T A_data[], const int32_T A_size[2],
              const real_T B_data[], real_T C_data[], int32_T C_size[2])
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  real_T alpha1;
  real_T beta1;
  char_T TRANSA1;
  char_T TRANSB1;
  TRANSB1 = 'T';
  TRANSA1 = 'N';
  alpha1 = 1.0;
  beta1 = 0.0;
  m_t = (ptrdiff_t)A_size[0];
  n_t = (ptrdiff_t)6;
  k_t = (ptrdiff_t)A_size[1];
  lda_t = (ptrdiff_t)A_size[0];
  ldb_t = (ptrdiff_t)6;
  ldc_t = (ptrdiff_t)A_size[0];
  C_size[0] = A_size[0];
  C_size[1] = 6;
  dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
        &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
}

int32_T f_mtimes(const real_T A_data[], const int32_T A_size[2],
                 const real_T B[6], real_T C_data[])
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  real_T alpha1;
  real_T beta1;
  int32_T C_size;
  char_T TRANSA1;
  char_T TRANSB1;
  TRANSB1 = 'N';
  TRANSA1 = 'N';
  alpha1 = 1.0;
  beta1 = 0.0;
  m_t = (ptrdiff_t)A_size[0];
  n_t = (ptrdiff_t)1;
  k_t = (ptrdiff_t)6;
  lda_t = (ptrdiff_t)A_size[0];
  ldb_t = (ptrdiff_t)6;
  ldc_t = (ptrdiff_t)A_size[0];
  C_size = A_size[0];
  dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
        &lda_t, (real_T *)&B[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
  return C_size;
}

void g_mtimes(const emlrtStack *sp, const emxArray_real_T *A,
              const real_T B[12], emxArray_real_T *C)
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack st;
  const real_T *A_data;
  real_T alpha1;
  real_T beta1;
  real_T *C_data;
  char_T TRANSA1;
  char_T TRANSB1;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  A_data = A->data;
  if (A->size[0] == 0) {
    C->size[0] = 0;
    C->size[1] = 3;
  } else {
    int32_T i;
    st.site = &hb_emlrtRSI;
    b_st.site = &ib_emlrtRSI;
    TRANSB1 = 'N';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)A->size[0];
    n_t = (ptrdiff_t)3;
    k_t = (ptrdiff_t)4;
    lda_t = (ptrdiff_t)A->size[0];
    ldb_t = (ptrdiff_t)4;
    ldc_t = (ptrdiff_t)A->size[0];
    i = C->size[0] * C->size[1];
    C->size[0] = A->size[0];
    C->size[1] = 3;
    emxEnsureCapacity_real_T(&b_st, C, i, &v_emlrtRTEI);
    C_data = C->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
          &lda_t, (real_T *)&B[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
  }
}

real_T h_mtimes(const emxArray_real_T *A, const emxArray_real_T *B)
{
  ptrdiff_t incx_t;
  ptrdiff_t incy_t;
  ptrdiff_t n_t;
  const real_T *A_data;
  const real_T *B_data;
  real_T C;
  B_data = B->data;
  A_data = A->data;
  if (A->size[0] < 1) {
    C = 0.0;
  } else {
    n_t = (ptrdiff_t)A->size[0];
    incx_t = (ptrdiff_t)1;
    incy_t = (ptrdiff_t)1;
    C = ddot(&n_t, (real_T *)&A_data[0], &incx_t, (real_T *)&B_data[0],
             &incy_t);
  }
  return C;
}

void i_mtimes(const emlrtStack *sp, const emxArray_real_T *A,
              const emxArray_real_T *B, emxArray_real_T *C)
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack st;
  const real_T *A_data;
  const real_T *B_data;
  real_T alpha1;
  real_T beta1;
  real_T *C_data;
  int32_T i;
  char_T TRANSA1;
  char_T TRANSB1;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  B_data = B->data;
  A_data = A->data;
  if ((A->size[0] == 0) || (B->size[0] == 0) || (B->size[1] == 0)) {
    int32_T loop_ub_tmp;
    i = C->size[0] * C->size[1];
    C->size[0] = 3;
    C->size[1] = B->size[1];
    emxEnsureCapacity_real_T(sp, C, i, &nc_emlrtRTEI);
    C_data = C->data;
    loop_ub_tmp = 3 * B->size[1];
    for (i = 0; i < loop_ub_tmp; i++) {
      C_data[i] = 0.0;
    }
  } else {
    st.site = &hb_emlrtRSI;
    b_st.site = &ib_emlrtRSI;
    TRANSB1 = 'N';
    TRANSA1 = 'T';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)3;
    n_t = (ptrdiff_t)B->size[1];
    k_t = (ptrdiff_t)A->size[0];
    lda_t = (ptrdiff_t)A->size[0];
    ldb_t = (ptrdiff_t)B->size[0];
    ldc_t = (ptrdiff_t)3;
    i = C->size[0] * C->size[1];
    C->size[0] = 3;
    C->size[1] = B->size[1];
    emxEnsureCapacity_real_T(&b_st, C, i, &v_emlrtRTEI);
    C_data = C->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
          &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
  }
}

void j_mtimes(const emxArray_real_T *A, const emxArray_real_T *B, real_T C[9])
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  const real_T *A_data;
  const real_T *B_data;
  real_T alpha1;
  real_T beta1;
  char_T TRANSA1;
  char_T TRANSB1;
  B_data = B->data;
  A_data = A->data;
  if ((A->size[1] == 0) || (B->size[1] == 0)) {
    memset(&C[0], 0, 9U * sizeof(real_T));
  } else {
    TRANSB1 = 'T';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)3;
    n_t = (ptrdiff_t)3;
    k_t = (ptrdiff_t)A->size[1];
    lda_t = (ptrdiff_t)3;
    ldb_t = (ptrdiff_t)3;
    ldc_t = (ptrdiff_t)3;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A_data[0],
          &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C[0], &ldc_t);
  }
}

void k_mtimes(const emlrtStack *sp, const real_T A[12],
              const emxArray_real_T *B, emxArray_real_T *C)
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack st;
  const real_T *B_data;
  real_T alpha1;
  real_T beta1;
  real_T *C_data;
  int32_T i;
  char_T TRANSA1;
  char_T TRANSB1;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  B_data = B->data;
  if ((B->size[0] == 0) || (B->size[1] == 0)) {
    int32_T loop_ub_tmp;
    i = C->size[0] * C->size[1];
    C->size[0] = 3;
    C->size[1] = B->size[1];
    emxEnsureCapacity_real_T(sp, C, i, &nc_emlrtRTEI);
    C_data = C->data;
    loop_ub_tmp = 3 * B->size[1];
    for (i = 0; i < loop_ub_tmp; i++) {
      C_data[i] = 0.0;
    }
  } else {
    st.site = &hb_emlrtRSI;
    b_st.site = &ib_emlrtRSI;
    TRANSB1 = 'N';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)3;
    n_t = (ptrdiff_t)B->size[1];
    k_t = (ptrdiff_t)4;
    lda_t = (ptrdiff_t)3;
    ldb_t = (ptrdiff_t)B->size[0];
    ldc_t = (ptrdiff_t)3;
    i = C->size[0] * C->size[1];
    C->size[0] = 3;
    C->size[1] = B->size[1];
    emxEnsureCapacity_real_T(&b_st, C, i, &v_emlrtRTEI);
    C_data = C->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A[0],
          &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
  }
}

void l_mtimes(const emlrtStack *sp, const real_T A[9], const emxArray_real_T *B,
              emxArray_real_T *C)
{
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack st;
  const real_T *B_data;
  real_T alpha1;
  real_T beta1;
  real_T *C_data;
  char_T TRANSA1;
  char_T TRANSB1;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  B_data = B->data;
  if (B->size[0] == 0) {
    C->size[0] = 3;
    C->size[1] = 0;
  } else {
    int32_T i;
    st.site = &hb_emlrtRSI;
    b_st.site = &ib_emlrtRSI;
    TRANSB1 = 'T';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)3;
    n_t = (ptrdiff_t)B->size[0];
    k_t = (ptrdiff_t)3;
    lda_t = (ptrdiff_t)3;
    ldb_t = (ptrdiff_t)B->size[0];
    ldc_t = (ptrdiff_t)3;
    i = C->size[0] * C->size[1];
    C->size[0] = 3;
    C->size[1] = B->size[0];
    emxEnsureCapacity_real_T(&b_st, C, i, &v_emlrtRTEI);
    C_data = C->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A[0],
          &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
  }
}

void mtimes(const emlrtStack *sp, const emxArray_real_T *B, emxArray_real_T *C)
{
  static const real_T A[16] = {1.0,
                               -3.8857805861880479E-16,
                               -5.5511151231257827E-17,
                               -0.99999999999999944,
                               3.8857805861880479E-16,
                               1.0,
                               -5.5511151231257827E-17,
                               -1.0,
                               1.1102230246251565E-16,
                               0.0,
                               0.99999999999999956,
                               -0.99999999999999933,
                               -2.7755575615628914E-17,
                               4.4408920985006262E-16,
                               2.4980018054066022E-16,
                               0.99999999999999956};
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack st;
  const real_T *B_data;
  real_T alpha1;
  real_T beta1;
  real_T *C_data;
  int32_T i;
  char_T TRANSA1;
  char_T TRANSB1;
  st.prev = sp;
  st.tls = sp->tls;
  b_st.prev = &st;
  b_st.tls = st.tls;
  B_data = B->data;
  if ((B->size[0] == 0) || (B->size[1] == 0)) {
    int32_T loop_ub_tmp;
    i = C->size[0] * C->size[1];
    C->size[0] = 4;
    C->size[1] = B->size[1];
    emxEnsureCapacity_real_T(sp, C, i, &nc_emlrtRTEI);
    C_data = C->data;
    loop_ub_tmp = B->size[1] << 2;
    for (i = 0; i < loop_ub_tmp; i++) {
      C_data[i] = 0.0;
    }
  } else {
    st.site = &hb_emlrtRSI;
    b_st.site = &ib_emlrtRSI;
    TRANSB1 = 'N';
    TRANSA1 = 'N';
    alpha1 = 1.0;
    beta1 = 0.0;
    m_t = (ptrdiff_t)4;
    n_t = (ptrdiff_t)B->size[1];
    k_t = (ptrdiff_t)4;
    lda_t = (ptrdiff_t)4;
    ldb_t = (ptrdiff_t)B->size[0];
    ldc_t = (ptrdiff_t)4;
    i = C->size[0] * C->size[1];
    C->size[0] = 4;
    C->size[1] = B->size[1];
    emxEnsureCapacity_real_T(&b_st, C, i, &v_emlrtRTEI);
    C_data = C->data;
    dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, (real_T *)&A[0],
          &lda_t, (real_T *)&B_data[0], &ldb_t, &beta1, &C_data[0], &ldc_t);
  }
}

/* End of code generation (mtimes.c) */
