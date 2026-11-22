
fn
  test
  (
  ):
  Option_vt
    ( [n,m:int]
      [m > 0]
      [n < m]
      @(int m, int n)
    ) = None_vt()

implement main0() = {
  val ret = test()
  val () = case ret of
           | ~None_vt() => ()
           | ~Some_vt(_) => {

           }
}
