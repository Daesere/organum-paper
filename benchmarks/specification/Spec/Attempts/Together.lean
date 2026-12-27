import Spec.Attempts.Together.R01
import Spec.Attempts.Together.R02
import Spec.Attempts.Together.R03
import Spec.Attempts.Together.R04
import Spec.Attempts.Together.R05
import Spec.Attempts.Together.R06
import Spec.Attempts.Together.R07
import Spec.Attempts.Together.R08
import Spec.Attempts.Together.R09
import Spec.Attempts.Together.R10
import Spec.Attempts.Together.R11
import Spec.Attempts.Together.R12
import Spec.Attempts.Together.R13
import Spec.Attempts.Together.R14
import Spec.Attempts.Together.R15
import Spec.Attempts.Together.R16
import Spec.Attempts.Together.R17
import Spec.Attempts.Together.R18
import Spec.Attempts.Together.R19
import Spec.Attempts.Together.R20
import Spec.Attempts.Together.R21
import Spec.Attempts.Together.R22
import Spec.Attempts.Together.R23
import Spec.Attempts.Together.R24
import Spec.Attempts.Together.R25
import Spec.Attempts.Together.R26
import Spec.Attempts.Together.R27
import Spec.Attempts.Together.R28
import Spec.Attempts.Together.R29
import Spec.Attempts.Together.R30
import Spec.Attempts.Together.R31
import Spec.Attempts.Together.R32
import Spec.Attempts.Together.R33
import Spec.Attempts.Together.R34
import Spec.Attempts.Together.R35
import Spec.Attempts.Together.R36
import Spec.Attempts.Together.R37
import Spec.Attempts.Together.R38
import Spec.Attempts.Together.R39
import Spec.Attempts.Together.R40
import Spec.Attempts.Together.R41
import Spec.Attempts.Together.R42
import Spec.Attempts.Together.R43
import Spec.Attempts.Together.R44
import Spec.Attempts.Together.R45
import Spec.Attempts.Together.R46
import Spec.Attempts.Together.R47
import Spec.Attempts.Together.R48
import Spec.Attempts.Together.R49
import Spec.Attempts.Together.R50

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together

/-- what this attempt did on the 50 requests. -/
def attempt : Organum.Spec.Attempt :=
  ⟨"59c44c169980f59138d0f68a97682b8ed3da59e075eb327989f4dcdb6d4d26ea", "1c84eff5c3db1e273e00903bfdf4253c83c164b9305c82355e74b81303c66c2e",
   [R01.tried, R02.tried, R03.tried, R04.tried, R05.tried, R06.tried, R07.tried, R08.tried, R09.tried, R10.tried, R11.tried, R12.tried, R13.tried, R14.tried, R15.tried, R16.tried, R17.tried, R18.tried, R19.tried, R20.tried, R21.tried, R22.tried, R23.tried, R24.tried, R25.tried, R26.tried, R27.tried, R28.tried, R29.tried, R30.tried, R31.tried, R32.tried, R33.tried, R34.tried, R35.tried, R36.tried, R37.tried, R38.tried, R39.tried, R40.tried, R41.tried, R42.tried, R43.tried, R44.tried, R45.tried, R46.tried, R47.tried, R48.tried, R49.tried, R50.tried]⟩

/-- the score of this attempt. -/
theorem answer : Organum.Spec.Understands 112 attempt := by
  decide +kernel

end Organum.Spec.Attempts.Together
