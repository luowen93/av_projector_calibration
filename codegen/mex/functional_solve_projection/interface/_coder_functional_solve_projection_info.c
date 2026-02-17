/*
 * _coder_functional_solve_projection_info.c
 *
 * Code generation for function 'functional.solve_projection'
 *
 */

/* Include files */
#include "_coder_functional_solve_projection_info.h"
#include "emlrt.h"
#include "tmwtypes.h"

/* Function Declarations */
static const mxArray *c_emlrtMexFcnResolvedFunctionsI(void);

/* Function Definitions */
static const mxArray *c_emlrtMexFcnResolvedFunctionsI(void)
{
  const mxArray *nameCaptureInfo;
  const char_T *data[10] = {
      "789ced5bcb8eda561836517a51d5b45329ad5475d365a52a88994c3a93ee66205c8631c5"
      "5c0650a88c3107ecc1771f739955a43c40dea0eb2ebbec9297e8aa95"
      "fa127d8002b601bbe3b1d3e338e4e4fc0bccf167fbfb2f9c4fe6f731952ad1298aa23ea3"
      "6cfbae646f1f38e303677b8ff29a1f4ff9f6a7bc87531f50f76fc55f",
      "395b5e552098417ba07032d89c39506551e114d8986b803280a94a133058234351020d51"
      "06f5dd41653592f33bd066b08256dfb302e0c7754ba60cc1dc7a28ed"
      "0e36f95804c47b3f623e9e07e4e3c0873f7ff673f6c7eea5ca73d2b73407852e7dd6b83c"
      "3b7f74453f5aefec560df51af0505495ba285b12b7fac6e600cf1e3d",
      "e97e3fb49435b43c6e9d1f56db1c9d963df1cc10e3f922241e17df7a94e646e611109dfd"
      "ae1f3d443f3e0cf4c3464c68583cdcf2fd8ec8c704f279f1d8ea6867"
      "cda95e78de3e8f18877fbb3dfee3f5b699fe2b95241fa57cfa32513ec7de161feafcfb2a"
      "80efc087d747c263516b414d6a83279d629963549039dffa510de109",
      "f3830a1827757ddce773d4383e0a8cc346748b83e99a9e98ee0e54ab2f816d7cbf22f215"
      "02f9bc385a9d5659ead6f4657592d285bffff933599dfde58f7b89f2"
      "3986bbce56b9d16cacd48b8f99420d5e29a70d81c9d318e9ec22e07c72ff7b7b3cb7dcff"
      "02f16829fece7e72ff1bb18e76d6c8fd6fdc7c8ee1aecb56ed267b51",
      "686727ccd38196b7f2502ab56e72f8e8322ef399f423fe1fdfbeff7f217a1c91cf31dcf5"
      "98f423eebe3e2e7afc65481c2e6e415132d3f6cd3a3438c51caa864c"
      "25a7c7fe3e056afd9a817c5e1cad7eebac757d594b47c91be95b44e4730c773d6e8dcfcc"
      "0b3dd72ccd999fea9dfebc259e6938e9f122e0fcf7b56f115597b949",
      "1a98905535282ebd67396524019322ba7c771db949f7bf5923ba1c279f63b8eb72e5989b"
      "4ce9daf929d39c5ac38ad4beac146e9e115dde575d7e8118cf3721f1"
      "b8f84effc2e0e62c986992c88b901554af3f3d447f5eb78fb140e44bbc9efeeca5a3e58f"
      "f43322f23986bb4e67658bf9a15890c699a958e567fa8d39165a59a2",
      "d3fb3aaf517f170f43e271f11d9d5e7acfb34bb7cc5d3f7a887e24dd676e04f279f1d8ea"
      "b8c99a5d40a2cb31f13986bb2eb7ccdca1749c19cc0e8b996bbd2c4d"
      "3bf2491e235dc6653e6b88713cf08dfd71b8b8dd67b614114e004f25a7c3fe3ec66f887c"
      "74209f178fa3bfec648bf42fe2e4730c77fd3d15f8eb1a2f8caa4cd5",
      "30419e6e5d096216a3fe05d15fdb3e0989c3c5d7eb8f757604147bfcaeeaef45209f178f"
      "611df23a5bee8359a2bf31f13986bbfe9e0ccb74aba64d6a19b570d8"
      "ce5e9c8cfb8d3659f7b677fadb438c83bcf7611b79efe36e3ea2b3b691f73e5eeffab8e8"
      "ec0bc438be0e89c3c5ed3e83a840b0fcdbc343561215a0499ce2bec7",
      "feb6747881c8d709e4f3e271f41d6ec95ee2eb8d893ebf59bea4f479d4eff0a7f4d1fc72"
      "9c99f2e5f2f0e9f5f1895e24fabc6ffa9cd473395b9f0d309456fa32"
      "597ea8c6ae1f3d443f925ed7964cfd6c5df6662dd9e772448fdf2c5f52eb4aab4d6bdc2a"
      "3421a8561a4a7f9ed7855c694ebdfb7afc2f0695cff9",
      ""};
  nameCaptureInfo = NULL;
  emlrtNameCaptureMxArrayR2016a(&data[0], 18752U, &nameCaptureInfo);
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
  xInputs = emlrtCreateLogicalMatrix(1, 4);
  emlrtSetField(xEntryPoints, 0, "QualifiedName",
                emlrtMxCreateString("functional.solve_projection"));
  emlrtSetField(xEntryPoints, 0, "NumberOfInputs",
                emlrtMxCreateDoubleScalar(4.0));
  emlrtSetField(xEntryPoints, 0, "NumberOfOutputs",
                emlrtMxCreateDoubleScalar(2.0));
  emlrtSetField(xEntryPoints, 0, "ConstantInputs", xInputs);
  emlrtSetField(
      xEntryPoints, 0, "ResolvedFilePath",
      emlrtMxCreateString("C:\\Local "
                          "Math\\MATLAB-VM-Local\\ProjectionSimulation_Dec_"
                          "25\\+functional\\solve_projection.m"));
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
                emlrtMxCreateString("JbO8nN1gUfqiXX3LfN5AOB"));
  emlrtSetField(xResult, 0, "EntryPoints", xEntryPoints);
  return xResult;
}

/* End of code generation (_coder_functional_solve_projection_info.c) */
