$# LS-DYNA Keyword file created by LS-PrePost(R) V4.10.8-26Oct2023
$# Created on Nov-10-2024 (14:32:19)
*KEYWORD
*TITLE
$#                                                                         title
LS-DYNA keyword deck by LS-PrePost
*CONTROL_TERMINATION
$#  endtim    endcyc     dtmin    endeng    endmas     nosol
0.005,0,0.0,0.0,1e8,0
*CONTROL_TIMESTEP
$#  dtinit    tssfac      isdo    tslimt     dt2ms      lctm     erode     ms1st
1.00000E-9       0.7         0       0.0       0.0         1         0         0
*INCLUDE
CurveDefinition.dyn
CurveChange.dyn
*END
