// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_gates.h for the primary calling header

#include "Vtb_gates__pch.h"

VlCoroutine Vtb_gates___024root___eval_initial__TOP__Vtiming__0(Vtb_gates___024root* vlSelf);

void Vtb_gates___024root___eval_initial(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_initial\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vtb_gates___024root___eval_initial__TOP__Vtiming__0(vlSelf);
    vlSelfRef.__Vm_traceActivity[1U] = 1U;
}

VlCoroutine Vtb_gates___024root___eval_initial__TOP__Vtiming__0(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_initial__TOP__Vtiming__0\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ tb_gates__DOT__unnamedblk1__DOT__i;
    tb_gates__DOT__unnamedblk1__DOT__i = 0;
    // Body
    vlSymsp->_vm_contextp__->dumpfile("ex01.vcd"s);
    vlSymsp->_traceDumpOpen();
    tb_gates__DOT__unnamedblk1__DOT__i = 0U;
    while (VL_GTS_III(32, 4U, tb_gates__DOT__unnamedblk1__DOT__i)) {
        vlSelfRef.tb_gates__DOT__a = (1U & (tb_gates__DOT__unnamedblk1__DOT__i 
                                            >> 1U));
        vlSelfRef.tb_gates__DOT__b = (1U & tb_gates__DOT__unnamedblk1__DOT__i);
        vlSelfRef.__Vm_traceActivity[2U] = 1U;
        co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                             nullptr, 
                                             "tb/tb_gates.sv", 
                                             17);
        if (VL_UNLIKELY((((IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_and) 
                          != ((IData)(vlSelfRef.tb_gates__DOT__a) 
                              & (IData)(vlSelfRef.tb_gates__DOT__b)))))) {
            vlSelfRef.tb_gates__DOT__errors = ((IData)(1U) 
                                               + vlSelfRef.tb_gates__DOT__errors);
            VL_WRITEF_NX("FAIL AND : a=%b b=%b got=%b exp=%b\n",0,
                         1,vlSelfRef.tb_gates__DOT__a,
                         1,(IData)(vlSelfRef.tb_gates__DOT__b),
                         1,vlSelfRef.tb_gates__DOT__dut__DOT__y_and,
                         1,((IData)(vlSelfRef.tb_gates__DOT__a) 
                            & (IData)(vlSelfRef.tb_gates__DOT__b)));
        }
        if (VL_UNLIKELY((((IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_or) 
                          != ((IData)(vlSelfRef.tb_gates__DOT__a) 
                              | (IData)(vlSelfRef.tb_gates__DOT__b)))))) {
            vlSelfRef.tb_gates__DOT__errors = ((IData)(1U) 
                                               + vlSelfRef.tb_gates__DOT__errors);
            VL_WRITEF_NX("FAIL OR  : a=%b b=%b got=%b exp=%b\n",0,
                         1,vlSelfRef.tb_gates__DOT__a,
                         1,(IData)(vlSelfRef.tb_gates__DOT__b),
                         1,vlSelfRef.tb_gates__DOT__dut__DOT__y_or,
                         1,((IData)(vlSelfRef.tb_gates__DOT__a) 
                            | (IData)(vlSelfRef.tb_gates__DOT__b)));
        }
        if (VL_UNLIKELY((((IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_not) 
                          != (1U & (~ (IData)(vlSelfRef.tb_gates__DOT__a))))))) {
            vlSelfRef.tb_gates__DOT__errors = ((IData)(1U) 
                                               + vlSelfRef.tb_gates__DOT__errors);
            VL_WRITEF_NX("FAIL NOT : a=%b got=%b exp=%b\n",0,
                         1,vlSelfRef.tb_gates__DOT__a,
                         1,(IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_not),
                         1,(1U & (~ (IData)(vlSelfRef.tb_gates__DOT__a))));
        }
        if (VL_UNLIKELY((((1U & (~ (IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_and))) 
                          != (1U & (~ ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                       & (IData)(vlSelfRef.tb_gates__DOT__b)))))))) {
            vlSelfRef.tb_gates__DOT__errors = ((IData)(1U) 
                                               + vlSelfRef.tb_gates__DOT__errors);
            VL_WRITEF_NX("FAIL NAND: a=%b b=%b got=%b exp=%b\n",0,
                         1,vlSelfRef.tb_gates__DOT__a,
                         1,(IData)(vlSelfRef.tb_gates__DOT__b),
                         1,(1U & (~ (IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_and))),
                         1,(1U & (~ ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                     & (IData)(vlSelfRef.tb_gates__DOT__b)))));
        }
        if (VL_UNLIKELY((((1U & (~ (IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_or))) 
                          != (1U & (~ ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                       | (IData)(vlSelfRef.tb_gates__DOT__b)))))))) {
            vlSelfRef.tb_gates__DOT__errors = ((IData)(1U) 
                                               + vlSelfRef.tb_gates__DOT__errors);
            VL_WRITEF_NX("FAIL NOR : a=%b b=%b got=%b exp=%b\n",0,
                         1,vlSelfRef.tb_gates__DOT__a,
                         1,(IData)(vlSelfRef.tb_gates__DOT__b),
                         1,(1U & (~ (IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_or))),
                         1,(1U & (~ ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                     | (IData)(vlSelfRef.tb_gates__DOT__b)))));
        }
        if (VL_UNLIKELY((((IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_xor) 
                          != ((IData)(vlSelfRef.tb_gates__DOT__a) 
                              ^ (IData)(vlSelfRef.tb_gates__DOT__b)))))) {
            vlSelfRef.tb_gates__DOT__errors = ((IData)(1U) 
                                               + vlSelfRef.tb_gates__DOT__errors);
            VL_WRITEF_NX("FAIL XOR : a=%b b=%b got=%b exp=%b\n",0,
                         1,vlSelfRef.tb_gates__DOT__a,
                         1,(IData)(vlSelfRef.tb_gates__DOT__b),
                         1,vlSelfRef.tb_gates__DOT__dut__DOT__y_xor,
                         1,((IData)(vlSelfRef.tb_gates__DOT__a) 
                            ^ (IData)(vlSelfRef.tb_gates__DOT__b)));
        }
        if (VL_UNLIKELY((((1U & (~ (IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_xor))) 
                          != (1U & (~ ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                       ^ (IData)(vlSelfRef.tb_gates__DOT__b)))))))) {
            vlSelfRef.tb_gates__DOT__errors = ((IData)(1U) 
                                               + vlSelfRef.tb_gates__DOT__errors);
            VL_WRITEF_NX("FAIL XNOR: a=%b b=%b got=%b exp=%b\n",0,
                         1,vlSelfRef.tb_gates__DOT__a,
                         1,(IData)(vlSelfRef.tb_gates__DOT__b),
                         1,(1U & (~ (IData)(vlSelfRef.tb_gates__DOT__dut__DOT__y_xor))),
                         1,(1U & (~ ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                     ^ (IData)(vlSelfRef.tb_gates__DOT__b)))));
        }
        tb_gates__DOT__unnamedblk1__DOT__i = ((IData)(1U) 
                                              + tb_gates__DOT__unnamedblk1__DOT__i);
    }
    if ((0U == vlSelfRef.tb_gates__DOT__errors)) {
        VL_WRITEF_NX("ALL TESTS PASSED (4 combinations x 7 gates)\n",0);
    } else {
        VL_WRITEF_NX("%0d TEST(S) FAILED\n",0,32,vlSelfRef.tb_gates__DOT__errors);
    }
    VL_FINISH_MT("tb/tb_gates.sv", 33, "");
    vlSelfRef.__Vm_traceActivity[2U] = 1U;
    co_return;
}

void Vtb_gates___024root___eval_triggers_vec__act(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_triggers_vec__act\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered[0U] = (QData)((IData)(vlSelfRef.__VdlySched.awaitingCurrentTime()));
}

bool Vtb_gates___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___trigger_anySet__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        if (in[n]) {
            return (1U);
        }
        n = ((IData)(1U) + n);
    } while ((1U > n));
    return (0U);
}

void Vtb_gates___024root___act_sequent__TOP__0(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___act_sequent__TOP__0\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.tb_gates__DOT__dut__DOT__y_not = (1U 
                                                & (~ (IData)(vlSelfRef.tb_gates__DOT__a)));
    vlSelfRef.tb_gates__DOT__dut__DOT__y_and = ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                                & (IData)(vlSelfRef.tb_gates__DOT__b));
    vlSelfRef.tb_gates__DOT__dut__DOT__y_or = ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                               | (IData)(vlSelfRef.tb_gates__DOT__b));
    vlSelfRef.tb_gates__DOT__dut__DOT__y_xor = ((IData)(vlSelfRef.tb_gates__DOT__a) 
                                                ^ (IData)(vlSelfRef.tb_gates__DOT__b));
}

void Vtb_gates___024root___eval_act(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_act\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VactTriggered[0U])) {
        Vtb_gates___024root___act_sequent__TOP__0(vlSelf);
    }
}

void Vtb_gates___024root___eval_nba(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_nba\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtb_gates___024root___act_sequent__TOP__0(vlSelf);
    }
}

void Vtb_gates___024root___timing_resume(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___timing_resume\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VactTriggered[0U])) {
        vlSelfRef.__VdlySched.resume();
    }
}

void Vtb_gates___024root___trigger_orInto__act_vec_vec(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___trigger_orInto__act_vec_vec\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((0U >= n));
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_gates___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

bool Vtb_gates___024root___eval_phase__act(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_phase__act\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VactExecute;
    // Body
    Vtb_gates___024root___eval_triggers_vec__act(vlSelf);
    Vtb_gates___024root___trigger_orInto__act_vec_vec(vlSelfRef.__VactTriggered, vlSelfRef.__VactTriggeredAcc);
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtb_gates___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
    Vtb_gates___024root___trigger_orInto__act_vec_vec(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    __VactExecute = Vtb_gates___024root___trigger_anySet__act(vlSelfRef.__VactTriggered);
    if (__VactExecute) {
        vlSelfRef.__VactTriggeredAcc.fill(0ULL);
        Vtb_gates___024root___timing_resume(vlSelf);
        Vtb_gates___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

bool Vtb_gates___024root___eval_phase__inact(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_phase__inact\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VinactExecute;
    // Body
    __VinactExecute = vlSelfRef.__VdlySched.awaitingZeroDelay();
    if (__VinactExecute) {
        VL_FATAL_MT("tb/tb_gates.sv", 3, "", "ZERODLY: Design Verilated with '--no-sched-zero-delay', but #0 delay executed at runtime");
    }
    return (__VinactExecute);
}

void Vtb_gates___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool Vtb_gates___024root___eval_phase__nba(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_phase__nba\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = Vtb_gates___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        Vtb_gates___024root___eval_nba(vlSelf);
        Vtb_gates___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

void Vtb_gates___024root___eval(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00000064U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            Vtb_gates___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("tb/tb_gates.sv", 3, "", "DIDNOTCONVERGE: NBA region did not converge after '--converge-limit' of 100 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VinactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00000064U < vlSelfRef.__VinactIterCount)))) {
                VL_FATAL_MT("tb/tb_gates.sv", 3, "", "DIDNOTCONVERGE: Inactive region did not converge after '--converge-limit' of 100 tries");
            }
            vlSelfRef.__VinactIterCount = ((IData)(1U) 
                                           + vlSelfRef.__VinactIterCount);
            vlSelfRef.__VactIterCount = 0U;
            do {
                if (VL_UNLIKELY(((0x00000064U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                    Vtb_gates___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                    VL_FATAL_MT("tb/tb_gates.sv", 3, "", "DIDNOTCONVERGE: Active region did not converge after '--converge-limit' of 100 tries");
                }
                vlSelfRef.__VactIterCount = ((IData)(1U) 
                                             + vlSelfRef.__VactIterCount);
                vlSelfRef.__VactPhaseResult = Vtb_gates___024root___eval_phase__act(vlSelf);
            } while (vlSelfRef.__VactPhaseResult);
            vlSelfRef.__VinactPhaseResult = Vtb_gates___024root___eval_phase__inact(vlSelf);
        } while (vlSelfRef.__VinactPhaseResult);
        vlSelfRef.__VnbaPhaseResult = Vtb_gates___024root___eval_phase__nba(vlSelf);
    } while (vlSelfRef.__VnbaPhaseResult);
}

#ifdef VL_DEBUG
void Vtb_gates___024root___eval_debug_assertions(Vtb_gates___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_gates___024root___eval_debug_assertions\n"); );
    Vtb_gates__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}
#endif  // VL_DEBUG
