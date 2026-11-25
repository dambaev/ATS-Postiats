(***********************************************************************)
(*                                                                     *)
(*                         Applied Type System                         *)
(*                                                                     *)
(***********************************************************************)

(*
** ATS/Postiats - Unleashing the Potential of Types!
** Copyright (C) 2011-2013 Hongwei Xi, ATS Trustful Software, Inc.
** All rights reserved
**
** ATS is free software;  you can  redistribute it and/or modify it under
** the terms of  the GNU GENERAL PUBLIC LICENSE (GPL) as published by the
** Free Software Foundation; either version 3, or (at  your  option)  any
** later version.
** 
** ATS is distributed in the hope that it will be useful, but WITHOUT ANY
** WARRANTY; without  even  the  implied  warranty  of MERCHANTABILITY or
** FITNESS FOR A PARTICULAR PURPOSE.  See the  GNU General Public License
** for more details.
** 
** You  should  have  received  a  copy of the GNU General Public License
** along  with  ATS;  see the  file COPYING.  If not, please write to the
** Free Software Foundation,  51 Franklin Street, Fifth Floor, Boston, MA
** 02110-1301, USA.
*)

(* ****** ****** *)
//
// Author: Hongwei Xi
// Authoremail: gmhwxi AT gmail DOT com
// Start Time: August, 2012
//
(* ****** ****** *)
//
(*
//
// HX-2017-05-26:
// This is likely to be a
// very poor design!!!
fun
patsopt_global_initset(): void
*)
//
(* ****** ****** *)

fun the_PACKNAME_get(): Stropt
fun the_PACKNAME_set(opt: Stropt): void
fun the_PACKNAME_set_none(): void
fun the_PACKNAME_set_name(ns: string): void

(* ****** ****** *)

fun the_ATSRELOC_get(): int
fun the_ATSRELOC_set(flag: int): void
fun the_ATSRELOC_get_decl(): ptr
fun the_ATSRELOC_set_decl(d0c: ptr): void

(* ****** ****** *)
(*
//
// HX-2014-06-06:
// [STALOADFLAG] is no longer in use
//
fun the_STALOADFLAG_get (): int
fun the_STALOADFLAG_set (flag: int): void
*)
(* ****** ****** *)

fun the_DYNLOADFLAG_get(): int
fun the_DYNLOADFLAG_set(flag: int): void

(* ****** ****** *)

fun the_DYNLOADNAME_get(): stropt
fun the_DYNLOADNAME_set_none((*void*)): void
fun the_DYNLOADNAME_set_name(name: string): void

(* ****** ****** *)

fun the_MAINATSFLAG_get(): int
fun the_MAINATSFLAG_set(flag: int): void

(* ****** ****** *)

fun the_STATIC_PREFIX_get(): stropt
fun the_STATIC_PREFIX_set_none((*void*)): void
fun the_STATIC_PREFIX_set_name(name: string): void

(* ****** ****** *)
//
fun the_IATS_dirlst_get (): List (string)
//
// HX: ppush: permanent push
//
fun the_IATS_dirlst_ppush(dir: string):<!ref> void
//
(*
// HX: ppushb: permanent push from back
fun the_IATS_dirlst_ppushb (dir: string):<!ref> void
*)
//
(* ****** ****** *)
(*
//
// HX-2017-02-02:
// --assume-check=0
fun the_ASSUME_check_get(): int
fun the_ASSUME_check_set(flag: int): void
//
*)
(* ****** ****** *)
//
fun the_DEBUGATS_dbgflag_get(): int
fun the_DEBUGATS_dbgflag_set(flag: int): void
//
fun the_DEBUGATS_dbgline_get(): int
fun the_DEBUGATS_dbgline_set(flag: int): void
//
// chain-lam flag: when set, an application that receives an inline
// unannotated lambda argument instantiates the quantified variables of
// the callee's type existentially (instead of rigidly), and the lambda
// argument is elaborated DOWN against the callee's domain at the
// application site, so its parameters are inferred rather than pinned
// to rigid variables (default OFF)
//
fun the_CHAINLAM_flag_get(): int
fun the_CHAINLAM_flag_set(flag: int): void
// [--chainlam]: proof-function call context. Actual proof arguments must
// keep their original (rigid) view types; existential instantiation of
// their pos/nat quantifiers creates unsolvable nat constraints.
fun the_CHAINLAM_PROOFARG_flag_get(): int
fun the_CHAINLAM_PROOFARG_flag_set(flag: int): void
// [--chainlam]: set while UP-elaborating the body of an inline unannotated
// lambda argument (nested template applications must get einvars there)
fun the_CHAINLAM_bodyflag_get(): int
fun the_CHAINLAM_bodyflag_set(flag: int): void
// [--chainlam-einvar-scope]: set while elaborating the body of an ASCRIBED
// (annotated) lambda: an annotated lambda has its domain known beforehand,
// so it must not switch nested calls into einvar body mode. The flag only
// suppresses ENABLING of the body mode; an enclosing unannotated lambda's
// mode stays in effect.
fun the_CHAINLAM_lamsuppress_get(): int
fun the_CHAINLAM_lamsuppress_set(flag: int): void
//
// [--std-error-header]: print error/warning headers as
// file:line:col: error(N): ... (default OFF)
fun the_STD_ERROR_HEADER_get(): int
fun the_STD_ERROR_HEADER_set(flag: int): void
//
(* ****** ****** *)
//
// HX-2015-04-26:
// for managing tail-call optimization
//
fun the_CCOMPATS_tlcalopt_get(): int
fun the_CCOMPATS_tlcalopt_set(flag: int): void
//
(* ****** ****** *)

fun the_CCOMPENV_maxtmprecdepth_get(): int
fun the_CCOMPENV_maxtmprecdepth_set(mtd: int): void

(* ****** ****** *)

(* end of [pats_global.sats] *)
