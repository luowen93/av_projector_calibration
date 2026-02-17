/*
 * functional_solve_projection.c
 *
 * Code generation for function 'functional_solve_projection'
 *
 */

/* Include files */
#include "functional_solve_projection.h"
#include "Rq.h"
#include "any.h"
#include "det.h"
#include "functional_solve_projection_data.h"
#include "functional_solve_projection_emxutil.h"
#include "functional_solve_projection_types.h"
#include "mldivide.h"
#include "norm.h"
#include "ray_explicit_hom.h"
#include "rt_nonfinite.h"
#include "sumMatrixIncludeNaN.h"
#include "xzsvdc.h"
#include "blas.h"
#include "mwmathutil.h"
#include <emmintrin.h>
#include <stddef.h>

/* Variable Definitions */
static emlrtRSInfo emlrtRSI = {
    29,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo b_emlrtRSI = {
    41,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo c_emlrtRSI = {
    45,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo d_emlrtRSI = {
    46,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo e_emlrtRSI = {
    52,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo f_emlrtRSI = {
    54,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo g_emlrtRSI = {
    55,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo h_emlrtRSI = {
    58,                            /* lineNo */
    "functional_solve_projection", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pathName */
};

static emlrtRSInfo l_emlrtRSI =
    {
        5,        /* lineNo */
        "ags2ei", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pathName */
};

static emlrtRSInfo m_emlrtRSI =
    {
        6,        /* lineNo */
        "ags2ei", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pathName */
};

static emlrtRSInfo n_emlrtRSI =
    {
        8,        /* lineNo */
        "ags2ei", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pathName */
};

static emlrtRSInfo t_emlrtRSI =
    {
        94,                  /* lineNo */
        "eml_mtimes_helper", /* fcnName */
        "C:\\Program "
        "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\ops\\eml_mtimes_"
        "helper.m" /* pathName */
};

static emlrtRSInfo u_emlrtRSI = {
    142,      /* lineNo */
    "mtimes", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "blas\\mtimes.m" /* pathName */
};

static emlrtRSInfo v_emlrtRSI = {
    178,           /* lineNo */
    "mtimes_blas", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "blas\\mtimes.m" /* pathName */
};

static emlrtRSInfo w_emlrtRSI =
    {
        3,        /* lineNo */
        "ei2ags", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pathName */
};

static emlrtRSInfo x_emlrtRSI =
    {
        4,        /* lineNo */
        "ei2ags", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pathName */
};

static emlrtRSInfo y_emlrtRSI =
    {
        6,        /* lineNo */
        "ei2ags", /* fcnName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pathName */
};

static emlrtRSInfo ab_emlrtRSI = {
    15,                /* lineNo */
    "solve_transform", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pathName */
};

static emlrtRSInfo bb_emlrtRSI = {
    23,                /* lineNo */
    "solve_transform", /* fcnName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+utils\\solve_"
    "transform.m" /* pathName */
};

static emlrtRSInfo cb_emlrtRSI = {
    14,    /* lineNo */
    "svd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\svd.m" /* pathName
                                                                       */
};

static emlrtRSInfo db_emlrtRSI = {
    36,    /* lineNo */
    "svd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\matfun\\svd.m" /* pathName
                                                                       */
};

static emlrtRSInfo eb_emlrtRSI = {
    29,             /* lineNo */
    "anyNonFinite", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\anyNonFinite."
    "m" /* pathName */
};

static emlrtRSInfo fb_emlrtRSI =
    {
        44,          /* lineNo */
        "vAllOrAny", /* fcnName */
        "C:\\Program "
        "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+"
        "internal\\vAllOrAny.m" /* pathName */
};

static emlrtRSInfo hb_emlrtRSI = {
    52,    /* lineNo */
    "svd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\svd.m" /* pathName
                                                                          */
};

static emlrtRSInfo ib_emlrtRSI = {
    107,          /* lineNo */
    "callLAPACK", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\svd.m" /* pathName
                                                                          */
};

static emlrtRSInfo jb_emlrtRSI = {
    34,       /* lineNo */
    "xgesvd", /* fcnName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "lapack\\xgesvd.m" /* pathName */
};

static emlrtRTEInfo emlrtRTEI = {
    50,                            /* lineNo */
    17,                            /* colNo */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pName */
};

static emlrtBCInfo emlrtBCI = {
    -1,                            /* iFirst */
    -1,                            /* iLast */
    52,                            /* lineNo */
    65,                            /* colNo */
    "xi",                          /* aName */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m", /* pName */
    0               /* checkKind */
};

static emlrtBCInfo b_emlrtBCI = {
    -1,                            /* iFirst */
    -1,                            /* iLast */
    54,                            /* lineNo */
    76,                            /* colNo */
    "xi",                          /* aName */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m", /* pName */
    0               /* checkKind */
};

static emlrtBCInfo c_emlrtBCI = {
    -1,                            /* iFirst */
    -1,                            /* iLast */
    55,                            /* lineNo */
    76,                            /* colNo */
    "xi",                          /* aName */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m", /* pName */
    0               /* checkKind */
};

static emlrtBCInfo d_emlrtBCI = {
    -1,                            /* iFirst */
    -1,                            /* iLast */
    70,                            /* lineNo */
    14,                            /* colNo */
    "dacs",                        /* aName */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m", /* pName */
    0               /* checkKind */
};

static emlrtECInfo emlrtECI = {
    -1,                            /* nDims */
    70,                            /* lineNo */
    9,                             /* colNo */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pName */
};

static emlrtBCInfo e_emlrtBCI = {
    -1,                   /* iFirst */
    -1,                   /* iLast */
    31,                   /* lineNo */
    35,                   /* colNo */
    "points_arr",         /* aName */
    "est_optical_angles", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+av\\est_optical_"
    "angles.m", /* pName */
    0           /* checkKind */
};

static emlrtBCInfo f_emlrtBCI = {
    -1,                   /* iFirst */
    -1,                   /* iLast */
    32,                   /* lineNo */
    34,                   /* colNo */
    "points_arr",         /* aName */
    "est_optical_angles", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+av\\est_optical_"
    "angles.m", /* pName */
    0           /* checkKind */
};

static emlrtBCInfo g_emlrtBCI = {
    -1,                   /* iFirst */
    -1,                   /* iLast */
    32,                   /* lineNo */
    49,                   /* colNo */
    "V_vec",              /* aName */
    "est_optical_angles", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+av\\est_optical_"
    "angles.m", /* pName */
    0           /* checkKind */
};

static emlrtBCInfo h_emlrtBCI = {
    -1,                   /* iFirst */
    -1,                   /* iLast */
    31,                   /* lineNo */
    13,                   /* colNo */
    "V_vec",              /* aName */
    "est_optical_angles", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+av\\est_optical_"
    "angles.m", /* pName */
    0           /* checkKind */
};

static emlrtBCInfo i_emlrtBCI = {
    -1,                            /* iFirst */
    -1,                            /* iLast */
    49,                            /* lineNo */
    14,                            /* colNo */
    "H",                           /* aName */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m", /* pName */
    0               /* checkKind */
};

static emlrtBCInfo j_emlrtBCI = {
    -1,                            /* iFirst */
    -1,                            /* iLast */
    49,                            /* lineNo */
    34,                            /* colNo */
    "V",                           /* aName */
    "functional_solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m", /* pName */
    0               /* checkKind */
};

static emlrtBCInfo k_emlrtBCI = {
    -1,                   /* iFirst */
    -1,                   /* iLast */
    32,                   /* lineNo */
    13,                   /* colNo */
    "H_vec",              /* aName */
    "est_optical_angles", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+av\\est_optical_"
    "angles.m", /* pName */
    0           /* checkKind */
};

static emlrtRTEInfo f_emlrtRTEI = {
    16,      /* lineNo */
    13,      /* colNo */
    "isnan", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\elmat\\isnan.m" /* pName
                                                                        */
};

static emlrtRTEInfo g_emlrtRTEI = {
    16,      /* lineNo */
    13,      /* colNo */
    "isinf", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\lib\\matlab\\elmat\\isinf.m" /* pName
                                                                        */
};

static emlrtRTEInfo h_emlrtRTEI =
    {
        2,        /* lineNo */
        5,        /* colNo */
        "ags2ei", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pName */
};

static emlrtRTEInfo i_emlrtRTEI = {
    41,                 /* lineNo */
    5,                  /* colNo */
    "solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pName */
};

static emlrtRTEInfo j_emlrtRTEI = {
    218,      /* lineNo */
    20,       /* colNo */
    "mtimes", /* fName */
    "C:\\Program "
    "Files\\MATLAB\\R2024b\\toolbox\\eml\\eml\\+coder\\+internal\\+"
    "blas\\mtimes.m" /* pName */
};

static emlrtRTEInfo k_emlrtRTEI = {
    44,                 /* lineNo */
    5,                  /* colNo */
    "solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pName */
};

static emlrtRTEInfo l_emlrtRTEI =
    {
        5,        /* lineNo */
        5,        /* colNo */
        "ei2ags", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pName */
};

static emlrtRTEInfo m_emlrtRTEI = {
    45,                 /* lineNo */
    5,                  /* colNo */
    "solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pName */
};

static emlrtRTEInfo n_emlrtRTEI = {
    46,                 /* lineNo */
    5,                  /* colNo */
    "solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pName */
};

static emlrtRTEInfo o_emlrtRTEI = {
    1,                  /* lineNo */
    25,                 /* colNo */
    "solve_projection", /* fName */
    "C:\\Local "
    "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+functional\\solve_"
    "projection.m" /* pName */
};

static emlrtRTEInfo p_emlrtRTEI =
    {
        8,        /* lineNo */
        14,       /* colNo */
        "ags2ei", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ags2ei.m" /* pName */
};

static emlrtRTEInfo q_emlrtRTEI =
    {
        6,        /* lineNo */
        15,       /* colNo */
        "ei2ags", /* fName */
        "C:\\Local "
        "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_25\\+"
        "functional\\ei2ags.m" /* pName */
};

/* Function Definitions */
void functional_solve_projection(const emlrtStack *sp,
                                 const real_T params_vec[41],
                                 emxArray_real_T *xi, real_T max_iters,
                                 boolean_T output_in_radians,
                                 emxArray_real_T *dacs, struct0_T *flag)
{
  static const real_T c_y[12] = {-25.4,
                                 0.0,
                                 -3.1106028698342769E-15,
                                 0.0,
                                 -9.0945226376888474E-16,
                                 24.2901408014611,
                                 7.4262412999575131,
                                 0.0,
                                 2.9746843183347857E-15,
                                 7.4262412999575131,
                                 -24.2901408014611,
                                 0.0};
  static const real_T dv2[12] = {0.75,  -0.25, -0.25, -0.25, -0.25, 0.75,
                                 -0.25, -0.25, -0.25, -0.25, 0.75,  -0.25};
  static const real_T B[9] = {-1.0, -0.0, -1.2246467991473532E-16, 0.0,
                              1.0,  -0.0, 1.2246467991473532E-16,  0.0,
                              -1.0};
  static const real_T b[9] = {1.0,
                              0.0,
                              0.0,
                              0.0,
                              0.95630475596303544,
                              -0.29237170472273677,
                              0.0,
                              0.29237170472273677,
                              0.95630475596303544};
  static const real_T dv[4] = {6.123233995736766E-17, 0.0, -1.0, 0.0};
  static const real_T dv1[4] = {0.98901586336191682, 0.14780941112961063, 0.0,
                                0.0};
  static const char_T cv2[53] = {
      'I', 'n', 'p', 'u', 't', ' ', 'x', 'i', ' ', 'm', 'u', 's', 't', ' ',
      'b', 'e', ' ', 'a', ' ', 'n', 'u', 'm', 'e', 'r', 'i', 'c', ' ', 'm',
      'a', 't', 'r', 'i', 'x', ' ', 'w', 'i', 't', 'h', ' ', 'f', 'i', 'n',
      'i', 't', 'e', ' ', 'v', 'a', 'l', 'u', 'e', 's', '.'};
  static const char_T cv1[39] = {
      'I', 'n', 'p', 'u', 't', ' ', 'i', 't', 'e', 'r', 's', ' ', 'm',
      'u', 's', 't', ' ', 'b', 'e', ' ', 'a', ' ', 'p', 'o', 's', 'i',
      't', 'i', 'v', 'e', ' ', 'i', 'n', 't', 'e', 'g', 'e', 'r', '.'};
  static const char_T cv[31] = {'S', 'u', 'c', 'c', 'e', 's', 's', 'f',
                                'u', 'l', ' ', 'c', 'a', 'l', 'c', 'u',
                                'l', 'a', 't', 'i', 'o', 'n', ' ', 'o',
                                'f', ' ', 'D', 'A', 'C', 's', '.'};
  static const char_T cv3[30] = {'D', 'A', 'C', ' ', 'S', 'o', 'l', 'v',
                                 'e', 'r', ' ', 'c', 'o', 'n', 'v', 'e',
                                 'r', 'g', 'e', 'n', 'c', 'e', ' ', 'f',
                                 'a', 'i', 'l', 'u', 'r', 'e'};
  static const int8_T b_b[16] = {1, 0, 0, 0, 0, 1, 0, 0,
                                 0, 0, 1, 0, 0, 0, 0, 1};
  static const int8_T iv2[9] = {1, 0, 0, 0, 1, 0, 0, 0, 1};
  static const int8_T iv[6] = {25, 5, 6, 7, 8, 9};
  static const int8_T iv1[6] = {26, 10, 11, 12, 13, 14};
  ptrdiff_t k_t;
  ptrdiff_t lda_t;
  ptrdiff_t ldb_t;
  ptrdiff_t ldc_t;
  ptrdiff_t m_t;
  ptrdiff_t n_t;
  emlrtStack b_st;
  emlrtStack c_st;
  emlrtStack d_st;
  emlrtStack e_st;
  emlrtStack f_st;
  emlrtStack g_st;
  emlrtStack st;
  emxArray_boolean_T *r;
  emxArray_real_T *H;
  emxArray_real_T *V;
  emxArray_real_T *b_y;
  emxArray_real_T *x_ags;
  emxArray_real_T *y;
  real_T Y_ei[12];
  real_T unusedExpr[9];
  real_T D[6];
  real_T proj_params_xGalvo[6];
  real_T proj_params_yGalvo[6];
  real_T proj_params_inputRay[5];
  real_T proj_params_xMirror[5];
  real_T proj_params_yMirror[5];
  real_T accumulatedData[3];
  real_T f0[3];
  real_T h[3];
  real_T proj_params_x_cubic[3];
  real_T proj_params_y_cubic[3];
  real_T dx[2];
  real_T x[2];
  real_T alpha1;
  real_T beta1;
  real_T *b_y_data;
  real_T *dacs_data;
  real_T *x_ags_data;
  real_T *xi_data;
  real_T *y_data;
  int32_T iv3[2];
  int32_T iv4[2];
  int32_T i;
  int32_T i1;
  int32_T scalarLB;
  int32_T xi_idx_0_tmp;
  char_T TRANSA1;
  char_T TRANSB1;
  boolean_T guard1;
  boolean_T guard2;
  boolean_T p;
  boolean_T *r1;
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
  f_st.prev = &e_st;
  f_st.tls = e_st.tls;
  g_st.prev = &f_st;
  g_st.tls = f_st.tls;
  xi_data = xi->data;
  emlrtHeapReferenceStackEnterFcnR2012b((emlrtConstCTX)sp);
  /*  SOLVE_PROJECTION - Given a projector model, this function will find the
   * dac values  */
  /*  that will produce a ray that passes through the given point in space, xi.
   */
  /*  This is the inverse of the projector model. */
  /*  */
  /*  Inputs: */
  /*    params_vec - A vector of projector parameters. */
  /*    xi - An Nx3 matrix of points in space. */
  /*    max_iters - The maximum number of iterations for the solver. */
  /*    output_in_radians - (Optional) If true, the output will be in radians.
   */
  /*                        Defaults to false (DAC values). */
  /*  */
  /*  Outputs: */
  /*    dacs - An Nx2 matrix of DAC values or radians. */
  /*    flag - A struct with a value and description of the outcome. */
  /*  Create a struct with all projector parameters */
  for (i = 0; i < 5; i++) {
    proj_params_inputRay[i] = params_vec[i];
  }
  for (i = 0; i < 6; i++) {
    proj_params_xGalvo[i] = params_vec[iv[i]];
    proj_params_yGalvo[i] = params_vec[iv1[i]];
  }
  for (i = 0; i < 5; i++) {
    proj_params_xMirror[i] = params_vec[i + 15];
    proj_params_yMirror[i] = params_vec[i + 20];
  }
  proj_params_x_cubic[0] = params_vec[35];
  proj_params_y_cubic[0] = params_vec[38];
  proj_params_x_cubic[1] = params_vec[36];
  proj_params_y_cubic[1] = params_vec[39];
  proj_params_x_cubic[2] = params_vec[37];
  proj_params_y_cubic[2] = params_vec[40];
  flag->value = 0.0;
  flag->desc.Value.size[0] = 1;
  flag->desc.Value.size[1] = 31;
  for (i = 0; i < 31; i++) {
    flag->desc.Value.data[i] = cv[i];
  }
  p = (xi->size[0] == 0);
  emxInit_real_T(sp, &x_ags, 2, &m_emlrtRTEI);
  x_ags_data = x_ags->data;
  emxInit_real_T(sp, &H, 1, &o_emlrtRTEI);
  emxInit_real_T(sp, &V, 1, &o_emlrtRTEI);
  emxInit_real_T(sp, &y, 2, &p_emlrtRTEI);
  y_data = y->data;
  emxInit_real_T(sp, &b_y, 2, &q_emlrtRTEI);
  b_y_data = b_y->data;
  emxInit_boolean_T(sp, &r, &f_emlrtRTEI);
  guard1 = false;
  guard2 = false;
  if (p) {
    guard1 = true;
  } else {
    xi_idx_0_tmp = xi->size[0] * 3;
    i = r->size[0];
    r->size[0] = xi_idx_0_tmp;
    emxEnsureCapacity_boolean_T(sp, r, i, &f_emlrtRTEI);
    r1 = r->data;
    for (i = 0; i < xi_idx_0_tmp; i++) {
      r1[i] = muDoubleScalarIsNaN(xi_data[i]);
    }
    st.site = &emlrtRSI;
    if (any(&st, r)) {
      guard1 = true;
    } else {
      i = r->size[0];
      r->size[0] = xi_idx_0_tmp;
      emxEnsureCapacity_boolean_T(sp, r, i, &g_emlrtRTEI);
      r1 = r->data;
      for (i = 0; i < xi_idx_0_tmp; i++) {
        r1[i] = muDoubleScalarIsInf(xi_data[i]);
      }
      st.site = &emlrtRSI;
      if (any(&st, r)) {
        guard1 = true;
      } else if (max_iters <= 0.0) {
        guard2 = true;
      } else {
        if (muDoubleScalarIsNaN(max_iters) || muDoubleScalarIsInf(max_iters)) {
          alpha1 = rtNaN;
        } else {
          alpha1 = muDoubleScalarRem(max_iters, 1.0);
        }
        if (alpha1 != 0.0) {
          guard2 = true;
        } else {
          __m128d r2;
          __m128d r3;
          real_T b_Y_ei[12];
          real_T U[9];
          real_T b_V[9];
          real_T y_tmp[9];
          real_T d;
          real_T xi_tmp;
          int32_T b_x_ags;
          int32_T vectorUB;
          st.site = &b_emlrtRSI;
          i = xi->size[0] * xi->size[1];
          xi->size[1] = 3;
          emxEnsureCapacity_real_T(&st, xi, i, &h_emlrtRTEI);
          xi_data = xi->data;
          scalarLB = (xi_idx_0_tmp / 2) << 1;
          vectorUB = scalarLB - 2;
          for (i = 0; i <= vectorUB; i += 2) {
            r2 = _mm_loadu_pd(&xi_data[i]);
            _mm_storeu_pd(&xi_data[i], _mm_mul_pd(r2, _mm_set1_pd(25.4)));
          }
          for (i = scalarLB; i < xi_idx_0_tmp; i++) {
            xi_data[i] *= 25.4;
          }
          /*  Convert to mm */
          b_st.site = &l_emlrtRSI;
          Rq(dv, unusedExpr);
          b_st.site = &m_emlrtRSI;
          Rq(dv1, unusedExpr);
          b_st.site = &n_emlrtRSI;
          c_st.site = &t_emlrtRSI;
          if (xi->size[0] == 0) {
            x_ags->size[0] = 0;
            x_ags->size[1] = 3;
          } else {
            d_st.site = &u_emlrtRSI;
            e_st.site = &v_emlrtRSI;
            TRANSB1 = 'N';
            TRANSA1 = 'N';
            alpha1 = 1.0;
            beta1 = 0.0;
            m_t = (ptrdiff_t)xi->size[0];
            n_t = (ptrdiff_t)3;
            k_t = (ptrdiff_t)3;
            lda_t = (ptrdiff_t)xi->size[0];
            ldb_t = (ptrdiff_t)3;
            ldc_t = (ptrdiff_t)xi->size[0];
            i = x_ags->size[0] * x_ags->size[1];
            x_ags->size[0] = xi->size[0];
            x_ags->size[1] = 3;
            emxEnsureCapacity_real_T(&e_st, x_ags, i, &j_emlrtRTEI);
            x_ags_data = x_ags->data;
            dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, &xi_data[0],
                  &lda_t, (real_T *)&B[0], &ldb_t, &beta1, &x_ags_data[0],
                  &ldc_t);
          }
          b_st.site = &n_emlrtRSI;
          c_st.site = &t_emlrtRSI;
          if (x_ags->size[0] == 0) {
            y->size[0] = 0;
            y->size[1] = 3;
          } else {
            d_st.site = &u_emlrtRSI;
            e_st.site = &v_emlrtRSI;
            TRANSB1 = 'N';
            TRANSA1 = 'N';
            alpha1 = 1.0;
            beta1 = 0.0;
            m_t = (ptrdiff_t)x_ags->size[0];
            n_t = (ptrdiff_t)3;
            k_t = (ptrdiff_t)3;
            lda_t = (ptrdiff_t)x_ags->size[0];
            ldb_t = (ptrdiff_t)3;
            ldc_t = (ptrdiff_t)x_ags->size[0];
            i = y->size[0] * y->size[1];
            y->size[0] = x_ags->size[0];
            y->size[1] = 3;
            emxEnsureCapacity_real_T(&e_st, y, i, &j_emlrtRTEI);
            y_data = y->data;
            dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, &x_ags_data[0],
                  &lda_t, (real_T *)&b[0], &ldb_t, &beta1, &y_data[0], &ldc_t);
          }
          xi_idx_0_tmp = y->size[0];
          i = xi->size[0] * xi->size[1];
          xi->size[0] = y->size[0];
          xi->size[1] = 3;
          emxEnsureCapacity_real_T(&st, xi, i, &i_emlrtRTEI);
          xi_data = xi->data;
          scalarLB = (xi_idx_0_tmp / 2) << 1;
          vectorUB = scalarLB - 2;
          for (i = 0; i < 3; i++) {
            for (i1 = 0; i1 <= vectorUB; i1 += 2) {
              r2 = _mm_loadu_pd(&y_data[i1 + y->size[0] * i]);
              _mm_storeu_pd(&xi_data[i1 + xi->size[0] * i],
                            _mm_add_pd(r2, _mm_set1_pd(params_vec[i + 22])));
            }
            for (i1 = scalarLB; i1 < xi_idx_0_tmp; i1++) {
              xi_data[i1 + xi->size[0] * i] =
                  y_data[i1 + y->size[0] * i] + params_vec[i + 22];
            }
          }
          b_x_ags = xi->size[0];
          i = dacs->size[0] * dacs->size[1];
          dacs->size[0] = xi->size[0];
          dacs->size[1] = 2;
          emxEnsureCapacity_real_T(sp, dacs, i, &k_emlrtRTEI);
          dacs_data = dacs->data;
          xi_idx_0_tmp = xi->size[0] << 1;
          for (i = 0; i < xi_idx_0_tmp; i++) {
            dacs_data[i] = 0.0;
          }
          st.site = &c_emlrtRSI;
          b_st.site = &w_emlrtRSI;
          /*  Convert to mm */
          c_st.site = &l_emlrtRSI;
          Rq(dv, unusedExpr);
          c_st.site = &m_emlrtRSI;
          Rq(dv1, unusedExpr);
          r2 = _mm_set1_pd(25.4);
          for (i = 0; i < 3; i++) {
            i1 = i << 2;
            r3 = _mm_set1_pd(params_vec[i + 22]);
            _mm_storeu_pd(
                &Y_ei[i1],
                _mm_div_pd(_mm_add_pd(r3, _mm_loadu_pd(&c_y[i1])), r2));
            _mm_storeu_pd(
                &Y_ei[i1 + 2],
                _mm_div_pd(_mm_add_pd(r3, _mm_loadu_pd(&c_y[i1 + 2])), r2));
          }
          b_st.site = &x_emlrtRSI;
          /*  Assumed nx3 lists */
          /*  w = ones(n,1);  % Weights for points, ones makes it unweighted */
          accumulatedData[0] = sumColumnB(Y_ei, 1) / 4.0;
          accumulatedData[1] = sumColumnB(Y_ei, 2) / 4.0;
          accumulatedData[2] = sumColumnB(Y_ei, 3) / 4.0;
          /*  Compute the centered vectors */
          alpha1 = accumulatedData[0];
          beta1 = accumulatedData[1];
          xi_tmp = accumulatedData[2];
          for (i = 0; i < 4; i++) {
            b_Y_ei[3 * i] = Y_ei[i] - alpha1;
            b_Y_ei[3 * i + 1] = Y_ei[i + 4] - beta1;
            b_Y_ei[3 * i + 2] = Y_ei[i + 8] - xi_tmp;
          }
          for (i = 0; i < 3; i++) {
            alpha1 = b_Y_ei[i];
            beta1 = b_Y_ei[i + 3];
            xi_tmp = b_Y_ei[i + 6];
            d = b_Y_ei[i + 9];
            for (i1 = 0; i1 < 4; i1++) {
              xi_idx_0_tmp = i1 << 2;
              Y_ei[i + 3 * i1] = ((alpha1 * (real_T)b_b[xi_idx_0_tmp] +
                                   beta1 * (real_T)b_b[xi_idx_0_tmp + 1]) +
                                  xi_tmp * (real_T)b_b[xi_idx_0_tmp + 2]) +
                                 d * (real_T)b_b[xi_idx_0_tmp + 3];
            }
            alpha1 = Y_ei[i];
            beta1 = Y_ei[i + 3];
            xi_tmp = Y_ei[i + 6];
            d = Y_ei[i + 9];
            for (i1 = 0; i1 < 3; i1++) {
              xi_idx_0_tmp = i1 << 2;
              unusedExpr[i + 3 * i1] = ((alpha1 * dv2[xi_idx_0_tmp] +
                                         beta1 * dv2[xi_idx_0_tmp + 1]) +
                                        xi_tmp * dv2[xi_idx_0_tmp + 2]) +
                                       d * dv2[xi_idx_0_tmp + 3];
            }
          }
          c_st.site = &ab_emlrtRSI;
          d_st.site = &cb_emlrtRSI;
          e_st.site = &eb_emlrtRSI;
          f_st.site = &fb_emlrtRSI;
          p = true;
          for (xi_idx_0_tmp = 0; xi_idx_0_tmp < 9; xi_idx_0_tmp++) {
            if (p) {
              alpha1 = unusedExpr[xi_idx_0_tmp];
              if (muDoubleScalarIsInf(alpha1) || muDoubleScalarIsNaN(alpha1)) {
                p = false;
              }
            } else {
              p = false;
            }
          }
          if (p) {
            d_st.site = &db_emlrtRSI;
            e_st.site = &hb_emlrtRSI;
            f_st.site = &ib_emlrtRSI;
            g_st.site = &jb_emlrtRSI;
            xzsvdc(&g_st, unusedExpr, U, f0, b_V);
          } else {
            for (i = 0; i < 9; i++) {
              U[i] = rtNaN;
              b_V[i] = rtNaN;
            }
          }
          /*  Store answers in the array */
          /*  Determinant correction */
          for (i = 0; i < 9; i++) {
            unusedExpr[i] = iv2[i];
          }
          for (i = 0; i < 3; i++) {
            y_tmp[3 * i] = U[i];
            y_tmp[3 * i + 1] = U[i + 3];
            y_tmp[3 * i + 2] = U[i + 6];
          }
          for (i = 0; i < 3; i++) {
            alpha1 = b_V[i];
            beta1 = b_V[i + 3];
            xi_tmp = b_V[i + 6];
            for (i1 = 0; i1 < 3; i1++) {
              U[i + 3 * i1] =
                  (alpha1 * y_tmp[3 * i1] + beta1 * y_tmp[3 * i1 + 1]) +
                  xi_tmp * y_tmp[3 * i1 + 2];
            }
          }
          c_st.site = &bb_emlrtRSI;
          unusedExpr[8] = det(&c_st, U);
          for (i = 0; i < 3; i++) {
            alpha1 = b_V[i];
            beta1 = b_V[i + 3];
            xi_tmp = b_V[i + 6];
            for (i1 = 0; i1 < 3; i1++) {
              U[i + 3 * i1] = (alpha1 * unusedExpr[3 * i1] +
                               beta1 * unusedExpr[3 * i1 + 1]) +
                              xi_tmp * unusedExpr[3 * i1 + 2];
            }
          }
          for (i = 0; i < 3; i++) {
            alpha1 = 0.0;
            beta1 = U[i];
            xi_tmp = U[i + 3];
            d = U[i + 6];
            for (i1 = 0; i1 < 3; i1++) {
              real_T d1;
              d1 = (beta1 * y_tmp[3 * i1] + xi_tmp * y_tmp[3 * i1 + 1]) +
                   d * y_tmp[3 * i1 + 2];
              unusedExpr[i + 3 * i1] = d1;
              alpha1 += d1 * accumulatedData[i1];
            }
            f0[i] = 0.25 - alpha1;
          }
          i = x_ags->size[0] * x_ags->size[1];
          x_ags->size[0] = xi->size[0];
          x_ags->size[1] = 3;
          emxEnsureCapacity_real_T(&st, x_ags, i, &l_emlrtRTEI);
          x_ags_data = x_ags->data;
          xi_idx_0_tmp = xi->size[0] * 3;
          scalarLB = (xi_idx_0_tmp / 2) << 1;
          vectorUB = scalarLB - 2;
          for (i = 0; i <= vectorUB; i += 2) {
            r2 = _mm_loadu_pd(&xi_data[i]);
            _mm_storeu_pd(&x_ags_data[i], _mm_div_pd(r2, _mm_set1_pd(25.4)));
          }
          for (i = scalarLB; i < xi_idx_0_tmp; i++) {
            x_ags_data[i] = xi_data[i] / 25.4;
          }
          b_st.site = &y_emlrtRSI;
          c_st.site = &t_emlrtRSI;
          if (x_ags->size[0] == 0) {
            b_y->size[0] = 3;
            b_y->size[1] = 0;
          } else {
            d_st.site = &u_emlrtRSI;
            e_st.site = &v_emlrtRSI;
            TRANSB1 = 'T';
            TRANSA1 = 'N';
            alpha1 = 1.0;
            beta1 = 0.0;
            m_t = (ptrdiff_t)3;
            n_t = (ptrdiff_t)x_ags->size[0];
            k_t = (ptrdiff_t)3;
            lda_t = (ptrdiff_t)3;
            ldb_t = (ptrdiff_t)x_ags->size[0];
            ldc_t = (ptrdiff_t)3;
            i = b_y->size[0] * b_y->size[1];
            b_y->size[0] = 3;
            b_y->size[1] = x_ags->size[0];
            emxEnsureCapacity_real_T(&e_st, b_y, i, &j_emlrtRTEI);
            b_y_data = b_y->data;
            dgemm(&TRANSA1, &TRANSB1, &m_t, &n_t, &k_t, &alpha1, &unusedExpr[0],
                  &lda_t, &x_ags_data[0], &ldb_t, &beta1, &b_y_data[0], &ldc_t);
          }
          xi_idx_0_tmp = b_y->size[1];
          i = x_ags->size[0] * x_ags->size[1];
          x_ags->size[0] = b_y->size[1];
          x_ags->size[1] = 3;
          emxEnsureCapacity_real_T(&st, x_ags, i, &m_emlrtRTEI);
          x_ags_data = x_ags->data;
          for (i = 0; i < 3; i++) {
            for (i1 = 0; i1 < xi_idx_0_tmp; i1++) {
              x_ags_data[i1 + x_ags->size[0] * i] =
                  b_y_data[i + 3 * i1] + f0[i];
            }
          }
          st.site = &d_emlrtRSI;
          /*  Estimation of H and V beam steering angles */
          /*  Inputs: */
          /*            points_arr - (n x 3) array of X, Y, Z points in the */
          /*                         projector's coordinate frame. */
          /*            galvo_separation - so far, in inches */
          /*  Outputs: */
          /*            H_vec - (n x 1) column vector of H angles in optical
           * radians */
          /*            V_vec - (n x 1) column vector of V angles in optical
           * radians */
          /*  Author:   A. Savikovsky,  Oct-29-2024 */
          /*  Revised: */
          /* ************************************************************************
           */
          /*  preallocation: */
          i = V->size[0];
          V->size[0] = b_y->size[1];
          emxEnsureCapacity_real_T(&st, V, i, &n_emlrtRTEI);
          y_data = V->data;
          i = H->size[0];
          H->size[0] = b_y->size[1];
          emxEnsureCapacity_real_T(&st, H, i, &n_emlrtRTEI);
          b_y_data = H->data;
          for (scalarLB = 0; scalarLB < xi_idx_0_tmp; scalarLB++) {
            if (scalarLB + 1 > xi_idx_0_tmp) {
              emlrtDynamicBoundsCheckR2012b(scalarLB + 1, 1, xi_idx_0_tmp,
                                            &e_emlrtBCI, &st);
            }
            if (scalarLB + 1 > V->size[0]) {
              emlrtDynamicBoundsCheckR2012b(scalarLB + 1, 1, V->size[0],
                                            &h_emlrtBCI, &st);
            }
            y_data[scalarLB] =
                muDoubleScalarAtan(-x_ags_data[scalarLB + x_ags->size[0]] /
                                   x_ags_data[scalarLB + x_ags->size[0] * 2]);
            if (scalarLB + 1 > V->size[0]) {
              emlrtDynamicBoundsCheckR2012b(scalarLB + 1, 1, V->size[0],
                                            &g_emlrtBCI, &st);
            }
            alpha1 = muDoubleScalarCos(y_data[scalarLB]);
            if (scalarLB + 1 > xi_idx_0_tmp) {
              emlrtDynamicBoundsCheckR2012b(scalarLB + 1, 1, xi_idx_0_tmp,
                                            &f_emlrtBCI, &st);
            }
            if (scalarLB + 1 > H->size[0]) {
              emlrtDynamicBoundsCheckR2012b(scalarLB + 1, 1, H->size[0],
                                            &k_emlrtBCI, &st);
            }
            b_y_data[scalarLB] = muDoubleScalarAtan(
                x_ags_data[scalarLB] * alpha1 /
                (0.38 * alpha1 - x_ags_data[scalarLB + x_ags->size[0] * 2]));
            if (*emlrtBreakCheckR2012bFlagVar != 0) {
              emlrtBreakCheckR2012b(&st);
            }
          }
          scalarLB = 1;
          int32_T exitg1;
          do {
            exitg1 = 0;
            if (scalarLB - 1 <= xi->size[0] - 1) {
              boolean_T exitg2;
              dx[0] = 0.0;
              dx[1] = 0.0;
              if ((scalarLB < 1) || (scalarLB > H->size[0])) {
                emlrtDynamicBoundsCheckR2012b(scalarLB, 1, H->size[0],
                                              &i_emlrtBCI, (emlrtConstCTX)sp);
              }
              x[0] = b_y_data[scalarLB - 1] / 2.0 * 125000.0;
              if (scalarLB > V->size[0]) {
                emlrtDynamicBoundsCheckR2012b(scalarLB, 1, V->size[0],
                                              &j_emlrtBCI, (emlrtConstCTX)sp);
              }
              x[1] = y_data[scalarLB - 1] / 2.0 * 125000.0;
              emlrtForLoopVectorCheckR2021a(1.0, 1.0, max_iters, mxDOUBLE_CLASS,
                                            (int32_T)max_iters, &emlrtRTEI,
                                            (emlrtConstCTX)sp);
              xi_idx_0_tmp = 0;
              exitg2 = false;
              while ((!exitg2) && (xi_idx_0_tmp <= (int32_T)max_iters - 1)) {
                real_T b_xi[3];
                if (scalarLB > b_x_ags) {
                  emlrtDynamicBoundsCheckR2012b(scalarLB, 1, b_x_ags, &emlrtBCI,
                                                (emlrtConstCTX)sp);
                }
                alpha1 = xi_data[scalarLB - 1];
                b_xi[0] = alpha1;
                beta1 = xi_data[(scalarLB + xi->size[0]) - 1];
                b_xi[1] = beta1;
                xi_tmp = xi_data[(scalarLB + xi->size[0] * 2) - 1];
                b_xi[2] = xi_tmp;
                st.site = &e_emlrtRSI;
                ray_explicit_hom(proj_params_inputRay, proj_params_xGalvo,
                                 proj_params_yGalvo, proj_params_xMirror,
                                 proj_params_yMirror, proj_params_x_cubic,
                                 proj_params_y_cubic, x, b_xi, f0);
                if (scalarLB > b_x_ags) {
                  emlrtDynamicBoundsCheckR2012b(scalarLB, 1, b_x_ags,
                                                &b_emlrtBCI, (emlrtConstCTX)sp);
                }
                dx[0] = x[0] + 1.0;
                dx[1] = x[1];
                b_xi[0] = alpha1;
                b_xi[1] = beta1;
                b_xi[2] = xi_tmp;
                st.site = &f_emlrtRSI;
                ray_explicit_hom(proj_params_inputRay, proj_params_xGalvo,
                                 proj_params_yGalvo, proj_params_xMirror,
                                 proj_params_yMirror, proj_params_x_cubic,
                                 proj_params_y_cubic, dx, b_xi,
                                 accumulatedData);
                if (scalarLB > b_x_ags) {
                  emlrtDynamicBoundsCheckR2012b(scalarLB, 1, b_x_ags,
                                                &c_emlrtBCI, (emlrtConstCTX)sp);
                }
                dx[0] = x[0];
                dx[1] = x[1] + 1.0;
                b_xi[0] = alpha1;
                b_xi[1] = beta1;
                b_xi[2] = xi_tmp;
                st.site = &g_emlrtRSI;
                ray_explicit_hom(proj_params_inputRay, proj_params_xGalvo,
                                 proj_params_yGalvo, proj_params_xMirror,
                                 proj_params_yMirror, proj_params_x_cubic,
                                 proj_params_y_cubic, dx, b_xi, h);
                r2 = _mm_loadu_pd(&accumulatedData[0]);
                r3 = _mm_loadu_pd(&f0[0]);
                _mm_storeu_pd(&D[0], _mm_sub_pd(r2, r3));
                r2 = _mm_loadu_pd(&h[0]);
                _mm_storeu_pd(&D[3], _mm_sub_pd(r2, r3));
                _mm_storeu_pd(&f0[0], _mm_mul_pd(r3, _mm_set1_pd(-1.0)));
                D[2] = accumulatedData[2] - f0[2];
                D[5] = h[2] - f0[2];
                f0[2] = -f0[2];
                st.site = &h_emlrtRSI;
                mldivide(&st, D, f0, dx);
                r2 = _mm_loadu_pd(&x[0]);
                r3 = _mm_loadu_pd(&dx[0]);
                _mm_storeu_pd(&x[0], _mm_add_pd(r2, r3));
                if (b_norm(dx) < 1.0) {
                  exitg2 = true;
                } else {
                  xi_idx_0_tmp++;
                }
                if (*emlrtBreakCheckR2012bFlagVar != 0) {
                  emlrtBreakCheckR2012b((emlrtConstCTX)sp);
                }
              }
              if (b_norm(dx) > 1.0) {
                flag->value = 1.0;
                flag->desc.Value.size[0] = 1;
                flag->desc.Value.size[1] = 30;
                for (i = 0; i < 30; i++) {
                  flag->desc.Value.data[i] = cv3[i];
                }
                dacs->size[0] = 0;
                dacs->size[1] = 0;
                exitg1 = 1;
              } else {
                if (scalarLB > dacs->size[0]) {
                  emlrtDynamicBoundsCheckR2012b(scalarLB, 1, dacs->size[0],
                                                &d_emlrtBCI, (emlrtConstCTX)sp);
                }
                iv3[0] = 1;
                iv4[0] = 1;
                iv3[1] = 2;
                iv4[1] = 2;
                emlrtSubAssignSizeCheckR2012b(&iv3[0], 2, &iv4[0], 2, &emlrtECI,
                                              (emlrtCTX)sp);
                dacs_data[scalarLB - 1] = x[0];
                dacs_data[(scalarLB + dacs->size[0]) - 1] = x[1];
                scalarLB++;
              }
            } else {
              if (output_in_radians) {
                xi_idx_0_tmp = dacs->size[0] * 2;
                scalarLB = (xi_idx_0_tmp / 2) << 1;
                vectorUB = scalarLB - 2;
                for (i = 0; i <= vectorUB; i += 2) {
                  r2 = _mm_loadu_pd(&dacs_data[i]);
                  _mm_storeu_pd(&dacs_data[i],
                                _mm_div_pd(r2, _mm_set1_pd(125000.0)));
                }
                for (i = scalarLB; i < xi_idx_0_tmp; i++) {
                  dacs_data[i] /= 125000.0;
                }
              }
              exitg1 = 1;
            }
            if (*emlrtBreakCheckR2012bFlagVar != 0) {
              emlrtBreakCheckR2012b((emlrtConstCTX)sp);
            }
          } while (exitg1 == 0);
        }
      }
    }
  }
  if (guard2) {
    flag->value = 1.0;
    flag->desc.Value.size[0] = 1;
    flag->desc.Value.size[1] = 39;
    for (i = 0; i < 39; i++) {
      flag->desc.Value.data[i] = cv1[i];
    }
    dacs->size[0] = 0;
    dacs->size[1] = 0;
  }
  if (guard1) {
    flag->value = 1.0;
    flag->desc.Value.size[0] = 1;
    flag->desc.Value.size[1] = 53;
    for (i = 0; i < 53; i++) {
      flag->desc.Value.data[i] = cv2[i];
    }
    dacs->size[0] = 0;
    dacs->size[1] = 0;
  }
  emxFree_boolean_T(sp, &r);
  emxFree_real_T(sp, &b_y);
  emxFree_real_T(sp, &y);
  emxFree_real_T(sp, &V);
  emxFree_real_T(sp, &H);
  emxFree_real_T(sp, &x_ags);
  emlrtHeapReferenceStackLeaveFcnR2012b((emlrtConstCTX)sp);
}

/* End of code generation (functional_solve_projection.c) */
