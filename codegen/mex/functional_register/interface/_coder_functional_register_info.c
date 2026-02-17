/*
 * _coder_functional_register_info.c
 *
 * Code generation for function 'functional.register'
 *
 */

/* Include files */
#include "_coder_functional_register_info.h"
#include "emlrt.h"
#include "tmwtypes.h"

/* Function Declarations */
static const mxArray *c_emlrtMexFcnResolvedFunctionsI(void);

/* Function Definitions */
static const mxArray *c_emlrtMexFcnResolvedFunctionsI(void)
{
  const mxArray *nameCaptureInfo;
  const char_T *data[13] = {
      "789ced9c4b6fe25614c79dd1f4dd69a9d456eaaadd578308191ad2452502810071ca3380"
      "860a8cb98083df8f04b21aa98b76d76fd07597dd54ea329fa0bbae5a"
      "a95fa21fa0e047c056ee4062c781db731698cbc1fe9f7baefce3721fa676f2f40e45511f"
      "5096fd2859c7677639621f9f506ef3fa77ece3c79eb2636f504f5de7",
      "39fe9fec232b893a9ae8564164047473665f12389111f5da5446948a3489bf407dd333e0"
      "7854e304545d2e9cce4b4276c9755398bbe6efd323c48eab8640a923"
      "6d1121bf5cb8c9c7ef98fa3e5d331f554c3e221effcba3efd25fb74f2496e1bfa0197dd4"
      "a653b593d4e1f333fab9f961bba44ae788d53949ac7282c133f3779d",
      "0c623bf144fbcb81219aaed9f75434e4341da951c1558f89cf7ae0da35e2f12f2289cea2"
      "663b2a33d596e3e8fa8ce34d6c1c9647d35583d5836bbf1a56cfed0f"
      "acfd6eb26635e0aabc7db8663dbcc7c5f7df368ff5e8df3b61ea51e2fbdf87aa67db63e9"
      "f9bdff3ec5e8453cfe8696d9e55fc4fa93dde3d8b952e42f5bc27e36",
      "bd88a3b44267551c14a61cd6f549b99f659ff5f0fe8e7aebe1f80d9de3b5a82172fa0562"
      "a9f038dc978c1e8f167abffad4a3b17a6ebfbf7633b3d5b6b3653658"
      "58bcf8e7dfbfc2e5efcf7f3e0955cf36d2f99b1cb1e71576342c954baa86b274e36cc4a5"
      "8f80bfa4f1f7dd15f570fc8ac1e851a53344a255de56fe16b07a6ebf",
      "bf769b67ab6d66cbfefb02fc0d4acf36d2f9bb3f28d28d8a7c518949b9dd66bab03feed5"
      "9a19e0efa6f1b7ebb31e6f61eb61794cee569447e3ed2f3ef572583d"
      "b73f00de569459d3006703d2b38d74ce9698e1642c568ff7cab98a7e26266ba372963e04"
      "ce6e1a675ff9acc7672beae1f8ad71064ed4d1ec6f0fab77784e4432",
      "cf88ce38fe6371f8daa75e0babe7f60731ee704bf69c6e30f039283ddb48e7f3b0d76293"
      "747c7a328e5db2c5e2e0e0fcc5be720c7cde343e87352f67f1594503"
      "7ece978bd98ba42ec7d1f519c75db9bc1ded6771d99db570e7e580c70fabe7f7fefb04a3"
      "17f1f84b7563dcc8d575543aad89bd69561965f2530a78ec5c6f53d6",
      "49f81d17c6e52de2395a3c9e11458bcbdc04f1db3a2e5cf29429cff71c7f101c5e642b2a"
      "007f03d2b36d5bf9bb6e7ff8741c9b7285c925db3bce8efa696e989c"
      "26d3048d576cfb7dec97bbefad88dff12fe6e3e266795bb95bc4eab9fd41cdc7c53dbf93"
      "5d4c7cc0dd35f56c239dbb747faf99110f7576a0944acdc40be16078",
      "58c8017737e53ef6cbdd679eb2377ec70febd0601dda6d7ac05dcb601ddaddaebfedfddd"
      "aecff861fd8365b0fee1f57ac057cb60fdc3ddae4fca78ee23ec7b93"
      "45b963ee525c8ea3eb330e32e7d796daef266be1ceaf7dc385bcefed8fdf7e0855cf36d2"
      "797c523dda8fa792e583c37c5393afb44aaa7e9220689c81141ebff2",
      "598fcf57d4c3f12ff3d88ab8c3f292863ab2c489baf668fb91af7dea75b07a6e7f705cbe"
      "257b21f69781cf0fab175a7f594ff61b95da195da98f778d5c2f218d"
      "134d82c623ae31e76feb7d0dcf8bb89fdea6ac2bec62e284e745aca9671be95c26fd7911"
      "d798f3ffaf5cfe68457d1cff129799a116479cfdf9b672b98cd573fb",
      "036b472b6ba1efdf002e3fac5e585cae0e477b9cdcd065be8912ade3225396500cc697b7"
      "e67e86793ccb601e2f183d98c7b30ce6f1ee76fd6bccf9d0ffbdbd3e"
      "b7f47f11179fc1dffe1cfabf6bb6a39535e8ff06ad671be95c362a57e942ae99be281ff4"
      "e5ac91d5f97ce30a9ee3b371f7338c47dc4f6fd3ffbf008fd7d4b38d",
      "741ec378c4ebaf4f0a8fd7ddcf6eede730176c75749511b581a40a54783c0e7abd5b1dab"
      "e7f607b11edc9335d8df11a49e6da4f3b8314e69052553cf4fcbdf56"
      "5bbd69834bc9c0e3c5f53665bd1bf0f87e7ac0e387d1031e5b063cbedbf549e1b1ecb31e"
      "efaca887e3b79fb726843d6e1cf47ee73c56cfed0fe4396b42f8e3c5",
      "c0df87d50b6d1eefaba4922a0e628a7c304d575b528319273802f67ffc0777343451",
      ""};
  nameCaptureInfo = NULL;
  emlrtNameCaptureMxArrayR2016a(&data[0], 28576U, &nameCaptureInfo);
  return nameCaptureInfo;
}

mxArray *emlrtMexFcnProperties(void)
{
  mxArray *xEntryPoints;
  mxArray *xInputs;
  mxArray *xResult;
  const char_T *propFieldName[9] = {"Version",
                                    "ResolvedFunctions",
                                    "Checksum",
                                    "EntryPoints",
                                    "CoverageInfo",
                                    "IsPolymorphic",
                                    "PropertyList",
                                    "UUID",
                                    "ClassEntryPointIsHandle"};
  const char_T *epFieldName[8] = {
      "QualifiedName",    "NumberOfInputs", "NumberOfOutputs", "ConstantInputs",
      "ResolvedFilePath", "TimeStamp",      "Constructor",     "Visible"};
  xEntryPoints =
      emlrtCreateStructMatrix(1, 1, 8, (const char_T **)&epFieldName[0]);
  xInputs = emlrtCreateLogicalMatrix(1, 5);
  emlrtSetField(xEntryPoints, 0, "QualifiedName",
                emlrtMxCreateString("functional.register"));
  emlrtSetField(xEntryPoints, 0, "NumberOfInputs",
                emlrtMxCreateDoubleScalar(5.0));
  emlrtSetField(xEntryPoints, 0, "NumberOfOutputs",
                emlrtMxCreateDoubleScalar(4.0));
  emlrtSetField(xEntryPoints, 0, "ConstantInputs", xInputs);
  emlrtSetField(
      xEntryPoints, 0, "ResolvedFilePath",
      emlrtMxCreateString("C:\\Local "
                          "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_"
                          "25\\+functional\\register.m"));
  emlrtSetField(xEntryPoints, 0, "TimeStamp",
                emlrtMxCreateDoubleScalar(739960.58587962959));
  emlrtSetField(xEntryPoints, 0, "Constructor",
                emlrtMxCreateLogicalScalar(false));
  emlrtSetField(xEntryPoints, 0, "Visible", emlrtMxCreateLogicalScalar(true));
  xResult =
      emlrtCreateStructMatrix(1, 1, 9, (const char_T **)&propFieldName[0]);
  emlrtSetField(xResult, 0, "Version",
                emlrtMxCreateString("24.2.0.2923080 (R2024b) Update 6"));
  emlrtSetField(xResult, 0, "ResolvedFunctions",
                (mxArray *)c_emlrtMexFcnResolvedFunctionsI());
  emlrtSetField(xResult, 0, "Checksum",
                emlrtMxCreateString("RTjQnUJkUOQWc88DaWEJa"));
  emlrtSetField(xResult, 0, "EntryPoints", xEntryPoints);
  return xResult;
}

/* End of code generation (_coder_functional_register_info.c) */
