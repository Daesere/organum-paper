import Spec.Attempts.Alone.R01
import Spec.Attempts.Alone.R02
import Spec.Attempts.Alone.R03
import Spec.Attempts.Alone.R04
import Spec.Attempts.Alone.R05
import Spec.Attempts.Alone.R06
import Spec.Attempts.Alone.R07
import Spec.Attempts.Alone.R08
import Spec.Attempts.Alone.R09
import Spec.Attempts.Alone.R10
import Spec.Attempts.Alone.R11
import Spec.Attempts.Alone.R12
import Spec.Attempts.Alone.R13
import Spec.Attempts.Alone.R14
import Spec.Attempts.Alone.R15
import Spec.Attempts.Alone.R16
import Spec.Attempts.Alone.R17
import Spec.Attempts.Alone.R18
import Spec.Attempts.Alone.R19
import Spec.Attempts.Alone.R20
import Spec.Attempts.Alone.R21
import Spec.Attempts.Alone.R22
import Spec.Attempts.Alone.R23
import Spec.Attempts.Alone.R24
import Spec.Attempts.Alone.R25
import Spec.Attempts.Alone.R26
import Spec.Attempts.Alone.R27
import Spec.Attempts.Alone.R28
import Spec.Attempts.Alone.R29
import Spec.Attempts.Alone.R30
import Spec.Attempts.Alone.R31
import Spec.Attempts.Alone.R32
import Spec.Attempts.Alone.R33
import Spec.Attempts.Alone.R34
import Spec.Attempts.Alone.R35
import Spec.Attempts.Alone.R36
import Spec.Attempts.Alone.R37
import Spec.Attempts.Alone.R38
import Spec.Attempts.Alone.R39
import Spec.Attempts.Alone.R40
import Spec.Attempts.Alone.R41
import Spec.Attempts.Alone.R42
import Spec.Attempts.Alone.R43
import Spec.Attempts.Alone.R44
import Spec.Attempts.Alone.R45
import Spec.Attempts.Alone.R46
import Spec.Attempts.Alone.R47
import Spec.Attempts.Alone.R48
import Spec.Attempts.Alone.R49
import Spec.Attempts.Alone.R50

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone

/-- what this attempt did on the 50 requests. -/
def attempt : Organum.Spec.Attempt :=
  ⟨"59c44c169980f59138d0f68a97682b8ed3da59e075eb327989f4dcdb6d4d26ea", "1c84eff5c3db1e273e00903bfdf4253c83c164b9305c82355e74b81303c66c2e",
   [R01.tried, R02.tried, R03.tried, R04.tried, R05.tried, R06.tried, R07.tried, R08.tried, R09.tried, R10.tried, R11.tried, R12.tried, R13.tried, R14.tried, R15.tried, R16.tried, R17.tried, R18.tried, R19.tried, R20.tried, R21.tried, R22.tried, R23.tried, R24.tried, R25.tried, R26.tried, R27.tried, R28.tried, R29.tried, R30.tried, R31.tried, R32.tried, R33.tried, R34.tried, R35.tried, R36.tried, R37.tried, R38.tried, R39.tried, R40.tried, R41.tried, R42.tried, R43.tried, R44.tried, R45.tried, R46.tried, R47.tried, R48.tried, R49.tried, R50.tried]⟩

/-- the score of this attempt. -/
theorem answer : Organum.Spec.Understands 99 attempt := by
  decide +kernel

end Organum.Spec.Attempts.Alone
