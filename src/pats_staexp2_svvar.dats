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
// Start Time: May, 2011
//
(* ****** ****** *)
//
staload
ATSPRE = "./pats_atspre.dats"
//
(* ****** ****** *)

staload
UN = "prelude/SATS/unsafe.sats"

(* ****** ****** *)

staload UT = "./pats_utils.sats"
staload _(*anon*) = "./pats_utils.dats"

(* ****** ****** *)

staload
CNTR = "./pats_counter.sats"
staload GLOB = "./pats_global.sats"
staload STMP = "./pats_stamp.sats"
staload LOC = "./pats_location.sats"
staload SYM = "./pats_symbol.sats"
typedef stamp = $STMP.stamp
overload compare with $STMP.compare_stamp_stamp

(* ****** ****** *)

staload "./pats_staexp2.sats"

(* ****** ****** *)

typedef
s2Var_struct = @{
  s2Var_loc= location
, s2Var_declloc= location
, s2Var_declsym= symbol
, s2Var_cnt= $CNTR.count // the count
, s2Var_srt= s2rt  // the sort
(*
, s2Var_varknd= int // derived from tyvarknd
*)
(*
, s2Var_skexp= s2kexp // skeleton
*)
, s2Var_link= s2expopt // solution
, s2Var_svar= s2varopt // instantiated static var
, s2Var_szexp= s2zexp // unique size
, s2Var_sVarlst= ptr(*s2Varlst*) // exist. vars in its solution
, s2Var_lbs= s2VarBoundlst // lower bounds
, s2Var_ubs= s2VarBoundlst // upper bounds
, s2Var_stamp= stamp // uniqueness
} // end of [s2Var_struct]

(* ****** ****** *)

val the_s2Var_name_counter = $CNTR.counter_make ()

(* ****** ****** *)

local

assume s2Var_type = ref (s2Var_struct)

in (* in of [local] *)

implement
s2Var_make_srt (loc, s2t) = let
//
val cnt =
$CNTR.counter_getinc (the_s2Var_name_counter)
//
val stamp = $STMP.s2Var_stamp_make ((*void*))
//
val (pfgc, pfat | p) = ptr_alloc<s2Var_struct> ()
prval ((*void*)) = free_gc_elim {s2Var_struct?} (pfgc)
//
val () = begin
p->s2Var_loc := loc;
p->s2Var_declloc := $LOC.location_UNKNOWN ();
p->s2Var_declsym := $SYM.symbol_empty;
p->s2Var_cnt := cnt;
p->s2Var_srt := s2t;
(*
p->s2Var_varknd := 0;
*)
p->s2Var_link := None ();
p->s2Var_svar := None ();
p->s2Var_szexp :=
  S2ZEVar ($UN.cast{s2Var}(p));
//
p->s2Var_sVarlst := $UN.cast{ptr}(list_nil);
//
p->s2Var_lbs := list_nil ();
p->s2Var_ubs := list_nil ();
//
p->s2Var_stamp := stamp;
//
end // end of [val]
//
in
//
ref_make_view_ptr {s2Var_struct} (pfat | p)
//
end // end of [s2Var_make_srt]

implement s2Var_make_var (loc, s2v) = let
//
val cnt = $CNTR.counter_getinc (the_s2Var_name_counter)
val stamp = $STMP.s2Var_stamp_make ()
val s2t = s2var_get_srt s2v
val locd = s2var_get_loc s2v
val (pfgc, pfat | p) = ptr_alloc_tsz {s2Var_struct} (sizeof<s2Var_struct>)
prval () = free_gc_elim {s2Var_struct?} (pfgc)
//
val () = begin
p->s2Var_loc := loc;
p->s2Var_declloc := locd;
p->s2Var_declsym := s2var_get_sym s2v;
p->s2Var_cnt := cnt;
p->s2Var_srt := s2t;
(*
p->s2Var_varknd := 0;
*)
p->s2Var_link := None ();
p->s2Var_svar := None ();
p->s2Var_szexp :=
  S2ZEVar ($UN.cast {s2Var}(p));
//
p->s2Var_sVarlst := $UN.cast{ptr}(list_nil);
//
p->s2Var_lbs := list_nil ();
p->s2Var_ubs := list_nil ();
//
p->s2Var_stamp := stamp;
//
end // end of [val]
//
in
//
ref_make_view_ptr {s2Var_struct} (pfat | p)
//
end // end of [s2Var_make_var]

(* ****** ****** *)

implement
s2Var_get_cnt (s2V) = $effmask_ref let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_cnt
end // end of [s2Var_get_sym]

implement
s2Var_get_srt (s2V) = $effmask_ref let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_srt
end // end of [s2Var_get_srt]

implement
s2Var_get_link (s2V) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_link
end // end of [s2Var_get_link]
implement s2Var_get_svar (s2V) =
let
  val (vbox pf | p) = ref_get_view_ptr (s2V)
in
  p->s2Var_svar
end // end of [s2Var_get_svar]
implement
s2Var_set_svar (s2V, xopt) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V)
in
  p->s2Var_svar := xopt
end // end of [s2Var_set_svar]
(* ****** ****** *)
(*
** [--chainlam-exp]: transactional link journal for if-branch regions.
**
** A tysub link is a global write to a meta variable, but a branch-local
** hypothesis (e.g. the [not_null = true] added for the then-branch of an
** if) only justifies it inside that branch.  Without a rollback, a
** bool-index link minted in one branch leaks into the sibling branch
** (the else-branch then sees [b := true_bool] while operating under the
** negated hypothesis).  While a branch journal frame is open, every link
** write for a bool-sort meta records the pre-write state (link plus both
** bound lists; and the same state for the link target whenever a variable
** is linked into a variable, since the bounds flow above rewrites that
** target too).  Closing the frame replays the log backwards with raw
** field restores, bypassing the orientation logic entirely.
*)
typedef
tlink_frame = List (tlink_undo_state)
(* end of [tlink_frame] *)
val the_tlink_frames:
  ref (List (tlink_frame)) =
  ref_make_elt<List(tlink_frame)>(list_nil ())
(* end of [the_tlink_frames] *)
implement
trans3_linkjournal_record (s2V, link) =
{
  val frames = !the_tlink_frames
  val () =
    (case+ frames of
     | list_nil () => () // no frame open: nothing to record
     | list_cons (es, fs) =>
       {
         val () =
           $effmask_ref
           (
             let
               val entry =
                 (s2V,
                  s2Var_get_link (s2V),
                  s2Var_get_lbs (s2V),
                  s2Var_get_ubs (s2V))
             in
               !the_tlink_frames :=
                 list_cons (list_cons (entry, es), fs)
             end // end of [let]
           )
         val () =
           (case+ link of
            | Some (s2e_link) =>
              (case+ s2e_link.s2exp_node of
               | S2EVar (s2V2) =>
                 if s2V2 != s2V
                   then
                   (
                     case+ !the_tlink_frames of
                     | list_nil () => ()
                     | list_cons (es2, fs2) =>
                       $effmask_ref
                       (
                         let
                           val entry2 =
                             (s2V2,
                              s2Var_get_link (s2V2),
                              s2Var_get_lbs (s2V2),
                              s2Var_get_ubs (s2V2))
                         in
                           !the_tlink_frames :=
                             list_cons (list_cons (entry2, es2), fs2)
                         end // end of [let]
                       ) // end of [case+]
                   )
                   else ((*self: already recorded*))
               | _ (*non-variable link*) => ())
            | None () => ())
       }
    )
} // end of [trans3_linkjournal_record]
//
implement
trans3_linkjournal_open () =
(
  // [--chainlam]: the link journal is only meaningful under [--chainlam],
  // where einvar bool-index metas are shared across branches. In plain mode
  // each branch gets its own fresh meta and there is no cross-branch link
  // leak, so the journal must stay entirely inert (no frames => record and
  // close_undo are already frame-guarded no-ops). Leaving it un-gated
  // restores bool links during plain-mode branch close and breaks downstream
  // plain-mode libraries (bytestring-sqf constraint solver at 261).
  if $GLOB.the_CHAINLAM_flag_get () <> 0 &&
     $GLOB.the_CHAINLAM_bodyflag_get () <> 0
  then
    !the_tlink_frames :=
      list_cons (list_nil (), !the_tlink_frames)
  else ()
) // end of [trans3_linkjournal_open]
implement
trans3_linkjournal_close_undo () =
(
  case+ !the_tlink_frames of
  | list_nil () => () // unbalanced: be silent
  | list_cons (es, fs) =>
    let
      val () = !the_tlink_frames := fs
      val () =
        $effmask_ref (trans3_linkjournal_undo_entries (es))
    in
      ()
    end // end of [let]
) // end of [trans3_linkjournal_close_undo]
//
implement
trans3_linkjournal_undo_one (entry) =
let
  val (s2V, link, lbs, ubs) = entry
  val (vbox(pf) | p) = ref_get_view_ptr (s2V)
  val () = p->s2Var_link := link
  val () = $effmask_ref (s2Var_set_lbs (s2V, lbs))
  val () = $effmask_ref (s2Var_set_ubs (s2V, ubs))
in
  ()
end // end of [trans3_linkjournal_undo_one]
//
implement
trans3_linkjournal_undo_entries (es) =
(
  case+ es of
  | list_nil () => ()
  | list_cons (entry, es) =>
    let
      val () =
        $effmask_ref (trans3_linkjournal_undo_one (entry))
    in
      $effmask_ref
      (trans3_linkjournal_undo_entries (es))
    end // end of [let]
) // end of [trans3_linkjournal_undo_entries]
(* ****** ****** *)
//
(* ****** ****** *)
//
// [--chainlam] tripwire helper: does the link chain of
// [s2V] reach [target]?  The depth bound doubles as the
// termination guard for the walk itself, in case the chain
// already contains a cycle.
//
extern fun
  link_chain_reaches
  ( s2V: s2Var
  , target: s2Var
  , depth: int
  ): bool
//
implement link_chain_reaches (s2V, target, depth) =
  if depth <= 0
    then false
    else
      ( case+ s2Var_get_link (s2V) of
      | None () => false
      | Some s2e =>
        ( case+ s2e.s2exp_node of
        | S2EVar s2V2 =>
            ( if s2V2 = target
              then true
              else link_chain_reaches (s2V2, target, depth-1)
            )
        | _ (* non-var link *) => false
        )
      )
//
(* ****** ****** *)
//
implement
s2Var_set_link (s2V, link) = {
  // [--chainlam-exp]: journal the pre-write state of bool-sort metas
  // while an if-branch frame is open (the branch pop rolls them back;
  // see the header comment above).  This hook sees *every* link write
  // since it sits in the single link-write choke point.
  val () = $effmask_ref
    (if s2rt_is_bool (s2Var_get_srt (s2V))
     then trans3_linkjournal_record (s2V, link)
     else ())
  // [--chainlam] tripwire (warning only, no state change): writing
  // A -> A, or A -> B whose link chain reaches A back, creates a cycle
  // in the link graph.  The bounds solver may then re-resolve a bound
  // that returns the owning variable and re-enter the same (var, goal)
  // state with no state change (infinite recursion; guarded at read
  // time by [drop_self_bounds] in pats_staexp2_solve.dats).  This
  // warning records the write so the producing code can be found.
  val () =
    ( case+ link of
    | Some s2e_link =>
      ( case+ s2e_link.s2exp_node of
      | S2EVar s2V2 =>
        ( if s2V2 = s2V
          then
            prerrln!
              ("[warning][s2Var_set_link] self-link A->A on var#",
               $STMP.stamp_get_int (s2Var_get_stamp (s2V)),
               " (chainlam=", $GLOB.the_CHAINLAM_flag_get (), ")")
          else if link_chain_reaches (s2V2, s2V, 64)
            then
              prerrln!
                ("[warning][s2Var_set_link] cyclic link: var# links into a var whose chain reaches it back: var#",
                 $STMP.stamp_get_int (s2Var_get_stamp (s2V)),
                 " -> var#",
                 $STMP.stamp_get_int (s2Var_get_stamp (s2V2)),
                 " (chainlam=", $GLOB.the_CHAINLAM_flag_get (), ")")
            else ()
        )
      | _ (* non-var link *) => ()
      )
    | _ (* unlink / no link *) => ()
    )
  //
  // [--chainlam]: self-var expression captured before the view-pointer is
  // taken (it is used by the flip below)
  val s2e_self = s2exp_Var (s2V)
  val (vbox pf | p) = ref_get_view_ptr (s2V)
  val cnt = $CNTR.count_get_int (s2Var_get_cnt (s2V))
  // [--chainlam]: when a variable with bounds is linked to another
  // variable, propagate its bounds to the target before linking
  val () = $effmask_ref
        ( if $GLOB.the_CHAINLAM_flag_get () <> 0
          then
            ( case+ link of
            | Some (s2e_link) => {
                val s2V2 =
                      ( case+ s2e_link.s2exp_node of
                      | S2EVar (s2V2) => s2V2
                      | _ (*non-S2EVar*) => s2V
                      )
                val () = if s2V != s2V2 then {
                        val lbs = s2Var_get_lbs (s2V)
                        val () = s2Var_set_lbs (s2V, list_nil ())
                        val lbs2 = list_append (s2Var_get_lbs (s2V2), lbs)
                        val () = s2Var_set_lbs (s2V2, lbs2)
                        val ubs = s2Var_get_ubs (s2V)
                        val () = s2Var_set_ubs (s2V, list_nil ())
                        val ubs2 = list_append (s2Var_get_ubs (s2V2), ubs)
                        val () = s2Var_set_ubs (s2V2, ubs2)
                      }
                      else ()
              } // end of [let]
            | _ (*non-S2EVar link*) => ()
            )
          else ()
          // end of [if]
        ) // end of [val]
  // [--chainlam-exp]: keep the link orientation of the non-chainlam solver:
  // a freshly created (higher-count) variable must link *into* an older
  // unlinked variable, never the other way around -- the hypothesis props
  // speak about the older variable and the solver resolves goals into it
  val chainlam_on = $effmask_ref ($GLOB.the_CHAINLAM_flag_get ())
  val () = if chainlam_on <> 0
        then
          let
            val flip = $effmask_ref
                  ( case+ link of
                  | Some (s2e_link) =>
                    ( case+ s2e_link.s2exp_node of
                    | S2EVar (s2V2) =>
                      let
                        val cnt2 = $CNTR.count_get_int (s2Var_get_cnt (s2V2))
                        val unlinked = $effmask_ref
                                ( case+ s2Var_get_link (s2V2) of
                                | None () => true
                                | Some _ (*linked*) => false
                                )
                      in
                        (s2V2 != s2V) && (cnt2 > cnt) && unlinked
                      end // end of [let]
                    | _ (*non-S2EVar*) => false
                    )
                  | _ (*non-Var link*) => false
                  )
          in
            if flip
            then
              let
                val Some (s2e_link) = link
                val-S2EVar (s2V2) = s2e_link.s2exp_node
              in
                $effmask_ref (s2Var_set_link (s2V2, Some (s2e_self)))
              end // end of [let]
            else (p->s2Var_link := link)
          end // end of [let]
        else (p->s2Var_link := link)
} // end of [s2Var_set_link]

implement
s2Var_get_szexp (s2V) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_szexp
end // end of [s2Var_get_szexp]
implement
s2Var_set_szexp (s2V, s2ze) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_szexp := s2ze
end // end of [s2Var_set_szexp]

implement
s2Var_get_sVarlst (s2V) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V)
in
  $UN.cast{s2Varlst}(p->s2Var_sVarlst)
end // end of [s2Var_get_sVarlst]
implement
s2Var_add_sVarlst (s2V, s2V2) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V)
  val s2Vs2 = $UN.cast{s2Varlst}(p->s2Var_sVarlst)
in
  p->s2Var_sVarlst := $UN.cast{ptr}(list_cons(s2V2, s2Vs2))
end // end of [s2Var_add_sVarlst]

implement
s2Var_get_lbs (s2V) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_lbs
end // end of [s2Var_get_lbs]
implement
s2Var_set_lbs (s2V, lbs) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_lbs := lbs
end // end of [s2Var_set_lbs]
implement
s2Var_get_ubs (s2V) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_ubs
end // end of [s2Var_get_ubs]
implement
s2Var_set_ubs (s2V, ubs) = let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_ubs := ubs
end // end of [s2Var_set_ubs]

implement
s2Var_get_stamp (s2V) = $effmask_ref let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_stamp
end // end of [s2Var_get_stamp]

implement
s2Var_get_loc (s2V) = $effmask_ref let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_loc
end // end of [s2Var_get_loc]

implement
s2Var_get_declloc (s2V) = $effmask_ref let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_declloc
end // end of [s2Var_get_declloc]

implement
s2Var_get_declsym (s2V) = $effmask_ref let
  val (vbox pf | p) = ref_get_view_ptr (s2V) in p->s2Var_declsym
end // end of [s2Var_get_declsym]

end // end of [local]

(* ****** ****** *)

implement
s2Varlst_add_sVarlst
  (s2Vs, s2V2) = let
in
//
case+ s2Vs of
| list_nil () => ()
| list_cons
    (s2V, s2Vs) => let
    val () =
      s2Var_add_sVarlst (s2V, s2V2)
    // end of [val]
  in
    s2Varlst_add_sVarlst (s2Vs, s2V2)
  end // end of [list_cons]
//
end // end of [s2Varlst_add_sVarlst]

(* ****** ****** *)

local

assume
s2VarBound_type = '{
  s2VarBound_loc= location, s2VarBound_val= s2exp
} // end of [s2VarBound_type]

in (* in of [local] *)

implement
s2VarBound_make
  (loc, s2f) = '{
  s2VarBound_loc= loc, s2VarBound_val= s2f
} (* end of [s2VarBound_make] *)

implement s2VarBound_get_loc (x) = x.s2VarBound_loc
implement s2VarBound_get_val (x) = x.s2VarBound_val

end // end of [local]

(* ****** ****** *)

implement
s2Var_lb_insert
  (loc, s2V, s2e) = let
//
fun
auxins
(
// argless
) :<cloref1> void = let
  val lb = s2VarBound_make(loc, s2e)
in
//
s2Var_set_lbs
  (s2V, list_cons(lb, s2Var_get_lbs(s2V)))
//
end // end of [auxins]
//
in
//
case+
s2e.s2exp_node
of (* case+ *)
| S2EVar(s2V2)
  when (s2V = s2V2) => ()
| _(*non-S2EVar*) => auxins()
//
end // end of [s2Var_lb_insert]

implement
s2Var_ub_insert
  (loc, s2V, s2e) = let
//
fun
auxins
(
// argless
) :<cloref1> void = let
  val ub = s2VarBound_make(loc, s2e)
in
//
s2Var_set_ubs
  (s2V, list_cons(ub, s2Var_get_ubs(s2V)))
//
end // end of [auxins]
//
in
//
case+
s2e.s2exp_node
of (* case+ *)
| S2EVar(s2V2)
  when (s2V = s2V2) => ()
| _(*non-S2EVar*) => auxins()
//
end // end of [s2Var_ub_insert]

(* ****** ****** *)
//
implement
lt_s2Var_s2Var(x1, x2) = (compare (x1, x2) < 0)
implement
lte_s2Var_s2Var(x1, x2) = (compare (x1, x2) <= 0)
//
implement
eq_s2Var_s2Var(x1, x2) = (compare (x1, x2) = 0)
implement
neq_s2Var_s2Var(x1, x2) = (compare (x1, x2) != 0)
//
implement
compare_s2Var_s2Var (x1, x2) = let
(*
val () =
$effmask_all (
  println! ("compare_s2var_s2var: x1 = ", x1);
  println! ("compare_s2var_s2var: x2 = ", x2);
) (* end of [val] *)
*)
in
  compare (s2Var_get_stamp (x1), s2Var_get_stamp (x2))
end // end of [compare_s2Var_s2Var]
//
(* ****** ****** *)

(* ****** ****** *)
//
// print-time name aliases: they are populated only around
// selected follow-up error lines; the default (empty table)
// keeps every dump byte-identical to the upstream format
//
val
the_s2Var_alias_cnts : ref(List(int)) = ref(list_nil())
val
the_s2Var_alias_syms : ref(List(symbol)) = ref(list_nil())
//
implement
s2Var_print_alias_add
  (s2V, sym) = let
  val cnt = $CNTR.count_get_int (s2Var_get_cnt s2V)
  val cs = !the_s2Var_alias_cnts
  val ss = !the_s2Var_alias_syms
in
  !the_s2Var_alias_cnts := list_cons (cnt, cs);
  !the_s2Var_alias_syms := list_cons (sym, ss)
end // end of [s2Var_print_alias_add]
//
fun
s2Var_print_alias_get
  (cnt0: int): symbol = let
//
fun
loop
(
  cnt0: int
, cs: List(int), ss: List(symbol)
) : symbol =
( case+ cs of
| list_nil () => $SYM.symbol_empty
| list_cons (cnt, cs) =>
  (case+ ss of
  | list_nil () => $SYM.symbol_empty
  | list_cons (sym, ss) => if cnt = cnt0
    then sym
    else loop (cnt0, cs, ss)
  )
)
//
in
  loop (cnt0, !the_s2Var_alias_cnts, !the_s2Var_alias_syms)
end // end of [s2Var_print_alias_get]
//
implement
s2Var_print_alias_clear ((*void*)) =
(
!the_s2Var_alias_cnts := list_nil ();
!the_s2Var_alias_syms := list_nil ()
)
//
(* ****** ****** *)

implement
fprint_s2Var (out, s2V) = let
  val cnt = s2Var_get_cnt s2V
  val () = (* print the aliased source-level name, if any *)
    (case+ s2Var_print_alias_get ($CNTR.count_get_int cnt) of
    | sym => if $SYM.eq_symbol_symbol (sym, $SYM.symbol_empty)
        then $CNTR.fprint_count (out, cnt)
        else $SYM.fprint_symbol (out, sym)
    )
(*
  val () = fprint_string (out, "(")
  val () = $STMP.fprint_stamp (out, s2Var_get_stamp s2V)
  val () = fprint_string (out, ")")
*)
//
in
  // empty
end // end of [fprint_s2Var]

implement
print_s2Var (s2V) = fprint_s2Var (stdout_ref, s2V)
implement
prerr_s2Var (s2V) = fprint_s2Var (stderr_ref, s2V)

(* ****** ****** *)

local
//
%{^
typedef ats_ptr_type s2Var ;
%} // end of [%{^]
//
staload FS =
"libats/SATS/funset_avltree.sats"
staload _(*anon*) =
"libats/DATS/funset_avltree.dats"
//
staload LS =
"libats/SATS/linset_avltree.sats"
staload _(*anon*) =
"libats/DATS/linset_avltree.dats"
//
abstype s2Var1 = $extype "s2Var"
typedef s2Var1set = $FS.set (s2Var1)
vtypedef s2Var1set_vt = $LS.set (s2Var1)
//
assume s2Varset_type = $FS.set (s2Var)
assume s2Varset_vtype = $LS.set (s2Var)
//
extern castfn of_s2Var (x: s2Var):<> s2Var1
extern castfn to_s2Var (x: s2Var1):<> s2Var
extern castfn of_s2Varset (xs: s2Varset):<> s2Var1set
extern castfn to_s2Varset (xs: s2Var1set):<> s2Varset
extern castfn of_s2Varset_vt (xs: s2Varset_vt):<> s2Var1set_vt
extern castfn to_s2Varset_vt (xs: s2Var1set_vt):<> s2Varset_vt
//
typedef
cmp(elt:t@ype) =
  (elt, elt) -<cloref> int
//
val cmp = $extval (cmp(s2Var1), "0")
//
implement
$FS.compare_elt_elt<s2Var1> (x1, x2, cmp) =
  compare_s2Var_s2Var (to_s2Var(x1), to_s2Var(x2))
implement
$LS.compare_elt_elt<s2Var1> (x1, x2, cmp) =
  compare_s2Var_s2Var (to_s2Var(x1), to_s2Var(x2))
//
in (* in of [local] *)

implement
s2Varset_nil () = $FS.funset_make_nil ()

implement
s2Varset_add
  (xs, x) = xs where {
  val x = of_s2Var (x)
  var xs = of_s2Varset (xs)
  val _(*replaced*) = $FS.funset_insert<s2Var1> (xs, x, cmp)
  val xs = to_s2Varset (xs)
} // end of [s2Varset_add]

implement
s2Varset_ismem
  (xs, x) = found where {
  val x = of_s2Var (x)
  val xs = of_s2Varset (xs)
  val found = $FS.funset_is_member<s2Var1> (xs, x, cmp)
} // end of [s2Varset_is_member]

implement
s2Varset_listize (xs) = let
  val xs = of_s2Varset (xs)
  viewtypedef res = List_vt (s2Var)
in
  $UN.castvwtp_trans{res}($FS.funset_listize<s2Var1> (xs))
end // end of [s2Varset_listize]

(* ****** ****** *)

implement
s2Varset_vt_nil () = $LS.linset_make_nil ()

implement
s2Varset_vt_add
  (xs, x) = xs where {
  val x = of_s2Var (x)
  var xs = of_s2Varset_vt (xs)
  val _(*replaced*) = $LS.linset_insert<s2Var1> (xs, x, cmp)
  val xs = to_s2Varset_vt (xs)
} // end of [s2Varset_vt_add]

implement
s2Varset_vt_ismem
  (xs, x) = found where {
  val x = of_s2Var (x)
  val xs =
    $UN.castvwtp1{s2Var1set_vt}(xs)
  val found = $LS.linset_is_member<s2Var1> (xs, x, cmp)
  prval () = $UN.castvwtp0{void}(xs)
} // end of [s2Varset_vt_ismem]

implement
s2Varset_vt_free(xs) =
  $LS.linset_free<s2Var1> (of_s2Varset_vt (xs))

implement
s2Varset_vt_listize_free
  (xs) = let
  val xs = of_s2Varset_vt (xs)
  viewtypedef res = List_vt (s2Var)
in
  $UN.castvwtp_trans{res}($LS.linset_listize_free<s2Var1> (xs))
end // end of [s2Varset_vt_listize_free]

end // end of [local]

(* ****** ****** *)

implement
print_s2Varlst (xs) = fprint_s2Varlst (stdout_ref, xs)
implement
prerr_s2Varlst (xs) = fprint_s2Varlst (stderr_ref, xs)

implement
fprint_s2Varlst
  (out, xs) = $UT.fprintlst (out, xs, ", ", fprint_s2Var)
// end of [fprint_s2Varlst]

(* ****** ****** *)

implement
print_s2Varset (xs) = fprint_s2Varset (stdout_ref, xs)
implement
prerr_s2Varset (xs) = fprint_s2Varset (stderr_ref, xs)

implement
fprint_s2Varset
  (out, xs) = () where {
  val xs = s2Varset_listize (xs)
  val () = fprint_string (out, "[")
  val () = fprint_s2Varlst (out, $UN.linlst2lst (xs))
  val () = fprint_string (out, "]")
  val () = list_vt_free (xs)
} // end of [fprint_s2Varset]

(* ****** ****** *)

(* end of [pats_staexp2_svvar.dats] *)
