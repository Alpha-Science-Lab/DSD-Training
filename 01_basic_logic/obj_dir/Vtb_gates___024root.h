// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vtb_gates.h for the primary calling header

#ifndef VERILATED_VTB_GATES___024ROOT_H_
#define VERILATED_VTB_GATES___024ROOT_H_  // guard

#include "verilated.h"
#include "verilated_timing.h"


class Vtb_gates__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vtb_gates___024root final {
  public:

    // DESIGN SPECIFIC STATE
    CData/*0:0*/ tb_gates__DOT__a;
    CData/*0:0*/ tb_gates__DOT__b;
    CData/*0:0*/ tb_gates__DOT__dut__DOT__y_and;
    CData/*0:0*/ tb_gates__DOT__dut__DOT__y_or;
    CData/*0:0*/ tb_gates__DOT__dut__DOT__y_not;
    CData/*0:0*/ tb_gates__DOT__dut__DOT__y_xor;
    CData/*0:0*/ __VstlFirstIteration;
    CData/*0:0*/ __VstlPhaseResult;
    CData/*0:0*/ __VactPhaseResult;
    CData/*0:0*/ __VinactPhaseResult;
    CData/*0:0*/ __VnbaPhaseResult;
    IData/*31:0*/ tb_gates__DOT__errors;
    IData/*31:0*/ __VactIterCount;
    IData/*31:0*/ __VinactIterCount;
    IData/*31:0*/ __Vi;
    VlUnpacked<QData/*63:0*/, 1> __VstlTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VactTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VactTriggeredAcc;
    VlUnpacked<QData/*63:0*/, 1> __VnbaTriggered;
    VlUnpacked<CData/*0:0*/, 3> __Vm_traceActivity;
    VlDelayScheduler __VdlySched;

    // INTERNAL VARIABLES
    Vtb_gates__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    Vtb_gates___024root(Vtb_gates__Syms* symsp, const char* namep);
    ~Vtb_gates___024root();
    VL_UNCOPYABLE(Vtb_gates___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
