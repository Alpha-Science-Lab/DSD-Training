// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_gates.h for the primary calling header

#include "Vtb_gates__pch.h"

void Vtb_gates___024root___ctor_var_reset(Vtb_gates___024root* vlSelf);

Vtb_gates___024root::Vtb_gates___024root(Vtb_gates__Syms* symsp, const char* namep)
    : __VdlySched{*symsp->_vm_contextp__}
 {
    vlSymsp = symsp;
    vlNamep = strdup(namep);
    // Reset structure values
    Vtb_gates___024root___ctor_var_reset(this);
}

void Vtb_gates___024root::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

Vtb_gates___024root::~Vtb_gates___024root() {
    VL_DO_DANGLING(std::free(const_cast<char*>(vlNamep)), vlNamep);
}
