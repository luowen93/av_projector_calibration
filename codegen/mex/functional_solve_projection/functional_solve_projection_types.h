/*
 * functional_solve_projection_types.h
 *
 * Code generation for function 'functional.solve_projection'
 *
 */

#pragma once

/* Include files */
#include "rtwtypes.h"
#include "emlrt.h"

/* Type Definitions */
#ifndef struct_emxArray_real_T
#define struct_emxArray_real_T
struct emxArray_real_T {
  real_T *data;
  int32_T *size;
  int32_T allocatedSize;
  int32_T numDimensions;
  boolean_T canFreeData;
};
#endif /* struct_emxArray_real_T */
#ifndef typedef_emxArray_real_T
#define typedef_emxArray_real_T
typedef struct emxArray_real_T emxArray_real_T;
#endif /* typedef_emxArray_real_T */

#ifndef struct_emxArray_char_T_1x53
#define struct_emxArray_char_T_1x53
struct emxArray_char_T_1x53 {
  char_T data[53];
  int32_T size[2];
};
#endif /* struct_emxArray_char_T_1x53 */
#ifndef typedef_emxArray_char_T_1x53
#define typedef_emxArray_char_T_1x53
typedef struct emxArray_char_T_1x53 emxArray_char_T_1x53;
#endif /* typedef_emxArray_char_T_1x53 */

#ifndef typedef_rtString
#define typedef_rtString
typedef struct {
  emxArray_char_T_1x53 Value;
} rtString;
#endif /* typedef_rtString */

#ifndef typedef_struct0_T
#define typedef_struct0_T
typedef struct {
  real_T value;
  rtString desc;
} struct0_T;
#endif /* typedef_struct0_T */

#ifndef struct_emxArray_boolean_T
#define struct_emxArray_boolean_T
struct emxArray_boolean_T {
  boolean_T *data;
  int32_T *size;
  int32_T allocatedSize;
  int32_T numDimensions;
  boolean_T canFreeData;
};
#endif /* struct_emxArray_boolean_T */
#ifndef typedef_emxArray_boolean_T
#define typedef_emxArray_boolean_T
typedef struct emxArray_boolean_T emxArray_boolean_T;
#endif /* typedef_emxArray_boolean_T */

/* End of code generation (functional_solve_projection_types.h) */
