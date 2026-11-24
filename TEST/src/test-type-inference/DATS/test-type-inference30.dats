#include "share/atspre_staload.hats"

#define ATS_DYNLOADFLAG 0

staload "./../SATS/result_vb.sats"
staload _ = "./../DATS/result_vb.dats"
staload UN= "prelude/SATS/unsafe.sats"

overload pure with pure_result_vt;
overload fail with fail_result_vt;
overload >>= with bind_result_vt;
infixl 5 >>=

vtypedef resource_t(i:int) = Option_vt(int i)

fn
  {env0:viewt@ype+}
  {env1:viewt@ype+}
  free_env_func
  ( env: !INV(env0)
  , func: (INV(env0))-<fun1> INV(env1)
  ):<>
  ((INV(env0))-<fun1> INV(env1)) = func


fn
  cursorObject
  (
  ):
  [i:int]
  resource_t(i)
  = Some_vt(1) // $UN.cast{int}1

fn
  consumeObject
  {i:int}
  ( v: resource_t(i)
  ): void =
  ( case v of
  | ~Some_vt( _) => ()
  | ~None_vt() => ()
  )

viewdef not_null_t = ()-<prf> void

fn
  ensure_not_null
  {i:int}
  ( res: !resource_t(i)
  ):
  Option_vt( [ i > 0] @( ()-<prf> [i > 0] void | ) ) =
  (case res of
  | @Some_vt( some ) when some > 0 => Some_vt( @(not_null1 | ) ) where {
      prval () = prop_verify {i>0} ()
      // extern prfn
      //   not_null(): void
      extern prfn
        not_null1(): [i > 0] void
      prval () = not_null1()
      val ret = some
      prval _ = fold@ res
    }
  | _ => None_vt()
  )

fn
  ensure_not_null1
  {i:int}
  ( res: !resource_t(i) >> result_vb(not_null, resource_t(i), [i>0] resource_t(i))
  ):
  #[not_null:bool | not_null == true]
  bool(not_null) =
  (case res of
  | @Some_vt( some ) when some > 0 => true where {
      prval _ = fold@ res
      prval () = result_vb_succ(res)
    }
  | _ => false where {
      prval () = result_vb_fail( res)
    }
  )

absview boss_v
viewdef boss_takeback_v = (boss_v)-<prf> void

fn
  ensure_boss
  {i:pos}
  ( res: !resource_t(i)
  ):
  Option_vt
  ( @{ boss_pf = boss_v
     , boss_takeback = boss_takeback_v
     | boss = [m:nat | m < i] int(m)
     }
  ) =
  Some_vt( @{ boss_pf = boss_pf(), boss_takeback = boss_takeback | boss = m }) where {
    val-@Some_vt(resource) = res
    val m = resource - 1
    prval () = fold@ res
    extern prfn
      boss_pf():boss_v
    extern prfn
      boss_takeback( boss_v): void
  }

fn
  test(): void = {
  val () = ( case $showtype value of
           | ~Fail_vt( reason ) => println!("Fail_vt") where {
               val () = ( case reason of
                        | ~some_error_vt() => ()
                        )
             }
           | ~Succ_vt( v ) =>
             ( case $showtype v of
             | ~None_vt() => assertloc( false)
             | ~Some_vt( some) => assertloc( some = 4)
             )
           )
} where {
  datavtype error_vt = some_error_vt of ()
  vtypedef env_vt = Option_vt( int)
  vtypedef value_t = Result_vt( error_vt, env_vt )
  fn
    do_something
    {i:pos}
    {m:nat }
    ( res: !resource_t(i)
    , m: int(m)
    ): void = ()
  val value =
      (
          ( pure( @( env1, free_env) ) where {
                val env1 = @{ some_field = Some_vt( 4)
                            }
                val free_env =
                      free_env_func
                      ( env1
                      , lam env=<1> {
                          val () = ( case env.some_field of
                                   | ~None_vt() => ()
                                   | ~Some_vt( _) => ()
                                   )
                        }
                      )
              }
          )
      >>= ( lam env =<fun1> pure ( @(env1, free_env)) where {
              val (env0, free_env0) = env
              val resource = cursorObject()
              val env1 = @{ resource = resource
                          , prev = env0
                          , prev_free = free_env0
                          }
              val free_env =
                    free_env_func
                    ( env1
                    , lam env=<1> env1 where {
                        val () = consumeObject( env.resource)
                        val env1 = env.prev_free env.prev
                      }
                    )
            }
          )
      >>= ( lam env =<fun1>
            ( if not_null = true
              then $showtype (pure env) where {
                  prval _ = $showtype env.0.resource
                  prval () = result_vb_unsucc( env.0.resource)
                  prval _ = $showtype env.0.resource
                }
              else $showtype (fail(some_error_vt())) where {
                  prval _ = $showtype env.0.resource
                  prval () = result_vb_unfail( env.0.resource)
                  prval _ = $showtype env.0.resource
                  val (env0, free_env0) = env
                  val () = free_env0 env0
                }
            ) where {
              val not_null = ensure_not_null1( env.0.resource)
            }
          )
      >>= ( lam env =<fun1>
            ( exceptOption000
              ( env
              , lam env =<1> some_error_vt() where {
                  val (env0, free_env0) = env
                  val () = free_env0 env0
                }
              , lam (env,boss_vt) =<1> $showtype @(env1, free_env) where {
                  fn
                    ensure_boss_natural
                    {m:nat}
                    ( m: int m
                    ) = ()
                  val () = ensure_boss_natural( $showtype boss_vt.boss)
                  val @(env0, free_env0) = env
                  val env1 =
                        @{ boss_vt = boss_vt
                         , prev = env0
                         , prev_free = free_env0
                         }
                  val free_env =
                        free_env_func
                        ( env1
                        , lam env=<1> {
                            prval () = env.boss_vt.boss_takeback env.boss_vt.boss_pf
                            val () = env.prev_free env.prev
                          }
                        )
                }
              , ovalue
              )
            ) where {
              prval _ = $showtype env
              val ovalue = ensure_boss( env.0.resource)
            }
          )
      >>= ( lam env=<1> pure( $showtype env) where {
              prval () = env.0.prev.not_null_resource ()
              val () = do_something( env.0.prev.resource, $showtype env.0.boss_vt.boss)
            }
          )
      >>= ( lam env=<1> pure( $showtype env) where {
              prval _ = $showtype env
              prval () = env.0.prev.not_null_resource ()
              val () = do_something( env.0.prev.resource, $showtype env.0.boss_vt.boss)
            }
          )
      >>= ( lam env =<1> pure (Some_vt (g0ofg1 4)) where {
              val (env0, free_env0) = $showtype env
              val () = free_env0 env0
            }
          )
      ):value_t
}


implement main0() = {
  val () = test()
}

