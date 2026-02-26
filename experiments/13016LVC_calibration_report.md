# Projector 13016LVC - Iterative Linearization Report

Generated: 24-Feb-2026 21:36:11

## Configuration

| Parameter | Value |
|---|---|
| Calibration type | arkdirslope |
| Variable count | 7 |
| Linearization cycles | 20 |
| Smoothing method | LOESS (quadratic, span=0.25 cycles 1-15, 0.20 cycles 16+) |
| 2D LOESS post-refinement | span=0.10 |
| Projector type | Long Throw (e=0.72 in) |
| Initial parameters | data/13016LVC/modelparameters |

## Solved Model Parameters

| Idx | Parameter | Nominal | Solved | Delta |
|---|---|---|---|---|
| 1 | LIR Theta | +0.0000000000 | -0.0000292078 | -2.9208e-05 |
| 2 | LIR Phi | +1.5707963268 | +1.5774834483 | +6.6871e-03 |
| 7 | XGalvo Phi | +3.1452835505 | +3.1436354029 | -1.6481e-03 |
| 26 | XGalvo K | -0.0000079966 | -0.0000079834 | +1.3279e-08 |
| 27 | YGalvo K | -0.0000080012 | -0.0000079873 | +1.3923e-08 |

## Discrepancy Summary

| Metric | Center | Left | Right |
|---|---|---|---|
| RMS X (in) | 0.00208 | 0.01198 | 0.01342 |
| RMS Y (in) | 0.00205 | 0.01390 | 0.01734 |
| RMS Total (in) | 0.00292 | 0.01835 | 0.02193 |
| Max X (in) | 0.00606 | 0.04387 | 0.03930 |
| Max Y (in) | 0.00610 | 0.05153 | 0.04729 |
| Max Total (in) | 0.00657 | 0.05426 | 0.06149 |

## Solved Transform (Center)

```
R = [+0.9999962404 +0.0023052884 -0.0014848338]
    [-0.0021832793 +0.9969897885 +0.0775022254]
    [+0.0016590291 -0.0774986922 +0.9969910733]
T = [-0.3443595708 -0.9513133660 -146.3663046362]
```

## Registration Transforms

### Left

```
R = [+0.9392621871 +0.0175409093 +0.3427518933]
    [-0.0461404489 +0.9960803531 +0.0754651524]
    [-0.3400846995 -0.0866962903 +0.9363899564]
T = [+3.6784813452 -3.3928008041 -166.8683960927]
RMS error = 0.018354
```

### Right

```
R = [+0.9522304240 +0.0026893694 -0.3053686081]
    [+0.0210375445 +0.9970078973 +0.0743819497]
    [+0.3046549544 -0.0772529612 +0.9493246751]
T = [+0.5232976448 -2.6031734615 -166.0259731860]
RMS error = 0.021926
```
